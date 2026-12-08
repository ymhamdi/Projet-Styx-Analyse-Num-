// =====================================================================
// outils/exporter_resultats.sce : outil du dépôt, hors rapport.
// Exécute projet_chaleur.sce puis experience_libre.sce sans les modifier,
// enregistre leur sortie console et exporte leurs figures en PNG dans
// resultats/, numérotées comme dans le rapport (figures 1 à 9).
// Lancer depuis Scilab : exec("outils/exporter_resultats.sce", -1);
// =====================================================================
cd(fullpath(get_absolute_file_path("exporter_resultats.sce") + ".."));
if ~isdir("resultats") then mkdir("resultats"); end
if ~isdir("resultats/figures") then mkdir("resultats/figures"); end
close(winsid());

// ---- 1. Script principal (figures 1 à 6) ----
// Les scripts commencent par "clear" : rien ne doit être gardé en variable
// d'un exec à l'autre, d'où les chemins relatifs à pwd().
// diary(..., "new") ne remplace pas un fichier existant (Scilab 2027 en
// crée un autre, suffixé _0) : on supprime d'abord l'ancien.
deletefile("resultats/console_projet_chaleur.txt");
diary(pwd() + "/resultats/console_projet_chaleur.txt", "new");
exec("projet_chaleur.sce", -1);
diary(0);

xs2png(1, "resultats/figures/figure1_partie5_N20.png");
xs2png(2, "resultats/figures/figure2_validation_exacte.png");
xs2png(4, "resultats/figures/figure3a_source_variable_N10.png");
xs2png(3, "resultats/figures/figure3b_erreur_source_variable.png");
xs2png(5, "resultats/figures/figure4_influence_q.png");
xs2png(6, "resultats/figures/figure5_influence_k.png");
// simulation_chaleur ouvre sa propre fenêtre avec scf() : c'est la seule
// dont le numéro n'est pas entre 1 et 6.
fig_ix = setdiff(winsid(), 1:6);
xs2png(fig_ix(1), "resultats/figures/figure6_simulation_chaleur.png");
close(winsid());

// ---- 2. Expérience libre (figures 7 à 9) ----
deletefile("resultats/console_experience_libre.txt");
diary(pwd() + "/resultats/console_experience_libre.txt", "new");
exec("experience_libre.sce", -1);
diary(0);

xs2png(1, "resultats/figures/figure7_sinus_validation.png");
xs2png(2, "resultats/figures/figure8_sinus_convergence.png");
xs2png(3, "resultats/figures/figure9_sinus_influence_q0.png");
close(winsid());

mprintf("\nRésultats écrits dans resultats/ (console_*.txt et figures/*.png)\n");
