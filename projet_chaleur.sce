// =====================================================================
// projet_chaleur.sce : script principal du TP (Parties III à IX)
// Lancer depuis Scilab (SciNotes -> Exécuter), dans le même dossier
// que chaleur.sci.
// =====================================================================
clear; clc;
exec("chaleur.sci", -1); // charge toutes les fonctions

// ---- Données numériques (section 1 du sujet) ----
L = 1;          // m
T0 = 20;        // °C
TL = 100;       // °C
k = 50;         // W/(m.K)
q = 10000; // W/m^3


// =====================================================================
// PARTIE III : construction de A et b (Q10, Q11)
// =====================================================================
mprintf("\n===== PARTIE III : matrices A =====\n");
for N = [5 10 20]
    A = matrice_chaleur(N);
    mprintf("\nN = %d -> A est de taille %d x %d\n", N, size(A, 1), size(A, 2));
    if N <= 10 then
        disp(A);   // N = 20 est trop grand pour un affichage lisible
    end
end

mprintf("\nVérification de b pour N = 5 (attendu : -28, -8, -8, -108) :\n");
disp(second_membre(5, L, T0, TL, q, k));


// =====================================================================
// PARTIE IV : résolution (Q12, Q13)
// =====================================================================
mprintf("\n===== PARTIE IV : résolution pour N = 5 =====\n");
[x, T] = resolution_chaleur(5, L, T0, TL, q, k);
disp([x, T]);   // colonne 1 : x (m), colonne 2 : T (°C)


// =====================================================================
// PARTIE V : première simulation, N = 20 (Q14, Q15)
// =====================================================================
N = 20;
[x, T] = resolution_chaleur(N, L, T0, TL, q, k);

scf(1); clf();
plot(x, T, "r-o");
xlabel("x (m)"); ylabel("T (°C)");
title("Partie V : distribution de température, N = 20");
xgrid();

[Tmax, imax] = max(T);
mprintf("\n===== PARTIE V =====\nTmax = %.2f °C atteinte en x = %.2f m\n", Tmax, x(imax));


// =====================================================================
// PARTIE VI : comparaison avec la solution analytique (Q18 à Q21)
// =====================================================================
xf = linspace(0, L, 500)';   // grille fine pour la courbe exacte
scf(2); clf();
plot(xf, T_exacte(xf, L, T0, TL, q, k), "k-");
couleurs = ["r-o", "b-s", "g-d", "m-+"];
legendes = "Solution exacte";
j = 0;
for N = [10 20 50 100]
    j = j + 1;
    [x, T] = resolution_chaleur(N, L, T0, TL, q, k);
    plot(x, T, couleurs(j));
    legendes = [legendes, msprintf("Numérique N = %d", N)];
end
xlabel("x (m)"); ylabel("T (°C)");
title("Partie VI : solution numérique vs exacte");
legend(legendes, 4);
xgrid();


// =====================================================================
// PARTIE VII : étude de l'erreur, source uniforme (Q22)
// =====================================================================
mprintf("\n===== PARTIE VII : erreur, source uniforme =====\n");
mprintf(" N            h            E_N\n");
for N = [10 20 40 80 160]
    [x, T] = resolution_chaleur(N, L, T0, TL, q, k);
    EN = max(abs(T_exacte(x, L, T0, TL, q, k) - T));
    mprintf("%4d %8.5f %12.4e\n", N, L/N, EN);
end
mprintf("-> erreur de l''ordre de l''erreur machine : la solution exacte est\n");
mprintf(" un polynôme de degré 2, que le schéma reproduit exactement.\n");


// =====================================================================
// PARTIE VII.1 : source variable q0 (1 + x/L) (Q23 à Q25)
// =====================================================================
q0 = 10000;
liste_N = [10 20 40 80 160];
E = zeros(liste_N);
H = L ./ liste_N;
for j = 1:length(liste_N)
    N = liste_N(j);
    [x, T] = resolution_chaleur(N, L, T0, TL, q0, k, "variable");
    E(j) = max(abs(T_exacte_variable(x, L, T0, TL, q0, k) - T));
end

mprintf("\n===== PARTIE VII.1 : erreur, source variable =====\n");
mprintf(" N           h            E_N           p\n");
for j = 1:length(liste_N)
    if j < length(liste_N) then
        p = log(E(j) / E(j+1)) / log(H(j) / H(j+1));
        mprintf("%4d %8.5f %12.4e %6.3f\n", liste_N(j), H(j), E(j), p);
    else
        mprintf("%4d %8.5f %12.4e          -\n", liste_N(j), H(j), E(j));
    end
end
mprintf("-> ici aussi l''erreur est au niveau de l''erreur machine : la solution\n");
mprintf(" exacte est un polynôme de degré 3, et l''erreur du schéma dépend de\n");
mprintf(" la dérivée 4e de T, qui est nulle. Les valeurs de p ne sont donc\n");
mprintf(" pas significatives (rapport de bruits d''arrondi).\n");

// Courbe de convergence en échelle log-log : pente = ordre p
scf(3); clf();
plot2d(H, E, style=-9, logflag="ll");
plot2d(H, E, style=2, logflag="ll");
xlabel("h (m)"); ylabel("E_N (°C)");
title("Partie VII : erreur, source variable (erreur machine)");
xgrid();

// Comparaison graphique pour N = 10
[x, T] = resolution_chaleur(10, L, T0, TL, q0, k, "variable");
scf(4); clf();
plot(xf, T_exacte_variable(xf, L, T0, TL, q0, k), "k-");
plot(x, T, "r-o");
xlabel("x (m)"); ylabel("T (°C)");
title("Source variable : numérique (N = 10) vs exacte");
legend(["Exacte", "Numérique N = 10"], 4);
xgrid();


// =====================================================================
// PARTIE VIII : simulation paramétrique
// =====================================================================
N = 100;

// ---- VIII.1 : influence de q (Q26, Q27) ----
scf(5); clf();
liste_q = [0 5000 10000 20000 50000];
leg = [];
styles = ["b-", "g-", "r-", "m-", "k-"];
j = 0;
mprintf("\n===== PARTIE VIII.1 : influence de q (k = 50) =====\n");
mprintf("        q  Tmax            xmax\n");
for qi = liste_q
    [x, T] = resolution_chaleur(N, L, T0, TL, qi, k);
    [Tmax, imax] = max(T);
    mprintf("%7d %8.2f %6.2f\n", qi, Tmax, x(imax));
    j = j + 1;
    plot(x, T, styles(j));
    leg = [leg, msprintf("q = %d", qi)];
end
xlabel("x (m)"); ylabel("T (°C)");
title("Partie VIII : influence de q");
legend(leg, 2);
xgrid();

// ---- VIII.2 : influence de k (Q28) ----
scf(6); clf();
liste_k = [10 20 50 100];
leg = [];
j = 0;
mprintf("\n===== PARTIE VIII.2 : influence de k (q = 10000) =====\n");
mprintf("       k   Tmax     xmax\n");
for ki = liste_k
    [x, T] = resolution_chaleur(N, L, T0, TL, q, ki);
    [Tmax, imax] = max(T);
    mprintf("%6d %8.2f %6.2f\n", ki, Tmax, x(imax));
    j = j + 1;
    plot(x, T, styles(j));
    leg = [leg, msprintf("k = %d", ki)];
end
xlabel("x (m)"); ylabel("T (°C)");
title("Partie VIII : influence de k");
legend(leg, 2);
xgrid();

// ---- VIII.3 : influence du maillage (Q29, Q30) ----
// Le temps d'un seul calcul est trop court pour être mesuré :
// on répète le calcul "nrep" fois et on divise.
mprintf("\n===== PARTIE VIII.3 : influence du maillage =====\n");
mprintf(" N             h            Tmax    xmax          Erreur  Temps (s)\n");
nrep = 50;
for N = [10 20 50 100 500]
    tic();
    for r = 1:nrep
        [x, T] = resolution_chaleur(N, L, T0, TL, q, k);
    end
    t = toc() / nrep;
    [Tmax, imax] = max(T);
    err = max(abs(T_exacte(x, L, T0, TL, q, k) - T));
    mprintf("%5d %7.4f %9.4f %7.3f %11.3e %10.3e\n", N, L/N, Tmax, x(imax), err, t);
end
// Maximum exact : T'(x) = 0 -> x* = k/q ( (TL-T0)/L + qL/(2k) )
x_etoile = k/q * ((TL - T0)/L + q*L/(2*k));
mprintf("Valeurs exactes : Tmax = %.4f °C en x = %.3f m\n", ..
        T_exacte(x_etoile, L, T0, TL, q, k), x_etoile);


// =====================================================================
// PARTIE IX : mini-projet de synthèse
// =====================================================================
mprintf("\n===== PARTIE IX : simulation_chaleur =====\n");
[x, T, Tmax, xmax] = simulation_chaleur(L, T0, TL, k, q, 100);
mprintf("Tmax = %.4f °C en xmax = %.2f m\n", Tmax, xmax);
