// =====================================================================
// experience_libre.sce : expérience libre (PROPOSITION, à valider
// avec le Volet 4)
//
// Étape modifiée : la source de chaleur.
// Au lieu d'une source uniforme, on prend une source sinusoïdale,
// maximale au milieu de la barre :
//
//            q(x) = q0 sin(pi x / L)
//
// Pourquoi ce choix : avec les sources du sujet (uniforme et 1 + x/L),
// la solution exacte est un polynôme de degré 2 ou 3, que le schéma
// reproduit EXACTEMENT. L'erreur est alors de l'ordre de l'erreur
// machine et on ne peut pas observer l'ordre de convergence.
// Avec une source sinusoïdale, la solution n'est plus un polynôme :
// on observe enfin une vraie erreur de discrétisation, en O(h^2).
// =====================================================================
clear; clc;
exec("chaleur.sci", -1);

L = 1; T0 = 20; TL = 100; k = 50; q0 = 10000;

// ---- A. Problème physique ----
// T''(x) = -q0/k sin(pi x / L),     T(0) = T0,    T(L) = TL

// ---- B. Discrétisation : même schéma, seul le terme source change ----
// T_{i-1} - 2 T_i + T_{i+1} = -q0 h^2 / k * sin(pi x_i / L)

// ---- C. Système linéaire : même matrice A, nouveau second membre ----
function b = second_membre_sinus(N, L, T0, TL, q0, k)
    h = L / N;
    xi = (1:N-1)' * h;
    b = -q0 * h^2 / k * sin(%pi * xi / L);
    b(1) = b(1) - T0;
    b(N-1) = b(N-1) - TL;
endfunction

// ---- Solution exacte (intégrer deux fois puis utiliser T(0), T(L)) ----
// T(x) = q0/k (L/pi)^2 sin(pi x/L) + (TL - T0) x / L + T0
function T = T_exacte_sinus(x, L, T0, TL, q0, k)
    T = q0/k * (L/%pi)^2 * sin(%pi * x / L) + (TL - T0) * x / L + T0;
endfunction

// ---- D. Résolution numérique ----
function [x, T] = resolution_sinus(N, L, T0, TL, q0, k)
    h = L / N;
    x = (0:N)' * h;
    T = [T0; matrice_chaleur(N) \ second_membre_sinus(N, L, T0, TL, q0, k); TL];
endfunction

// ---- E. Validation : comparaison graphique ----
xf = linspace(0, L, 500)';
scf(1); clf();
plot(xf, T_exacte_sinus(xf, L, T0, TL, q0, k), "k-");
[x, T] = resolution_sinus(5, L, T0, TL, q0, k); plot(x, T, "r-o");
[x, T] = resolution_sinus(10, L, T0, TL, q0, k); plot(x, T, "b-s");
xlabel("x (m)"); ylabel("T (°C)");
title("Expérience libre : source sinusoïdale");
legend(["Exacte", "Numérique N = 5", "Numérique N = 10"], 4);
xgrid();

// ---- F. Étude de convergence ----
liste_N = [10 20 40 80 160];
H = L ./ liste_N;
E = zeros(liste_N);
for j = 1:length(liste_N)
    [x, T] = resolution_sinus(liste_N(j), L, T0, TL, q0, k);
    E(j) = max(abs(T_exacte_sinus(x, L, T0, TL, q0, k) - T));
end

mprintf("\n===== Expérience libre : convergence =====\n");
mprintf(" N           h           E_N             p\n");
for j = 1:length(liste_N)
    if j < length(liste_N) then
        p = log(E(j) / E(j+1)) / log(H(j) / H(j+1));
        mprintf("%4d %8.5f %12.4e %6.3f\n", liste_N(j), H(j), E(j), p);
    else
        mprintf("%4d %8.5f %12.4e    -\n", liste_N(j), H(j), E(j));
    end
end

scf(2); clf();
plot2d(H, E, style=-9, logflag="ll");
plot2d(H, E, style=2, logflag="ll");
xlabel("h (m)"); ylabel("E_N (°C)");
title("Expérience libre : convergence (pente ≈ 2 -> ordre 2)");
xgrid();

// ---- G. Simulation : influence de q0 ----
scf(3); clf();
styles = ["b-", "g-", "r-", "m-"];
leg = [];
mprintf("\n===== Expérience libre : influence de q0 (N = 100) =====\n");
mprintf("  q0     Tmax               xmax\n");
j = 0;
for qi = [0 10000 20000 50000]
    j = j + 1;
    [x, T] = resolution_sinus(100, L, T0, TL, qi, k);
    [Tmax, imax] = max(T);
    mprintf("%7d %8.2f %6.2f\n", qi, Tmax, x(imax));
    plot(x, T, styles(j));
    leg = [leg, msprintf("q0 = %d", qi)];
end
xlabel("x (m)"); ylabel("T (°C)");
title("Expérience libre : influence de q0");
legend(leg, 2);
xgrid();
