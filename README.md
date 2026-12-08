<div align="center">

# Résolution numérique de l'équation de la chaleur par différences finies

### 101 °C à 0,90 m. Résolu sous Scilab, vérifié contre la solution exacte.

Le code et les résultats du rapport de projet de travaux pratiques d'analyse numérique : une barre de 1 m, chauffée de l'intérieur, ses deux extrémités à 20 °C et 100 °C. On remplace d²T/dx² = −q/k par un système linéaire tridiagonal, on le résout, on valide, on mesure l'erreur et l'influence de chaque paramètre.

**Université de Carthage · INSAT · Filière Informatique Industrielle et Automatique, 3e année · Groupe IIA 3/2 · 2026-2027**

[Démarrage rapide](#démarrage-rapide) · [Le rapport et ce dépôt](#le-rapport-et-ce-dépôt) · [Écarts avec le rapport](#écarts-avec-le-rapport) · [Sortie console](resultats/console_projet_chaleur.txt) · [Faits et sources](docs/readme-facts.md) · [Équipe](#équipe)

</div>

<p align="center"><img src="resultats/figures/figure6_simulation_chaleur.png" alt="Sortie de simulation_chaleur(1, 20, 100, 50, 10000, 100) : le profil T(x) en rouge monte de 20 °C en x = 0 jusqu'à un maximum marqué d'un cercle, puis redescend à 100 °C en x = 1 m ; la légende indique « Tmax = 101.00 °C en x = 0.900 m »"><br><sub>Figure 6 du rapport · sortie de <code>simulation_chaleur(1, 20, 100, 50, 10000, 100)</code></sub></p>

<div align="center">

**101 °C** à **x = 0,9 m** · **≤ 1,1·10⁻¹² °C** d'erreur sur les deux sources du sujet¹ · **p = 2,00** sur l'expérience libre² · **3** fichiers Scilab, **0** dépendance hors Scilab

<sub>¹ Le schéma est exact pour ces sources : l'écart restant est l'arrondi machine. ² Source sinusoïdale q0 sin(πx/L), section 10 du rapport. Chaque nombre de cette page a sa source dans <a href="docs/readme-facts.md">docs/readme-facts.md</a>.</sub>

</div>

---

## Le problème

On étudie la distribution de température T(x) dans une **barre métallique homogène et fine**, de longueur L, dont les deux extrémités sont maintenues à des températures fixées. La barre est le siège d'une source de chaleur de puissance volumique q, et le régime est supposé permanent :

d²T/dx² = −q/k, 0 < x < L, T(0) = T0, T(L) = TL

| L | T0 | TL | k | q |
|---|---|---|---|---|
| 1 m | 20 °C | 100 °C | 50 W m⁻¹ K⁻¹ | 10 000 W m⁻³ |

Le problème a une solution exacte, ce qui permet de valider la méthode. Mais la démarche, remplacer l'équation différentielle par un système linéaire, sert aussi là où aucune solution exacte n'existe.

---

## 1–2 · Discrétisation et système linéaire

<p align="center"><img src="assets/readme/diagram-stencil.svg" width="100%" alt="Du maillage au système A·T = b : les nœuds x0 à xN, les deux bords imposés à 20 °C et 100 °C, le schéma à 3 points de poids 1, −2, 1, et l'exemple N = 5 où A est 4 × 4 et b vaut −28, −8, −8, −108"></p>

[0, L] est divisé en N sous-intervalles de pas h = L/N, avec xi = ih. Le développement de Taylor donne

(Ti−1 − 2Ti + Ti+1)/h² = T''(xi) + (h²/12)·T⁽⁴⁾(xi) + O(h⁴)

L'approximation est d'ordre 2, et l'erreur est nulle quand T est un polynôme de degré ≤ 3. En chaque point intérieur : Ti−1 − 2Ti + Ti+1 = −qh²/k, soit N − 1 équations A·T = b, avec A tridiagonale (−2 sur la diagonale, 1 à côté).

Pour N = 5, qh²/k = 10 000 × 0,04 / 50 = 8 (Tableau 1 du rapport) :

| Ligne | Source | Condition à gauche | Condition à droite | bi |
|---|---|---|---|---|
| 1 | −8 | −T0 = −20 | 0 | **−28** |
| 2 | −8 | 0 | 0 | **−8** |
| 3 | −8 | 0 | 0 | **−8** |
| 4 | −8 | 0 | −TL = −100 | **−108** |

---

## 3–4 · Construction et résolution sous Scilab

Toutes les fonctions sont dans [`chaleur.sci`](chaleur.sci) :

| Fonction | Rôle | Section |
|---|---|---|
| `matrice_chaleur(N)` | A, de taille (N − 1) × (N − 1) : −2·I + diag(1, ±1) | 3.1 |
| `second_membre(N, L, T0, TL, q, k)` | b pour une source uniforme | 3.2 |
| `resolution_chaleur(N, L, T0, TL, q, k, source)` | pas, maillage x = (0:N)'·h, A, b, A \ b, puis [T0; T_int; TL]. `source` vaut `"uniforme"` (défaut) ou `"variable"` | 4 |
| `T_exacte(x, L, T0, TL, q, k)` | solution exacte, source uniforme | 6 |
| `second_membre_variable(N, L, T0, TL, q0, k)` | b pour q(x) = q0 (1 + x/L) | 7.1 |
| `T_exacte_variable(x, L, T0, TL, q0, k)` | solution exacte, source variable | 7.1 |
| `simulation_chaleur(L, T0, TL, k, q, N)` | tout le calcul, Tmax, xmax et le tracé | 9 |

A \ b applique une factorisation LU avec pivot partiel. Pour N = 5, `projet_chaleur.sce` affiche **(T0, …, T5) = (20, 52, 76, 92, 100, 100) °C**.

---

## 5–6 · Première simulation et validation

<table>
<tr>
<td width="50%"><img src="resultats/figures/figure1_partie5_N20.png" alt="Figure 1, Partie V, N = 20 : la température monte de 20 °C en x = 0, de plus en plus lentement, atteint 101 °C vers x = 0,9 m puis redescend à 100 °C en x = 1 m"></td>
<td width="50%"><img src="resultats/figures/figure2_validation_exacte.png" alt="Figure 2, Partie VI : la solution exacte en trait noir et les solutions numériques pour N = 10, 20, 50 et 100 sont superposées sur toute la barre"></td>
</tr>
<tr>
<td align="center"><sub>Figure 1 · Distribution de température, N = 20</sub></td>
<td align="center"><sub>Figure 2 · Solution exacte et N = 10, 20, 50, 100</sub></td>
</tr>
</table>

- **La température n'est pas monotone.** Elle monte de 20 °C à un maximum de **101 °C en x = 0,9 m**, puis redescend à 100 °C en x = L. Le profil est concave, comme l'impose T'' = −q/k < 0 : une partie de la chaleur sort par l'extrémité droite, alors même que c'est la plus chaude des deux.
- **Solution exacte :** Texact(x) = −q/(2k)·x² + ((TL − T0)/L + qL/(2k))·x + T0, soit **−100x² + 180x + 20**. Son maximum est en x = 0,9 m, à 101 °C.
- **Les courbes sont confondues pour tous les N.** Texact est un polynôme de degré 2, donc T⁽⁴⁾ = 0 : le schéma est exact aux nœuds. Seul reste l'arrondi flottant, de l'ordre de 10⁻¹³.

---

## 7 · Étude de l'erreur

E_N = maxᵢ |Texact(xi) − Tnum(xi)|, et l'ordre apparent p = ln(E_N / E_2N) / ln(h_N / h_2N).

<table>
<tr>
<td width="40%" valign="top">

**Source uniforme** (Tableau 2)

| N | h (m) | E_N (°C) |
|---|---|---|
| 10 | 0,1 | 1,4211e-14 |
| 20 | 0,05 | 2,8422e-14 |
| 40 | 0,025 | 5,4001e-13 |
| 80 | 0,0125 | 6,1107e-13 |
| 160 | 0,00625 | 9,2371e-13 |

</td>
<td width="60%" valign="top">

**Source variable q0 (1 + x/L)** (Tableau 3)

| N | E_N, ce dépôt | p | E_N, rapport | p, rapport |
|---|---|---|---|---|
| 10 | 2,8422e-14 | −0,585 | 4,2633e-14 | 0,000 |
| 20 | 4,2633e-14 | −3,737 | 4,2633e-14 | −3,737 |
| 40 | 5,6843e-13 | −0,379 | 5,6843e-13 | −0,433 |
| 80 | 7,3896e-13 | −0,547 | 7,6739e-13 | −0,549 |
| 160 | 1,0800e-12 | – | 1,1227e-12 | – |

</td>
</tr>
</table>

<p align="center"><img src="assets/readme/diagram-exactness.svg" width="100%" alt="Le terme de troncature (h²/12)·d⁴T/dx⁴ est nul pour la source uniforme (Texact de degré 2, E_N ≤ 9,2·10⁻¹³ °C) et pour la source variable (Texact de degré 3, E_N ≤ 1,1·10⁻¹² °C) ; il ne l'est pas pour la source sinusoïdale de l'expérience libre, où p = 2,00"></p>

Dans les deux cas, l'erreur reste au niveau de la précision machine et croît un peu avec N : un système plus grand accumule plus d'arrondis. Pour la source variable, Texact(x) = −(100/3)x³ − 100x² + (640/3)x + 20 est un polynôme de degré 3. T⁽⁴⁾ est encore nul et le schéma reste exact. **Les valeurs de p ne mesurent donc pas un ordre de convergence** : ce sont des rapports entre erreurs d'arrondi. Pour observer p = 2, il faut une solution qui ne soit pas un polynôme de degré ≤ 3 : c'est l'objet de l'[expérience libre](#10--expérience-libre--source-sinusoïdale).

<table>
<tr>
<td width="50%"><img src="resultats/figures/figure3a_source_variable_N10.png" alt="Figure 3, à gauche : source variable, la solution exacte en noir et la solution numérique N = 10 en rouge, confondues"></td>
<td width="50%"><img src="resultats/figures/figure3b_erreur_source_variable.png" alt="Figure 3, à droite : E_N en fonction de h en log-log pour la source variable ; l'erreur reste entre 10⁻¹⁴ et 10⁻¹² et augmente quand h diminue"></td>
</tr>
<tr>
<td align="center"><sub>Figure 3 · Source variable, N = 10</sub></td>
<td align="center"><sub>Figure 3 · E_N en fonction de h (log-log)</sub></td>
</tr>
</table>

<sub>Les erreurs du Tableau 3 sont des arrondis : leurs derniers chiffres changent avec la version de Scilab et la machine. Voir les [écarts avec le rapport](#écarts-avec-le-rapport).</sub>

---

## 8 · Simulation paramétrique (N = 100)

<table>
<tr>
<td width="50%" align="center"><img src="resultats/figures/figure4_influence_q.png" alt="Figure 4 : profils pour q = 0, 5 000, 10 000, 20 000 et 50 000 W/m³ ; q = 0 donne une droite de 20 à 100 °C, q = 50 000 un dôme qui monte jusqu'à environ 188 °C"><br><sub>Figure 4 · Influence de q (k = 50)</sub></td>
<td width="50%" align="center"><img src="resultats/figures/figure5_influence_k.png" alt="Figure 5 : profils pour k = 10, 20, 50 et 100 W/(m·K) ; plus k est petit, plus le profil est bombé, jusqu'à 188 °C pour k = 10"><br><sub>Figure 5 · Influence de k (q = 10 000)</sub></td>
</tr>
</table>

| q (W/m³) | 0 | 5 000 | 10 000 | 20 000 | 50 000 |
|---|---|---|---|---|---|
| Tmax (°C) | 100,00 | 100,00 | 101,00 | 118,00 | 188,20 |
| xmax (m) | 1,00 | 1,00 | 0,90 | 0,70 | 0,58 |

| k (W/(m·K)) | 10 | 20 | 50 | 100 |
|---|---|---|---|---|
| Tmax (°C) | 188,20 | 128,90 | 101,00 | 100,00 |
| xmax (m) | 0,58 | 0,66 | 0,90 | 1,00 |

- **Plus q augmente, plus le profil se bombe.** Tmax monte, et le maximum se rapproche du milieu. Sa position exacte est x* = k(TL − T0)/(qL) + L/2, qui tend vers L/2 quand q → +∞. Pour q = 5 000, x* = 1,3 > L : le maximum reste au bord droit.
- **q = 0 donne une droite**, T(x) = T0 + (TL − T0)·x/L, avec un flux constant.
- **Plus k augmente, plus le profil se rapproche de cette droite.** Un matériau plus conducteur évacue la même chaleur avec des gradients plus faibles.
- **Seul le rapport q/k compte.** k = 10 avec q = 10 000 donne exactement le même profil que k = 50 avec q = 50 000.

### 8.3 · Influence du maillage

| N | h (m) | Tmax (°C) | xmax (m) | Erreur (°C) | Temps (s), ce dépôt | Temps (s), rapport |
|---|---|---|---|---|---|---|
| 10 | 0,1 | 101,0000 | 0,900 | 1,421e-14 | 9,912e-5 | 1,490e-5 |
| 20 | 0,05 | 101,0000 | 0,900 | 2,842e-14 | 1,440e-4 | 1,936e-5 |
| 50 | 0,02 | 101,0000 | 0,900 | 6,679e-13 | 9,740e-5 | 5,450e-5 |
| 100 | 0,01 | 101,0000 | 0,900 | 7,105e-13 | 2,132e-4 | 2,135e-4 |
| 500 | 0,002 | 101,0000 | 0,900 | 6,111e-12 | 9,876e-3 | 2,404e-2 |

<sub>Temps : moyenne de 50 résolutions (tic/toc). Ils dépendent de la machine ; seule leur évolution relative compte. Le rapport donne 6,025e-12 °C d'erreur pour N = 500.</sub>

- **Raffiner n'apporte rien ici.** La solution exacte est obtenue dès N = 10. Dans le cas général, l'erreur décroît en h² : doubler N la divise par 4, mais le gain devient vite négligeable devant la précision utile.
- **Le coût monte vite.** Entre N = 100 et N = 500, le rapport mesure un temps multiplié par environ **110**, proche du facteur 5³ = 125 attendu pour une factorisation LU d'une matrice pleine, en **O(N³)**. Sur la machine de ce dépôt, ce facteur a varié de 46 à 61 sur trois runs.
- **La matrice est tridiagonale.** Un stockage creux (sparse) ou l'algorithme de Thomas ramèneraient le coût à O(N).

---

## 9 · Mini-projet : `simulation_chaleur`

`simulation_chaleur(L, T0, TL, k, q, N)` construit le maillage et le pas, assemble A et b, résout, reconstitue le vecteur complet, cherche le maximum et trace le profil. La figure en tête de page est sa sortie pour N = 100 : **Tmax = 101 °C en xmax = 0,9 m**.

```scilab
exec("chaleur.sci", -1);
[x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 50, 10000, 100);
```

Attention à l'ordre des arguments : **k vient avant q**.

---

## 10 · Expérience libre : source sinusoïdale

Avec les deux sources du sujet, le schéma reproduit exactement la solution : on ne peut pas y observer l'ordre de convergence. L'expérience libre ne change qu'une étape, le terme source, et choisit une source dont la solution n'est pas polynomiale. Elle est maximale au milieu de la barre et nulle aux extrémités :

q(x) = q0 sin(πx/L), q0 = 10 000 W m⁻³ · Texact(x) = (q0/k)(L/π)² sin(πx/L) + (TL − T0)·x/L + T0

La matrice A ne change pas : seul b change, bi = −(q0h²/k)·sin(πxi/L). Le code est dans [`experience_libre.sce`](experience_libre.sce).

<table>
<tr>
<td width="50%"><img src="resultats/figures/figure7_sinus_validation.png" alt="Figure 7 : source sinusoïdale, la solution exacte et les solutions numériques N = 5 et N = 10 suivent la même courbe croissante de 20 °C à 100 °C"></td>
<td width="50%"><img src="resultats/figures/figure8_sinus_convergence.png" alt="Figure 8 : E_N en fonction de h en log-log ; les cinq points sont alignés sur une droite de pente 2, de 6,5·10⁻⁴ °C pour h = 0,00625 à 0,17 °C pour h = 0,1"></td>
</tr>
<tr>
<td align="center"><sub>Figure 7 · Exacte, N = 5 et N = 10</sub></td>
<td align="center"><sub>Figure 8 · E_N en fonction de h (log-log)</sub></td>
</tr>
</table>

| N | h (m) | E_N (°C) | p |
|---|---|---|---|
| 10 | 0,1 | 1,6749e-1 | 2,005 |
| 20 | 0,05 | 4,1718e-2 | 2,001 |
| 40 | 0,025 | 1,0420e-2 | 2,000 |
| 80 | 0,0125 | 2,6044e-3 | 2,000 |
| 160 | 0,00625 | 6,5105e-4 | – |

<sub>Tableau 7 du rapport, identique ici.</sub>

- **Quand h est divisé par 2, l'erreur est divisée par 4 : p = 2,00**, comme le prévoit le développement de Taylor.
- **La taille de l'erreur colle à la théorie.** L'erreur de troncature est bornée par (h²/12)·M4, avec M4 = max |T⁽⁴⁾| = (q0/k)(π/L)² ≈ 1974. Le principe du maximum discret donne E_N ≤ (L²/8)·(h²/12)·M4, soit **E10 ≤ 0,206 °C**, pour 0,167 °C mesuré.

<table>
<tr>
<td width="50%"><img src="resultats/figures/figure9_sinus_influence_q0.png" alt="Figure 9 : profils de la source sinusoïdale pour q0 = 0, 10 000, 20 000 et 50 000 ; q0 = 0 est une droite, q0 = 50 000 monte jusqu'à environ 165 °C"></td>
<td>

| q0 (W/m³) | Tmax (°C) | xmax (m) |
|---|---|---|
| 0 | 100,00 | 1,00 |
| 10 000 | 100,00 | 1,00 |
| 20 000 | 108,83 | 0,72 |
| 50 000 | 164,55 | 0,58 |

<sub>Tableau 8 et Figure 9, N = 100.</sub>

</td>
</tr>
</table>

À puissance maximale égale, la source sinusoïdale chauffe moins que la source uniforme. Sa puissance moyenne vaut (2/π)·q0 ≈ 0,64 q0, et elle s'annule aux extrémités. Pour q0 = 10 000, le profil reste monotone et ne dépasse pas TL. Pour q0 = 50 000, Tmax = 164,55 °C, contre 188,20 °C pour la source uniforme. Quand la source augmente, le maximum se rapproche du centre, là où la source est la plus forte et la chaleur la plus loin des extrémités qui l'évacuent.

---

## Conclusion

Les différences finies transforment le problème aux limites en un système linéaire tridiagonal A·T = b. La matrice traduit l'opérateur de dérivation, et le second membre regroupe la source et les conditions aux limites. Changer de source ne modifie que le second membre.

Le schéma est exact quand la solution est un polynôme de degré ≤ 3, ce qui est le cas des deux sources du sujet : les erreurs observées y sont des arrondis. L'expérience libre retrouve l'ordre théorique p = 2. Seul le rapport q/k gouverne le profil, et le choix du maillage est un compromis entre une précision qui progresse en h² et un coût qui croît vite avec N.

---

## Démarrage rapide

Windows 11, PowerShell, git. Chaque ligne ci-dessous a tourné le 8 décembre 2026.

```powershell
winget install --id Scilab.Scilab -e --silent --accept-package-agreements --accept-source-agreements
git clone https://github.com/ymhamdi/Projet-Styx-Analyse-Num-.git
cd Projet-Styx-Analyse-Num-
& "C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe" -nb -f projet_chaleur.sce -quit
& "C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe" -nb -f experience_libre.sce -quit
```

`projet_chaleur.sce` affiche les sections 3 à 9 dans la console (environ 6 s, démarrage de Scilab compris), et `experience_libre.sce` la section 10 (environ 5 s).

- **Comme dans le rapport**, on peut aussi ouvrir le script dans SciNotes et l'exécuter, ou taper `exec("projet_chaleur.sce", -1)` dans la console Scilab. Dans les deux cas, il faut être dans le dossier de `chaleur.sci`. Testé avec `WScilex-cli.exe`, pas dans SciNotes.
- **`-quit`** ferme Scilab à la fin, figures comprises. Sans lui, Scilab reste à son invite et les figures restent ouvertes.
- **Pour réécrire [`resultats/`](resultats/)** (les deux sorties console et les figures 1 à 9 en PNG) :
  ```powershell
  & "C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe" -nb -f outils/exporter_resultats.sce -quit
  ```
  Environ 8 s. D'un run à l'autre, seuls les temps de `console_projet_chaleur.txt` changent.

### Essayez en 5 minutes

1. **Lancez `projet_chaleur.sce`.** Dans la sortie, la Partie IV donne les températures pour N = 5 (20, 52, 76, 92, 100, 100), et la Partie VII.1 explique pourquoi p n'y est pas un ordre.
2. **Dans la console Scilab, doublez la source :**
   ```scilab
   exec("chaleur.sci", -1);
   [x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 50, 20000, 20); Tmax, xmax
   ```
   Scilab affiche Tmax = 118 et xmax = 0,7, et la légende de la figure dit « Tmax = 118.00 °C en x = 0.700 m ». Le pic a reculé.
3. **Divisez k par 5 au lieu de doubler q :**
   ```scilab
   [x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 10, 10000, 50); Tmax, xmax
   ```
   Tmax = 188,2 et xmax = 0,58 : le même profil que q = 50 000 avec k = 50.
4. **Lancez `experience_libre.sce`** et regardez p passer à 2,00.

---

## Le rapport et ce dépôt

| Dans le rapport | Dans ce dépôt |
|---|---|
| Annexe A.1, `chaleur.sci` | [`chaleur.sci`](chaleur.sci) |
| Annexe A.2, `projet_chaleur.sce` | [`projet_chaleur.sce`](projet_chaleur.sce) |
| Annexe A.3, `experience_libre.sce` | [`experience_libre.sce`](experience_libre.sce) |
| N = 5, Tableaux 2 à 6 | [`resultats/console_projet_chaleur.txt`](resultats/console_projet_chaleur.txt) |
| Tableaux 7 et 8 | [`resultats/console_experience_libre.txt`](resultats/console_experience_libre.txt) |
| Figures 1 à 9 | [`resultats/figures/`](resultats/figures/), un PNG par figure, numérotés comme dans le rapport |

Les trois fichiers de code sont recopiés de l'annexe A. Seuls les espaces d'alignement et les apostrophes, typographiques dans le PDF et droites dans le code Scilab, peuvent différer. [`outils/exporter_resultats.sce`](outils/exporter_resultats.sce) n'est pas dans le rapport : il lance les deux scripts sans les modifier et enregistre leurs sorties.

## Écarts avec le rapport

Lancé ici avec Scilab 2027.0.0 sous Windows 11, le code de l'annexe redonne à l'identique les résultats pour N = 5, les Tableaux 2, 4, 5, 7 et 8, et 101 °C en x = 0,9 m. La borne E10 ≤ 0,206 se recalcule aussi (0,2056). Deux types de valeurs diffèrent :

- **Les erreurs d'arrondi**, de 10⁻¹⁴ à 10⁻¹² °C. Dans le Tableau 3, N = 10 donne 2,8422e-14 ici contre 4,2633e-14 dans le rapport, N = 80 7,3896e-13 contre 7,6739e-13, et N = 160 1,0800e-12 contre 1,1227e-12. Les p changent en conséquence. Dans le Tableau 6, N = 500 donne 6,111e-12 contre 6,025e-12. Ces chiffres dépendent de la version de Scilab et de la bibliothèque d'algèbre linéaire, et le rapport ne dit pas avec quelle version il a été calculé. La conclusion ne change pas : ce sont des arrondis, et p n'y est pas un ordre.
- **Les temps du Tableau 6.** Ils dépendent de la machine : entre N = 100 et N = 500, un facteur 110 dans le rapport, de 46 à 61 ici.

---

## Étiqueté honnêtement

| Ce que vous voyez | Ce que c'est vraiment |
|---|---|
| Températures, erreurs, ordres | Calculés par le code du rapport dans Scilab 2027.0.0. Ce sont des résultats numériques, pas des mesures sur une barre réelle. |
| Temps de calcul | Mesurés avec `tic()`/`toc()`, en moyenne sur 50 résolutions. Ils dépendent de la machine et du run. |
| p du Tableau 3 | Pas un ordre de convergence : un rapport entre erreurs d'arrondi. |
| Figures | Sorties des scripts du rapport, exportées en PNG par `outils/exporter_resultats.sce`, plus deux diagrammes dessinés pour cette page avec les valeurs du code. |
| Colonnes « rapport » | Recopiées du rapport PDF. Le PDF lui-même n'est pas dans ce dépôt. |

## Limites assumées

- **Matrice pleine.** A garde (N − 1)² cases pour 3(N − 1) − 2 coefficients non nuls, d'où le coût en O(N³). Un stockage creux ou l'algorithme de Thomas iraient plus loin ; ils ne sont pas faits.
- **Un seul cas physique.** Régime permanent, 1D, k constant, températures imposées aux deux bords.
- **L'ordre 2 ne se voit que sur l'expérience libre.** Sur les deux sources du sujet, le schéma est exact.
- **L'expérience libre est une proposition.** L'en-tête de `experience_libre.sce` la présente comme une « PROPOSITION, à valider avec le Volet 4 ».
- **Aucun test automatique**, et une seule plateforme testée : Scilab 2027.0.0 sous Windows 11.

---

## Crédits et usage de l'IA

- **Scilab 2027.0.0**, sous licence GNU GPL v2.0, installé avec winget. C'est la seule dépendance.
- **Sujet du TP :** l'équation, les données de référence et les questions Q1 à Q30 auxquelles répond le rapport.
- **Code :** l'annexe A du rapport.
- **Usage de l'IA :** la mise en dépôt (recopie du code de l'annexe, `outils/exporter_resultats.sce`, les deux diagrammes et cette page) a été faite avec **Claude Code** (Anthropic) le 8 décembre 2026, puis exécutée et vérifiée dans Scilab 2027.0.0. Chaque nombre de cette page a été vérifié contre un fichier, un run ou le rapport, listé dans [`docs/readme-facts.md`](docs/readme-facts.md).
- Ce dépôt est un travail d'étudiants. Ce n'est pas une publication de l'INSAT, et il n'engage pas l'équipe enseignante.

## Équipe

Réalisé par **Senda Derouiche**, **Youssef El Mhamdi**, **Abdelwahed Eloued**, **Mayssam Hergli** et **Malek Soltany**, Groupe IIA 3/2, année universitaire 2026-2027.

---

## Arborescence

```
.
├── chaleur.sci             # les fonctions (annexe A.1)
├── projet_chaleur.sce      # le script principal, sections 3 à 9 (annexe A.2)
├── experience_libre.sce    # l'expérience libre, section 10 (annexe A.3)
├── outils/
│   └── exporter_resultats.sce   # hors rapport : lance les deux scripts, écrit resultats/
├── resultats/              # les deux sorties console
│   └── figures/            # les figures 1 à 9 du rapport (PNG)
├── docs/                   # readme-facts.md : la source de chaque nombre
└── assets/readme/          # les deux diagrammes de cette page
```

Licence : aucune pour l'instant (pas de fichier `LICENSE`).
