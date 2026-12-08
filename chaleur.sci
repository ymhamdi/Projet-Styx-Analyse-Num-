// =====================================================================
// chaleur.sci : fonctions du projet "Équation de la chaleur"
// Résolution de T''(x) = -q/k sur [0, L], T(0) = T0, T(L) = TL
// par différences finies.
// À charger avec : exec("chaleur.sci", -1);
// =====================================================================


// ---------------------------------------------------------------------
// Partie III.1 : matrice A, taille (N-1)x(N-1)
// -2 sur la diagonale, 1 sur les deux diagonales voisines
// ---------------------------------------------------------------------
function A = matrice_chaleur(N)
    n = N - 1;                         // nombre d'inconnues
    A = -2*eye(n, n) ...               // diagonale principale
        + diag(ones(n-1, 1), 1) ...    // diagonale au-dessus
        + diag(ones(n-1, 1), -1);      // diagonale en dessous
endfunction


// ---------------------------------------------------------------------
// Partie III.2 : second membre b (source uniforme q)
// b(i) = -q h^2 / k, puis on retire T0 à la 1re ligne et TL à la dernière
// ---------------------------------------------------------------------
function b = second_membre(N, L, T0, TL, q, k)
    h = L / N;
    b = -q * h^2 / k * ones(N-1, 1);   // terme source partout
    b(1) = b(1) - T0;                  // condition à gauche
    b(N-1) = b(N-1) - TL;              // condition à droite
endfunction


// ---------------------------------------------------------------------
// Partie VII.1 (Q23) : second membre pour la source variable
// q(x) = q0 (1 + x/L) -> b(i) = -q0 h^2/k (1 + x_i/L)
// ---------------------------------------------------------------------
function b = second_membre_variable(N, L, T0, TL, q0, k)
    h = L / N;
    xi = (1:N-1)' * h;                 // points intérieurs x_1 ... x_{N-1}
    b = -q0 * h^2 / k * (1 + xi / L);  // le terme source change avec x
    b(1) = b(1) - T0;
    b(N-1) = b(N-1) - TL;
endfunction


// ---------------------------------------------------------------------
// Partie IV : résolution complète
// Sorties : x = maillage complet (N+1 points), T = températures complètes
// Argument optionnel "source" : "uniforme" (défaut) ou "variable"
// ---------------------------------------------------------------------
function [x, T] = resolution_chaleur(N, L, T0, TL, q, k, source)
    if argn(2) < 7 then
        source = "uniforme";
    end

    // 1. Calcul du pas
    h = L / N;

    // 2. Construction du maillage
    x = (0:N)' * h;

    // 3. Construction de A
    A = matrice_chaleur(N);

    // 4. Construction de b
    if source == "variable" then
        b = second_membre_variable(N, L, T0, TL, q, k);
    else
        b = second_membre(N, L, T0, TL, q, k);
    end

    // 5. Résolution : T_int = (T1, ..., T_{N-1})
    T_int = A \ b;

    // 6. Ajout des conditions aux limites -> (T0, T1, ..., TN)
    T = [T0; T_int; TL];
endfunction


// ---------------------------------------------------------------------
// Partie VI (Q17) : solution exacte, source uniforme
// T(x) = -q/(2k) x^2 + ( (TL-T0)/L + qL/(2k) ) x + T0
// ---------------------------------------------------------------------
function T = T_exacte(x, L, T0, TL, q, k)
    T = -q/(2*k) * x.^2 + ((TL - T0)/L + q*L/(2*k)) * x + T0;
endfunction


// ---------------------------------------------------------------------
// Partie VII.1 (Q24) : solution exacte, source q0 (1 + x/L)
// T(x) = -q0/k ( x^2/2 + x^3/(6L) ) + ( (TL-T0)/L + 2 q0 L/(3k) ) x + T0
// ---------------------------------------------------------------------
function T = T_exacte_variable(x, L, T0, TL, q0, k)
    T = -q0/k * (x.^2/2 + x.^3/(6*L)) ...
        + ((TL - T0)/L + 2*q0*L/(3*k)) * x + T0;
endfunction


// ---------------------------------------------------------------------
// Partie IX : mini-projet, programme complet
// ---------------------------------------------------------------------
function [x, T, Tmax, xmax] = simulation_chaleur(L, T0, TL, k, q, N)
    // Construction du maillage
    h = L / N;
    x = (0:N)' * h;

    // Construction du système
    A = matrice_chaleur(N);
    b = second_membre(N, L, T0, TL, q, k);

    // Résolution + reconstitution du vecteur complet
    T = [T0; A \ b; TL];

    // Recherche de Tmax et xmax
    [Tmax, imax] = max(T);
    xmax = x(imax);

    // Tracé
    scf();
    plot(x, T, "r-");
    plot(xmax, Tmax, "ko");
    xlabel("x (m)");
    ylabel("T (°C)");
    title(msprintf("L=%g, T0=%g, TL=%g, k=%g, q=%g, N=%d", L, T0, TL, k, q, N));
    legend(["T(x)", msprintf("Tmax = %.2f °C en x = %.3f m", Tmax, xmax)], 4);
endfunction
