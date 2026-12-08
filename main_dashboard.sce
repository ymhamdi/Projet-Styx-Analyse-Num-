// =============================================================================
//  main_dashboard.sce
//  TP Analyse Numérique — Équation de la chaleur 1D stationnaire (Volet 2)
//
//  Script maître : exécute les Parties III à IX, imprime les tableaux dans la
//  console ET les sauvegarde (outputs/tables_results.txt + outputs/*.csv), puis
//  produit le tableau de bord visuel :
//      outputs/dashboard_overview.png           (2 x 3 panneaux)
//      outputs/individual_plots/part*.png       (6 figures prêtes pour le rapport)
//
//  Exécution :
//    - depuis la console Scilab :      exec("main_dashboard.sce", -1)
//    - en ligne de commande (Windows) : WScilex-cli.exe -nb -f main_dashboard.sce -quit
//    - en ligne de commande (Linux)   : scilab-cli -nb -f main_dashboard.sce -quit
//  En mode sans graphique (-nwni), les tableaux sont produits et les figures
//  sont ignorées.
// =============================================================================

clear;
funcprot(0);
lines(0);


// =============================================================================
//  0. Outils (affichage, CSV, style graphique)
// =============================================================================

// --- écrit une ou plusieurs lignes dans la console ET dans le fichier fd ---
function lg(fd, txt)
    for i = 1:size(txt, "*")
        mprintf("%s\n", txt(i));
        mfprintf(fd, "%s\n", txt(i));
    end
endfunction

function s = rule(c, n)
    s = strcat(emptystr(1, n) + c);
endfunction

function s = okstr(b)
    if b then s = "OK"; else s = "ECHEC"; end
endfunction

// --- écrit une matrice numérique en CSV (NaN -> cellule vide) ---
function write_csv(path, header, M, fmts)
    fid = mopen(path, "wt");
    mfprintf(fid, "%s\n", header);
    for i = 1:size(M, 1)
        ln_ = "";
        for j = 1:size(M, 2)
            if isnan(M(i, j)) then
                c_ = "";
            else
                c_ = msprintf(fmts(j), M(i, j));
            end
            if j > 1 then ln_ = ln_ + ","; end
            ln_ = ln_ + c_;
        end
        mfprintf(fid, "%s\n", ln_);
    end
    mclose(fid);
endfunction

// --- index de couleur (dans la figure courante) à partir d'un triplet RGB ---
function ci = cidx(rgb)
    ci = color(rgb(1), rgb(2), rgb(3));
endfunction

// --- nouvelle figure (visible ou cachée) ---
function f = new_fig(sz, vis, name)
    if vis == "off" then
        f = figure("visible", "off");
    else
        f = scf();
    end
    f.figure_name = name;
    f.background = -2;
    f.figure_size = sz;
    try
        f.anti_aliasing = "4x";
    catch
    end
endfunction

// --- trace une courbe et renvoie la polyline stylée ---
//     lstyle : 0 = pas de ligne, 1 = continu, 2 = tirets
//     mstyle : -1 = pas de marqueur, sinon style Scilab (9 cercle, 11 carré, 6 triangle, 5 losange)
function p = draw_line(x, y, rgb, thick, lstyle, mstyle, msize)
    plot(x(:), y(:));
    e = gce();
    if e.type == "Compound" then p = e.children(1); else p = e; end
    c = cidx(rgb);
    p.foreground = c;
    p.thickness = thick;
    if lstyle == 0 then
        p.line_mode = "off";
    else
        p.line_mode = "on";
        p.line_style = lstyle;
    end
    if mstyle < 0 then
        p.mark_mode = "off";
    else
        p.mark_mode = "on";
        p.mark_style = mstyle;
        p.mark_size_unit = "point";
        p.mark_size = msize;
        p.mark_background = c;
        if lstyle == 0 then
            p.mark_foreground = cidx([255 255 255]); // anneau fond : marqueurs superposés
        else
            p.mark_foreground = c;
        end
    end
endfunction

function t = put_text(x, y, s, rgb, fs)
    xstring(x, y, s);
    t = gce();
    t.font_size = fs;
    t.font_foreground = cidx(rgb);
    t.clip_state = "off";
endfunction

// --- style commun des axes : grille et axes discrets, encre secondaire ---
function style_axes(a, P, fs, xlab, ylab, ttl)
    a.box = "off";
    a.filled = "on";
    a.background = cidx([255 255 255]);
    a.foreground = cidx(P.axis);
    a.font_color = cidx(P.ink2);
    a.font_size = fs;
    a.grid = [1 1] * cidx(P.grid);
    a.grid_position = "background";
    a.grid_style = [1 1];
    a.grid_thickness = [1 1];
    a.x_label.text = xlab;
    a.y_label.text = ylab;
    a.title.text = ttl;
    a.x_label.font_size = fs;
    a.y_label.font_size = fs;
    a.title.font_size = fs + 1;
    a.x_label.font_foreground = cidx(P.ink2);
    a.y_label.font_foreground = cidx(P.ink2);
    a.title.font_foreground = cidx(P.ink);
    a.title.font_style = 8;
endfunction

function style_legend(leg, P, fs)
    leg.font_size = fs;
    leg.font_color = cidx(P.ink);
    leg.fill_mode = "on";
    leg.background = cidx([255 255 255]);
    leg.foreground = cidx(P.axis);
    try
        leg.marks_count = 1;                     // un seul marqueur par entrée
    catch
    end
endfunction


// =============================================================================
//  0bis. Panneaux du tableau de bord (chacun dessine dans les axes courants)
// =============================================================================

// --- Partie V : profil de référence + maximum annoté ---
function panel_baseline(x, T, Tmax, xmax, L, P, fs)
    a = gca();
    ymax = 10 * ceil(1.18 * Tmax / 10);
    draw_line([xmax; xmax], [0; Tmax], P.ink2, 1, 2, -1, 0);
    draw_line(x, T, P.s1, 2, 1, 9, 6);
    draw_line(xmax, Tmax, P.s2, 1, 0, 9, 11);
    a.tight_limits = "on";
    a.data_bounds = [0, 0; L, ymax];
    style_axes(a, P, fs, "x (m)", "T (°C)", ..
               msprintf("Partie V — Profil T(x) de référence, N = %d", size(x, "*") - 1));
    put_text(0.30 * L, Tmax + 0.045 * ymax, ..
             msprintf("Tmax = %.2f °C  en  x = %.2f m", Tmax, xmax), P.ink, fs);
    put_text(0.03 * L, T(1) - 0.09 * ymax, msprintf("T(0) = %g °C", T(1)), P.ink2, fs);
    put_text(0.62 * L, T($) - 0.14 * ymax, msprintf("T(L) = %g °C", T($)), P.ink2, fs);
endfunction

// --- Partie VI : solutions numériques (marqueurs) vs solution exacte (ligne) ---
function panel_validation(solx, solT, Ns, xf, Tf, Emax, P, fs)
    a = gca();
    // marqueurs emboîtés : grands contours (maillages grossiers) puis petits
    // marqueurs pleins (maillages fins), pour que chaque série reste lisible
    // aux nœuds communs ; la solution exacte passe par leurs centres.
    cols = list(P.s1, P.s2, P.s3, P.s4);
    marks = [9 11 6 9];
    msz = [13 8 5 3];
    hollow = [%t %t %f %f];
    hs = [];
    labs = "Solution exacte";
    for j = 1:size(Ns, "*")
        pj = draw_line(solx(j), solT(j), cols(j), 2, 0, marks(j), msz(j));
        pj.mark_foreground = cidx(cols(j));      // contour couleur de la série
        if hollow(j) then
            pj.mark_background = 0;              // 0 = marqueur non rempli
        else
            pj.thickness = 1;
        end
        hs = [hs, pj];
        labs = [labs, msprintf("Numérique, N = %d", Ns(j))];
    end
    pe = draw_line(xf, Tf, P.ink, 1, 1, -1, 0);
    ymax = 10 * ceil(1.18 * max(Tf) / 10);
    a.tight_limits = "on";
    a.data_bounds = [0, 0; xf($), ymax];
    style_axes(a, P, fs, "x (m)", "T (°C)", "Partie VI — Validation : numérique vs exacte (q constant)");
    leg = legend([pe, hs], labs, "in_lower_right");
    style_legend(leg, P, fs);
    put_text(0.03 * xf($), 0.90 * ymax, msprintf("max |Tex - Tnum| = %.1e °C", Emax), P.ink, fs);
endfunction

// --- Partie VII : convergence log-log E_N(h) ---
function panel_convergence(hv, Ev, Es, ps, P, fs)
    a = gca();
    Ev = max(Ev, 1e-17);                         // garde-fou pour l'échelle log
    hr = [hv(1) * 1.3; hv($) / 1.3];
    Er = 3 * Es(1) * (hr / hv(1)).^2;            // droite de pente 2, décalée
    pr = draw_line(hr, Er, P.ink2, 1, 2, -1, 0);
    pv = draw_line(hv, Ev, P.s2, 2, 1, 11, 7);
    pz = draw_line(hv, Es, P.s1, 2, 1, 9, 7);
    ylo = 10^(floor(log10(min(Ev))) - 1);
    yhi = 10^(ceil(log10(max(Er))) + 2);
    a.tight_limits = "on";
    a.data_bounds = [hv($) / 1.6, ylo; hv(1) * 1.6, yhi];
    a.log_flags = "ll";
    style_axes(a, P, fs, "h (m)", "erreur max E_N (°C)", "Partie VII — Convergence : E_N en fonction de h");
    put_text(hv(3) * 1.08, Es(3) / 25, msprintf("pente mesurée p = %.2f", ps), P.ink, fs);
    put_text(hv($) / 1.45, max(Ev) * 40, "q0(1+x/L) : schéma exact, E_N = arrondi machine", P.ink2, fs);
    leg = legend([pz, pv, pr], ["q(x) = q0 sin(πx/L)  [complément]", ..
                                "q(x) = q0 (1 + x/L)  [Partie VII]", ..
                                "référence O(h²)"], "in_upper_left");
    style_legend(leg, P, fs);
endfunction

// --- Parties VIII.1 / VIII.2 : famille de profils, rampe ordinale ---
function panel_family(x, Tfam, vals, labfmt, ttl, ramp, legpos, P, fs)
    a = gca();
    hs = [];
    labs = [];
    for j = 1:size(vals, "*")
        pj = draw_line(x, Tfam(:, j), ramp(j, :), 2, 1, -1, 0);
        hs = [hs, pj];
        labs = [labs, msprintf(labfmt, vals(j))];
    end
    for j = 1:size(vals, "*")                     // maximum de chaque profil
        [mT, im] = max(Tfam(:, j));
        draw_line(x(im), mT, ramp(j, :), 1, 0, 9, 7);
    end
    ymax = 20 * ceil(1.15 * max(Tfam) / 20);
    a.tight_limits = "on";
    a.data_bounds = [0, 0; x($), ymax];
    style_axes(a, P, fs, "x (m)", "T (°C)", ttl);
    leg = legend(hs, labs, legpos);
    style_legend(leg, P, fs);
endfunction

// --- Partie VIII.3 : petits multiples (Tmax en haut, temps CPU en bas) ---
function panel_mesh(N3, Tmax3, t3, Tmax_ex, P, fs)
    xl = [N3(1) / 1.6, N3($) * 1.6];
    a1 = gca();
    b = a1.axes_bounds;                           // [gauche, haut, largeur, hauteur]
    a1.axes_bounds = [b(1), b(2), b(3), b(4) / 2];
    pex = draw_line(xl, [Tmax_ex, Tmax_ex], P.ink2, 1, 2, -1, 0);
    pt = draw_line(N3, Tmax3, P.s1, 2, 1, 9, 7);
    a1.tight_limits = "on";
    a1.data_bounds = [xl(1), Tmax_ex - 1.5; xl(2), Tmax_ex + 1.5];
    a1.log_flags = "ln";
    style_axes(a1, P, fs, "", "Tmax (°C)", "Partie VIII.3 — Maillage : Tmax et temps de calcul");
    a1.margins = [0.15, 0.05, 0.22, 0.12];
    leg = legend([pt, pex], ["Tmax numérique", msprintf("Tmax exacte = %.2f °C", Tmax_ex)], "in_lower_right");
    style_legend(leg, P, fs);

    a2 = newaxes();
    a2.axes_bounds = [b(1), b(2) + b(4) / 2, b(3), b(4) / 2];
    sca(a2);
    pc = draw_line(N3, t3, P.s2, 2, 1, 11, 7);
    a2.tight_limits = "on";
    a2.data_bounds = [xl(1), 10^(floor(log10(min(t3)))); xl(2), 10^(ceil(log10(max(t3))) + 1)];
    a2.log_flags = "ll";
    style_axes(a2, P, fs, "N (nombre de subdivisions)", "temps / résolution (s)", "");
    a2.margins = [0.15, 0.05, 0.06, 0.26];
    put_text(N3(1) * 1.12, t3(1) * 1.6, msprintf("%.0f µs", 1e6 * t3(1)), P.ink, fs);
    put_text(N3($) / 2.4, t3($) * 1.6, msprintf("%.2f ms", 1e3 * t3($)), P.ink, fs);
endfunction

// --- aiguillage : dessine le panneau id dans les axes courants ---
function draw_panel(id, D, P, fs)
    select id
    case 1 then
        panel_baseline(D.x5, D.T5, D.Tmax5, D.xmax5, D.L, P, fs);
    case 2 then
        panel_validation(D.solx, D.solT, D.N6, D.xf, D.Tf, max(D.E6), P, fs);
    case 3 then
        panel_convergence(D.h7, D.E7v, D.E7s, D.p7s_mean, P, fs);
    case 4 then
        panel_family(D.x8, D.Tq, D.qv, "q = %g W/m³", ..
                     "Partie VIII.1 — Influence de la source q (k = 50)", D.ramp5, "in_lower_right", P, fs);
    case 5 then
        panel_family(D.x8, D.Tk, D.kv, "k = %g W/(m·K)", ..
                     "Partie VIII.2 — Influence de la conductivité k (q = 10⁴)", D.ramp4, "in_lower_right", P, fs);
    case 6 then
        panel_mesh(D.N3, D.Tmax3, D.t3, D.Tmax_ex, P, fs);
    end
endfunction


// =============================================================================
//  1. Chemins, chargement des fonctions, fichiers de sortie
// =============================================================================
try
    BASE = get_absolute_file_path("main_dashboard.sce");
catch
    BASE = pwd() + filesep();
end
exec(BASE + "functions_chaleur.sci", -1);

OUT_DIR = BASE + "outputs";
IND_DIR = OUT_DIR + filesep() + "individual_plots";
if ~isdir(OUT_DIR) then mkdir(OUT_DIR); end
if ~isdir(IND_DIR) then mkdir(IND_DIR); end
OUT = OUT_DIR + filesep();
IND = IND_DIR + filesep();

GRAPHICS = (getscilabmode() <> "NWNI");

// Palette (catégorielle validée, encres, grille) — triplets RGB 0..255
PAL = struct("s1", [37 125 224], "s2", [244 114 48], "s3", [0 184 148], "s4", [242 166 0], ..
             "ink", [25 25 25], "ink2", [102 102 102], "grid", [231 231 231], "axis", [194 194 194]);
// Rampe ordinale bleue (clair -> foncé = petite -> grande valeur du paramètre)
RAMP5 = [132 185 243; 81 156 237; 37 125 224; 27 100 190; 14 61 126];
RAMP4 = [132 185 243; 51 140 237; 27 100 190; 14 61 126];


// =============================================================================
//  2. Paramètres de référence
// =============================================================================
L  = 1;          // longueur (m)
T0 = 20;         // température en x = 0 (°C)
TL = 100;        // température en x = L (°C)
k  = 50;         // conductivité thermique (W/(m.K))
q  = 10000;      // source volumique (W/m^3)

fd = mopen(OUT + "tables_results.txt", "wt");
W = 78;
dt = getdate();
lg(fd, rule("=", W));
lg(fd, " TP Analyse Numerique - Equation de la chaleur 1D stationnaire (Volet 2)");
lg(fd, " Differences finies centrees :  d2T/dx2 = -q/k ,  T(0) = T0 ,  T(L) = TL");
lg(fd, msprintf(" L = %g m | T0 = %g C | TL = %g C | k = %g W/(m.K) | q = %g W/m3", L, T0, TL, k, q));
lg(fd, msprintf(" %s | %04d-%02d-%02d %02d:%02d", getversion(), dt(1), dt(2), dt(6), dt(7), dt(8)));
lg(fd, rule("=", W));


// =============================================================================
//  3. PARTIE III (Q10-Q11) — Vérification de matrice_chaleur et second_membre
// =============================================================================
lg(fd, "");
lg(fd, "PARTIE III (Q10-Q11) - Verification de matrice_chaleur(N)");
lg(fd, rule("-", W));
for N = [5 10 20]
    A = matrice_chaleur(N);
    n = N - 1;
    sz_ok = and(size(A) == [n n]);
    d_ok  = and(diag(A) == -2);
    u_ok  = and(diag(A, 1) == 1);
    l_ok  = and(diag(A, -1) == 1);
    R = A - diag(diag(A)) - diag(diag(A, 1), 1) - diag(diag(A, -1), -1);
    z_ok  = and(R == 0);
    s_ok  = and(A == A');
    lam    = gsort(spec(A), "g", "i");
    lam_ex = gsort(-4 * sin((1:n)' * %pi / (2 * N)).^2, "g", "i");
    lg(fd, msprintf("N = %d  ->  A est de taille %d x %d", N, size(A, 1), size(A, 2)));
    lg(fd, msprintf("   taille (N-1)x(N-1)                 : %s", okstr(sz_ok)));
    lg(fd, msprintf("   diagonale principale = -2          : %s", okstr(d_ok)));
    lg(fd, msprintf("   sur-diagonale = 1 / sous-diag. = 1 : %s / %s", okstr(u_ok), okstr(l_ok)));
    lg(fd, msprintf("   zeros hors des 3 diagonales        : %s   (nnz = %d = 3(N-1)-2)", okstr(z_ok), nnz(A)));
    lg(fd, msprintf("   symetrique                         : %s", okstr(s_ok)));
    lg(fd, msprintf("   valeurs propres vs -4 sin^2(j pi/2N) : ecart max = %.2e", max(abs(lam - lam_ex))));
    lg(fd, msprintf("   cond2(A) = %.4e  (croit comme N^2)", cond(A)));
    lg(fd, "   A =");
    for i = 1:n
        s = "     ";
        for j = 1:n
            s = s + msprintf("%3d", A(i, j));
        end
        lg(fd, s);
    end
    lg(fd, "");
end
b5 = second_membre(5, L, T0, TL, q, k);
s = "";
for i = 1:size(b5, "*")
    s = s + msprintf("%9.3f", b5(i));
end
lg(fd, "second_membre(5, L, T0, TL, q, k)  (h = 0.2, q h^2/k = 8) :");
lg(fd, "   b^T =" + s + "     (attendu : -28  -8  -8  -108)");


// =============================================================================
//  4. PARTIES IV-V — Résolution de référence (N = 20), Tmax et xmax
// =============================================================================
N5 = 20;
[x5, T5] = resolution_chaleur(N5, L, T0, TL, q, k);
[Tmax5, i5] = max(T5);
xmax5 = x5(i5);
Tex5 = T_exact(x5, L, T0, TL, q, k);

lg(fd, "");
lg(fd, msprintf("PARTIES IV-V - Resolution de reference (N = %d, h = %g m)", N5, L / N5));
lg(fd, rule("-", W));
lg(fd, "    i |    x_i (m) |   T_num (C) | T_exact (C) |   |ecart|");
lg(fd, "  ----+------------+-------------+-------------+------------");
for i = 1:size(x5, "*")
    lg(fd, msprintf("  %3d | %10.4f | %11.6f | %11.6f | %10.2e", i - 1, x5(i), T5(i), Tex5(i), abs(T5(i) - Tex5(i))));
end
lg(fd, msprintf("  -> Tmax = %.6f C atteint en xmax = %.4f m", Tmax5, xmax5));
write_csv(OUT + "part5_profil_N20.csv", "i,x_m,T_num_C,T_exact_C,abs_err_C", ..
          [(0:N5)', x5, T5, Tex5, abs(T5 - Tex5)], ["%d", "%.6f", "%.10f", "%.10f", "%.6e"]);

// Maximum exact (continu) de la parabole, pour comparaison
if q > 0 then
    xs_ex = min(max(k * (TL - T0) / (q * L) + L / 2, 0), L);
    Tmax_ex = max([T_exact(xs_ex, L, T0, TL, q, k), T0, TL]);
else
    xs_ex = L * bool2s(TL >= T0);
    Tmax_ex = max(T0, TL);
end
lg(fd, msprintf("  -> maximum exact (continu) : Tmax = %.6f C en x = %.4f m", Tmax_ex, xs_ex));


// =============================================================================
//  5. PARTIE VI — Validation analytique, q constant
// =============================================================================
N6 = [10 20 50 100];
solx = list(); solT = list();
E6 = zeros(size(N6, "*"), 1);
for j = 1:size(N6, "*")
    [xj, Tj] = resolution_chaleur(N6(j), L, T0, TL, q, k);
    solx(j) = xj;
    solT(j) = Tj;
    E6(j) = max(abs(T_exact(xj, L, T0, TL, q, k) - Tj));
end
xf = linspace(0, L, 401)';
Tf = T_exact(xf, L, T0, TL, q, k);

lg(fd, "");
lg(fd, "PARTIE VI - Comparaison numerique / exacte (q constant)");
lg(fd, rule("-", W));
lg(fd, "     N |         h |  max|Tex - Tnum| (C)");
lg(fd, "  -----+-----------+---------------------");
for j = 1:size(N6, "*")
    lg(fd, msprintf("  %4d | %9.5f | %18.3e", N6(j), L / N6(j), E6(j)));
end


// =============================================================================
//  6. PARTIE VII — Erreurs et ordre de convergence
// =============================================================================
N7 = [10 20 40 80 160];
m7 = size(N7, "*");
h7 = L ./ N7(:);
E7c = zeros(m7, 1);  E7v = zeros(m7, 1);  E7s = zeros(m7, 1);
for j = 1:m7
    [xj, Tj] = resolution_chaleur(N7(j), L, T0, TL, q, k);
    E7c(j) = max(abs(T_exact(xj, L, T0, TL, q, k) - Tj));
    [xj, Tj] = resolution_chaleur_var(N7(j), L, T0, TL, q, k);
    E7v(j) = max(abs(T_exact_var(xj, L, T0, TL, q, k) - Tj));
    [xj, Tj] = resolution_chaleur_sin(N7(j), L, T0, TL, q, k);
    E7s(j) = max(abs(T_exact_sin(xj, L, T0, TL, q, k) - Tj));
end
// p_N = ln(E_N / E_2N) / ln(h_N / h_2N)   (dernière ligne : pas de 2N)
p7v = %nan * ones(m7, 1);
p7s = %nan * ones(m7, 1);
for j = 1:m7 - 1
    p7v(j) = log(E7v(j) / E7v(j + 1)) / log(h7(j) / h7(j + 1));
    p7s(j) = log(E7s(j) / E7s(j + 1)) / log(h7(j) / h7(j + 1));
end
p7s_mean = mean(p7s(1:m7 - 1));

lg(fd, "");
lg(fd, "PARTIE VII (Q22) - Tableau 1 : erreur, source q constante");
lg(fd, rule("-", W));
lg(fd, "     N |         h |         E_N");
lg(fd, "  -----+-----------+-------------");
for j = 1:m7
    lg(fd, msprintf("  %4d | %9.5f | %11.3e", N7(j), h7(j), E7c(j)));
end
lg(fd, "  -> E_N ~ precision machine : T_ex est un polynome de degre 2 et le");
lg(fd, "     schema centre est exact pour les polynomes de degre <= 3.");
write_csv(OUT + "table1_erreur_q_constant.csv", "N,h,E_N", [N7(:), h7, E7c], ["%d", "%.6g", "%.6e"]);

lg(fd, "");
lg(fd, "PARTIE VII (Q25) - Tableau 2 : erreur et ordre, source q(x) = q0 (1 + x/L)");
lg(fd, rule("-", W));
lg(fd, "     N |         h |         E_N |  Ordre p");
lg(fd, "  -----+-----------+-------------+---------");
for j = 1:m7
    if isnan(p7v(j)) then ps_ = "      -"; else ps_ = msprintf("%8.2f", p7v(j)); end
    lg(fd, msprintf("  %4d | %9.5f | %11.3e | %s", N7(j), h7(j), E7v(j), ps_));
end
if max(E7v) < 1e-9 then
    lg(fd, "  -> REMARQUE : E_N reste au niveau de l''arrondi machine. T_ex est ici un");
    lg(fd, "     polynome de degre 3 : d4T/dx4 = 0, donc l''erreur de troncature");
    lg(fd, "     (h^2/12) d4T/dx4 est nulle et le schema est EXACT aux noeuds. Les valeurs");
    lg(fd, "     de p ne mesurent que la croissance de l''arrondi (cond(A) ~ N^2) et ne");
    lg(fd, "     sont pas un ordre de convergence. Voir le Tableau 2b pour p = 2.");
end
write_csv(OUT + "table2_convergence_q_variable.csv", "N,h,E_N,ordre_p", ..
          [N7(:), h7, E7v, p7v], ["%d", "%.6g", "%.6e", "%.4f"]);

lg(fd, "");
lg(fd, "COMPLEMENT - Tableau 2b : source non polynomiale q(x) = q0 sin(pi x/L)");
lg(fd, rule("-", W));
lg(fd, "     N |         h |         E_N |  Ordre p");
lg(fd, "  -----+-----------+-------------+---------");
for j = 1:m7
    if isnan(p7s(j)) then ps_ = "      -"; else ps_ = msprintf("%8.4f", p7s(j)); end
    lg(fd, msprintf("  %4d | %9.5f | %11.3e | %s", N7(j), h7(j), E7s(j), ps_));
end
lg(fd, msprintf("  -> ordre moyen p = %.4f : convergence en O(h^2) confirmee.", p7s_mean));
write_csv(OUT + "table2b_convergence_q_sinus.csv", "N,h,E_N,ordre_p", ..
          [N7(:), h7, E7s, p7s], ["%d", "%.6g", "%.6e", "%.4f"]);


// =============================================================================
//  7. PARTIE VIII.1 / VIII.2 — Influence de q et de k
// =============================================================================
N8 = 50;
qv = [0 5000 10000 20000 50000];
kv = [10 20 50 100];
Tq = zeros(N8 + 1, size(qv, "*"));
Tk = zeros(N8 + 1, size(kv, "*"));
lg(fd, "");
lg(fd, msprintf("PARTIE VIII.1 - Influence de la source q (k = %g, N = %d)", k, N8));
lg(fd, rule("-", W));
lg(fd, "      q (W/m3) |   Tmax (C) | xmax (m)");
lg(fd, "  -------------+------------+---------");
R8q = zeros(size(qv, "*"), 3);
for j = 1:size(qv, "*")
    [x8, Tj] = resolution_chaleur(N8, L, T0, TL, qv(j), k);
    Tq(:, j) = Tj;
    [mT, im] = max(Tj);
    R8q(j, :) = [qv(j), mT, x8(im)];
    lg(fd, msprintf("  %12g | %10.4f | %8.3f", qv(j), mT, x8(im)));
end
write_csv(OUT + "part8_influence_q.csv", "q_W_m3,Tmax_C,xmax_m", R8q, ["%g", "%.6f", "%.4f"]);

lg(fd, "");
lg(fd, msprintf("PARTIE VIII.2 - Influence de la conductivite k (q = %g, N = %d)", q, N8));
lg(fd, rule("-", W));
lg(fd, "   k (W/(m.K)) |   Tmax (C) | xmax (m)");
lg(fd, "  -------------+------------+---------");
R8k = zeros(size(kv, "*"), 3);
for j = 1:size(kv, "*")
    [x8, Tj] = resolution_chaleur(N8, L, T0, TL, q, kv(j));
    Tk(:, j) = Tj;
    [mT, im] = max(Tj);
    R8k(j, :) = [kv(j), mT, x8(im)];
    lg(fd, msprintf("  %12g | %10.4f | %8.3f", kv(j), mT, x8(im)));
end
write_csv(OUT + "part8_influence_k.csv", "k_W_mK,Tmax_C,xmax_m", R8k, ["%g", "%.6f", "%.4f"]);


// =============================================================================
//  8. PARTIE VIII.3 — Sensibilité au maillage et temps de calcul (Tableau 3)
//     Temps = durée moyenne d'une résolution complète (assemblage + A\b),
//     mesurée avec tic()/toc() sur nrep répétitions (>= 0.2 s cumulées).
// =============================================================================
N3 = [10 20 50 100 500];
m3 = size(N3, "*");
Tmax3 = zeros(m3, 1); xmax3 = zeros(m3, 1); E3 = zeros(m3, 1);
t3 = zeros(m3, 1); nrep3 = zeros(m3, 1);
for j = 1:m3
    [xj, Tj] = resolution_chaleur(N3(j), L, T0, TL, q, k);    // échauffement (hors mesure)
    nrep = 0;
    t_el = 0;
    tic();
    while t_el < 0.2
        [xj, Tj] = resolution_chaleur(N3(j), L, T0, TL, q, k);
        nrep = nrep + 1;
        t_el = toc();
    end
    t3(j) = t_el / nrep;
    nrep3(j) = nrep;
    [Tmax3(j), im] = max(Tj);
    xmax3(j) = xj(im);
    E3(j) = max(abs(T_exact(xj, L, T0, TL, q, k) - Tj));
end

lg(fd, "");
lg(fd, "PARTIE VIII.3 - Tableau 3 : etude de maillage (q constant)");
lg(fd, rule("-", W));
lg(fd, "     N |         h |       Tmax |   xmax |     Erreur |    Temps_s |  nrep");
lg(fd, "  -----+-----------+------------+--------+------------+------------+------");
for j = 1:m3
    lg(fd, msprintf("  %4d | %9.5f | %10.6f | %6.3f | %10.3e | %10.3e | %5d", ..
                    N3(j), L / N3(j), Tmax3(j), xmax3(j), E3(j), t3(j), nrep3(j)));
end
lg(fd, "  Erreur = max_i |Tex(x_i) - T_i| ; Temps_s = temps moyen d''une resolution.");
lg(fd, msprintf("  -> Tmax est identique pour tout N (x = %.2f m est un noeud et le schema", xs_ex));
lg(fd, "     est exact) : raffiner ne fait qu''augmenter le cout (A dense, A\b en O(N^3)).");
write_csv(OUT + "table3_etude_maillage.csv", "N,h,Tmax,xmax,Erreur,Temps_s", ..
          [N3(:), L ./ N3(:), Tmax3, xmax3, E3, t3], ["%d", "%.6g", "%.10f", "%.4f", "%.6e", "%.6e"]);


// =============================================================================
//  9. PARTIE IX — Fonction de synthèse simulation_chaleur
// =============================================================================
lg(fd, "");
lg(fd, "PARTIE IX - Fonction de synthese simulation_chaleur(L, T0, TL, k, q, N)");
lg(fd, rule("-", W));
[x9, T9, Tmax9, xmax9] = simulation_chaleur(L, T0, TL, k, q, 50);
lg(fd, msprintf("  [x, T, Tmax, xmax] = simulation_chaleur(%g, %g, %g, %g, %g, 50)", L, T0, TL, k, q));
lg(fd, msprintf("  -> Tmax = %.6f C , xmax = %.4f m , %d noeuds", Tmax9, xmax9, size(x9, "*")));
if GRAPHICS then
    xs2png(gcf(), IND + "part9_simulation.png");
end


// =============================================================================
//  10. TABLEAU DE BORD VISUEL (figure 2x3 + 6 figures individuelles)
// =============================================================================
D = struct();
D.L = L;
D.x5 = x5; D.T5 = T5; D.Tmax5 = Tmax5; D.xmax5 = xmax5;
D.solx = solx; D.solT = solT; D.N6 = N6; D.xf = xf; D.Tf = Tf; D.E6 = E6;
D.h7 = h7; D.E7v = E7v; D.E7s = E7s; D.p7s_mean = p7s_mean;
D.x8 = x8; D.Tq = Tq; D.qv = qv; D.Tk = Tk; D.kv = kv;
D.ramp5 = RAMP5; D.ramp4 = RAMP4;
D.N3 = N3; D.Tmax3 = Tmax3; D.t3 = t3; D.Tmax_ex = Tmax_ex;

lg(fd, "");
lg(fd, "FICHIERS GENERES");
lg(fd, rule("-", W));
if GRAPHICS then
    // --- Figure 1 : tableau de bord 2x3 ---
    fig = new_fig([1600, 950], "on", "TP Chaleur 1D - Tableau de bord");
    for id = 1:6
        scf(fig);
        subplot(2, 3, id);
        draw_panel(id, D, PAL, 1);
    end
    xs2png(fig, OUT + "dashboard_overview.png");
    lg(fd, "  outputs/dashboard_overview.png");

    // --- Figure 2 : panneaux individuels pour le rapport ---
    names = ["part5_baseline", "part6_validation", "part7_convergence", ..
             "part8_influence_q", "part8_influence_k", "part8_mesh_perf"];
    for id = 1:6
        f = new_fig([1100, 720], "off", names(id));
        draw_panel(id, D, PAL, 2);
        xs2png(f, IND + names(id) + ".png");
        delete(f);
        lg(fd, "  outputs/individual_plots/" + names(id) + ".png");
    end
    lg(fd, "  outputs/individual_plots/part9_simulation.png");
else
    lg(fd, "  (mode sans graphique : figures non generees)");
end
lg(fd, "  outputs/tables_results.txt");
lg(fd, "  outputs/part5_profil_N20.csv, part8_influence_q.csv, part8_influence_k.csv");
lg(fd, "  outputs/table1_erreur_q_constant.csv, table2_convergence_q_variable.csv,");
lg(fd, "  outputs/table2b_convergence_q_sinus.csv, table3_etude_maillage.csv");
lg(fd, rule("=", W));
mclose(fd);
