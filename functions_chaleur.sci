// =============================================================================
//  functions_chaleur.sci
//  TP Analyse Numérique — Résolution numérique de l'équation de la chaleur
//  stationnaire 1D par différences finies centrées (Volet 2 : Scilab)
//
//      d²T/dx² = -q/k   sur [0, L],     T(0) = T0,   T(L) = TL
//
//  Maillage uniforme : N subdivisions, h = L/N, x_i = i*h   (i = 0..N)
//  Schéma centré aux nœuds intérieurs i = 1..N-1 :
//      T_{i-1} - 2 T_i + T_{i+1} = -q h² / k     ==>     A * T_int = b
//
//  Chargement :  exec("functions_chaleur.sci", -1);
//  Compatible Scilab 6.x / 2023 / 2024 / 2025+
// =============================================================================


// -----------------------------------------------------------------------------
//  Partie III.1 — Matrice du système, (N-1) x (N-1), tridiagonale :
//                 -2 sur la diagonale, 1 sur les sous- et sur-diagonales.
// -----------------------------------------------------------------------------
function A = matrice_chaleur(N)
    if N < 2 then
        error("matrice_chaleur : N doit être >= 2.");
    end
    n = N - 1;                                   // nombre d'inconnues
    A = -2 * eye(n, n);
    if n > 1 then
        A = A + diag(ones(n - 1, 1), 1) + diag(ones(n - 1, 1), -1);
    end
endfunction


// -----------------------------------------------------------------------------
//  Partie III.2 — Second membre, source q constante :
//      b_i = -q h²/k,   puis  b_1 <- b_1 - T0   et   b_{N-1} <- b_{N-1} - TL
// -----------------------------------------------------------------------------
function b = second_membre(N, L, T0, TL, q, k)
    n = N - 1;
    h = L / N;
    b = -(q * h^2 / k) * ones(n, 1);
    b(1) = b(1) - T0;                            // condition limite en x = 0
    b(n) = b(n) - TL;                            // condition limite en x = L
endfunction


// -----------------------------------------------------------------------------
//  Partie VII — Second membre, source variable q(x) = q0 (1 + x/L) :
//      b_i = -q(x_i) h²/k,  mêmes corrections aux bords
// -----------------------------------------------------------------------------
function b = second_membre_var(N, L, T0, TL, q0, k)
    n = N - 1;
    h = L / N;
    xi = (1:n)' * h;                             // nœuds intérieurs x_1..x_{N-1}
    qx = q0 * (1 + xi / L);                      // q(x_i)
    b = -(h^2 / k) * qx;
    b(1) = b(1) - T0;
    b(n) = b(n) - TL;
endfunction


// -----------------------------------------------------------------------------
//  Partie IV.1 — Résolution complète, source constante.
//  Sorties : x (N+1 x 1) nœuds du maillage, T (N+1 x 1) température aux nœuds
//            (conditions limites incluses).
// -----------------------------------------------------------------------------
function [x, T] = resolution_chaleur(N, L, T0, TL, q, k)
    x = linspace(0, L, N + 1)';                  // x_0 = 0, ..., x_N = L (exacts)
    A = matrice_chaleur(N);
    b = second_membre(N, L, T0, TL, q, k);
    Tint = A \ b;                                // T_1 .. T_{N-1}
    T = [T0; Tint; TL];
endfunction


// -----------------------------------------------------------------------------
//  Partie VII — Résolution complète, source variable q(x) = q0 (1 + x/L).
// -----------------------------------------------------------------------------
function [x, T] = resolution_chaleur_var(N, L, T0, TL, q0, k)
    x = linspace(0, L, N + 1)';
    A = matrice_chaleur(N);
    b = second_membre_var(N, L, T0, TL, q0, k);
    Tint = A \ b;
    T = [T0; Tint; TL];
endfunction


// -----------------------------------------------------------------------------
//  Partie VI — Solution analytique, source constante :
//      Tex(x) = -q/(2k) x² + ( (TL-T0)/L + qL/(2k) ) x + T0
// -----------------------------------------------------------------------------
function Tex = T_exact(x, L, T0, TL, q, k)
    Tex = -(q / (2 * k)) * x.^2 + ((TL - T0) / L + q * L / (2 * k)) * x + T0;
endfunction


// -----------------------------------------------------------------------------
//  Partie VII — Solution analytique, source q(x) = q0 (1 + x/L) :
//      Tex(x) = -q0/k ( x²/2 + x³/(6L) ) + ( (TL-T0)/L + 2 q0 L/(3k) ) x + T0
// -----------------------------------------------------------------------------
function Tex = T_exact_var(x, L, T0, TL, q0, k)
    Tex = -(q0 / k) * (x.^2 / 2 + x.^3 / (6 * L)) ..
          + ((TL - T0) / L + 2 * q0 * L / (3 * k)) * x + T0;
endfunction


// -----------------------------------------------------------------------------
//  Partie IX — Fonction de synthèse (mini-projet) :
//    1) construit le maillage, 2) résout le système, 3) calcule Tmax et xmax,
//    4) trace la distribution de température (si le module graphique existe).
// -----------------------------------------------------------------------------
function [x, T, Tmax, xmax] = simulation_chaleur(L, T0, TL, k, q, N)
    [x, T] = resolution_chaleur(N, L, T0, TL, q, k);
    [Tmax, imax] = max(T);
    xmax = x(imax);

    mprintf("simulation_chaleur : N = %d, h = %.4g m  ->  Tmax = %.4f C en x = %.4f m\n", ..
            N, L / N, Tmax, xmax);

    // Tracé : ignoré en mode sans graphique (scilab-cli / -nwni)
    if getscilabmode() <> "NWNI" then
        fig = scf();
        fig.background = -2;
        fig.figure_name = "simulation_chaleur";
        fig.figure_size = [900, 600];
        a = gca();

        // profil T(x)
        plot(x, T, "-o");
        e = gce();
        if e.type == "Compound" then p = e.children(1); else p = e; end
        p.foreground = color(37, 125, 224);
        p.thickness = 2;
        p.mark_size_unit = "point";
        p.mark_size = 5;
        p.mark_foreground = color(37, 125, 224);
        p.mark_background = color(37, 125, 224);

        // maximum
        plot(xmax, Tmax, "o");
        e = gce();
        if e.type == "Compound" then m = e.children(1); else m = e; end
        m.line_mode = "off";
        m.mark_size_unit = "point";
        m.mark_size = 10;
        m.mark_foreground = color(255, 255, 255);
        m.mark_background = color(244, 114, 48);

        ymax = 10 * ceil(1.15 * max(T) / 10);
        a.tight_limits = "on";
        a.data_bounds = [0, min(0, min(T)); L, ymax];
        a.box = "off";
        a.grid = [1 1] * color(231, 231, 231);
        a.font_size = 2;
        a.x_label.text = "x (m)";
        a.y_label.text = "T (°C)";
        a.x_label.font_size = 2;
        a.y_label.font_size = 2;
        a.title.text = msprintf("simulation_chaleur : L = %g m, T0 = %g °C, TL = %g °C, k = %g, q = %g, N = %d", ..
                                L, T0, TL, k, q, N);
        a.title.font_size = 2;
        xstring(xmax - 0.6 * L, Tmax + 0.04 * ymax, msprintf("Tmax = %.2f °C en x = %.3f m", Tmax, xmax));
        t = gce();
        t.font_size = 2;
    end
endfunction


// =============================================================================
//  COMPLÉMENT (hors énoncé) — source non polynomiale q(x) = q0 sin(pi x/L)
//
//  Pourquoi : pour q constant (T_ex de degré 2) et pour q(x) = q0(1 + x/L)
//  (T_ex de degré 3), la dérivée quatrième de T_ex est nulle, donc l'erreur de
//  troncature du schéma centré (h²/12) T'''' est nulle : le schéma est EXACT
//  aux nœuds et E_N ne mesure que l'arrondi machine. Cette source sinusoïdale
//  donne T'''' non nulle et permet d'observer l'ordre de convergence p = 2.
//
//  Solution exacte : Tex(x) = q0 L²/(k pi²) sin(pi x/L) + (TL-T0) x/L + T0
// =============================================================================
function b = second_membre_sin(N, L, T0, TL, q0, k)
    n = N - 1;
    h = L / N;
    xi = (1:n)' * h;
    b = -(h^2 / k) * q0 * sin(%pi * xi / L);
    b(1) = b(1) - T0;
    b(n) = b(n) - TL;
endfunction

function [x, T] = resolution_chaleur_sin(N, L, T0, TL, q0, k)
    x = linspace(0, L, N + 1)';
    A = matrice_chaleur(N);
    b = second_membre_sin(N, L, T0, TL, q0, k);
    T = [T0; A \ b; TL];
endfunction

function Tex = T_exact_sin(x, L, T0, TL, q0, k)
    Tex = (q0 * L^2 / (k * %pi^2)) * sin(%pi * x / L) + (TL - T0) * x / L + T0;
endfunction
