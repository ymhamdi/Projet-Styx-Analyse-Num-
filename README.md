<div align="center">

# Équation de la chaleur 1D · Différences finies

### 101 °C à 0,90 m. Résolu, vérifié, tracé en une commande.

Un script Scilab résout l'équation de la chaleur stationnaire sur 1 m, d²T/dx² = −q/k, avec un schéma centré à 3 points.<br>
Il vérifie la matrice, compare chaque solution à la solution exacte, mesure l'ordre de convergence et trace tout sur un tableau de bord.

**TP Analyse Numérique · INSAT**

[Démarrage rapide](#démarrage-rapide) · [Essayez en 5 minutes](#essayez-en-5-minutes) · [Tous les tableaux](outputs/tables_results.txt) · [Faits et sources](docs/readme-facts.md) · [Crédits et usage de l'IA](#crédits-et-usage-de-lia)

</div>

![Le tableau de bord 2 × 3 produit par le script : profil de référence avec Tmax = 101 °C à x = 0,90 m, validation contre la solution exacte pour N = 10 à 100, convergence de l'erreur en log-log, influence de la source q, influence de la conductivité k, et Tmax et temps de calcul selon N](assets/readme/hero-dashboard.png)

<div align="center">

**18 / 18** contrôles de la matrice « OK »¹ · **1,1·10⁻¹² °C** d'erreur max sur les sources du TP² · **p = 2,00** sur une source sinusoïdale³ · **101 °C** à **0,90 m** pour N = 10 à 500 · **1** commande, **8 s**, **0** dépendance hors Scilab⁴

<sub>¹ Contrôles imprimés par le script, pas une suite de tests. ² Le schéma est exact pour ces deux sources : c'est l'arrondi machine, pas une convergence. ³ Complément ajouté hors énoncé ; sur la source linéaire du TP, l'ordre n'est pas mesurable. ⁴ Mesuré sur un portable Windows 11, Scilab 2027.0.0. Chaque nombre de cette page a sa source dans <a href="docs/readme-facts.md">docs/readme-facts.md</a>.</sub>

</div>

---

## Où la barre est-elle la plus chaude ?

<img src="assets/readme/profil-reference.png" align="right" width="44%" alt="Profil de référence pour N = 20 : la température monte de 20 °C en x = 0 à un maximum de 101 °C en x = 0,90 m, puis redescend à 100 °C en x = 1 m">

Prenez une barre de 1 m. Un bout est tenu à 20 °C, l'autre à 100 °C. Elle chauffe aussi de l'intérieur, à 10 000 W/m³, avec une conductivité k = 50 W/(m·K).

Le point le plus chaud n'est pas au bout chaud. Il est à **x = 0,90 m**, à **101 °C**.

### Maintenant, changez un réglage.

- **Doublez la source** (q = 20 000 W/m³) : le pic recule à 0,70 m et monte à 118 °C.
- **Prenez un matériau 5 fois moins conducteur** (k = 10) : le pic passe à 0,58 m et 188,2 °C.
- **Raffinez le maillage** de 10 à 500 subdivisions : le pic ne bouge pas. Le calcul passe de 41 µs à 6,9 ms par résolution.

**Ce dépôt calcule ces réponses en une commande Scilab, vérifie chacune contre la solution exacte, et dit ce que vaut chaque chiffre.**

<br clear="right">

<sub>À droite : le profil de référence, N = 20, « Tmax = 101.00 °C en x = 0.90 m ». La barre est une illustration : le TP définit un domaine 1D de 1 m, pas un objet.</sub>

---

## 01 · Une équation. Une matrice tridiagonale.

<p align="center"><img src="assets/readme/diagram-stencil.svg" width="100%" alt="Du maillage au système A·T = b : les nœuds x0 à xN, les deux bords imposés à 20 °C et 100 °C, le schéma à 3 points de poids 1, −2, 1, et l'exemple N = 5 où A est 4 × 4 et b vaut −28, −8, −8, −108"></p>

Le domaine [0, L] est coupé en N subdivisions de pas h = L/N. En chaque nœud intérieur, la dérivée seconde devient un schéma centré à 3 points. On obtient N − 1 équations : un système A·T = b de taille (N − 1) × (N − 1). Les températures des bords passent dans b.

Le script vérifie `matrice_chaleur(N)` pour N = 5, 10 et 20 (Partie III, Q10–Q11) :

| Contrôle | Règle | Résultat (N = 5, 10, 20) |
|---|---|---|
| Taille | (N − 1) × (N − 1) | « OK » × 3 |
| Diagonale | −2 partout | « OK » × 3 |
| Sur- et sous-diagonale | 1 partout | « OK » × 6 |
| Ailleurs | 0, soit 3(N − 1) − 2 coefficients non nuls | « OK » × 3 |
| Symétrie | A = Aᵀ | « OK » × 3 |
| Valeurs propres | −4 sin²(jπ/2N), j = 1 … N − 1 | écart ≤ 2,0·10⁻¹⁵ |
| Second membre, N = 5 | [−28, −8, −8, −108] | identique |

Ces contrôles sont imprimés dans [`outputs/tables_results.txt`](outputs/tables_results.txt). Un « ECHEC » ne stoppe pas le script : ce ne sont pas des tests automatiques.

---

## 02 · Une parabole. Retrouvée à 10⁻¹³ près.

<table>
<tr>
<td width="58%"><img src="assets/readme/validation-exacte.png" alt="Partie VI : la solution exacte en trait noir passe par le centre des marqueurs des solutions numériques pour N = 10, 20, 50 et 100 ; l'écart maximal affiché est 7.1e-13 °C"></td>
<td>

Avec q constant, la solution exacte est une parabole (Partie VI) :

Tex(x) = −q/(2k)·x² + ((TL − T0)/L + qL/(2k))·x + T0

Le script la superpose aux solutions numériques pour N = 10, 20, 50 et 100. L'écart maximal est **7,1·10⁻¹³ °C**, pour N = 100. La figure l'affiche : « max |Tex - Tnum| = 7.1e-13 °C ».

Les marqueurs sont emboîtés, du cercle creux (N = 10) au point (N = 100), pour rester lisibles là où les maillages partagent des nœuds.

</td>
</tr>
</table>

---

## 03 · Pas d'ordre à mesurer. Puis l'ordre 2.

La Partie VII demande l'ordre de convergence p = ln(E_N / E_2N) / ln(h_N / h_2N) pour la source q(x) = q0 (1 + x/L). Résultat : l'erreur ne diminue pas quand h diminue.

<table>
<tr>
<td width="50%" valign="top">

**Source du TP · q0 (1 + x/L)** (Tableau 2)

| N | E_N (°C) | p |
|---|---|---|
| 10 | 4,3·10⁻¹⁴ | 0,00 |
| 20 | 4,3·10⁻¹⁴ | −3,74 |
| 40 | 5,7·10⁻¹³ | −0,38 |
| 80 | 7,4·10⁻¹³ | −0,55 |
| 160 | 1,1·10⁻¹² | – |

<sub>L'erreur reste au niveau de l'arrondi machine. Ces valeurs de p ne sont pas un ordre.</sub>

</td>
<td width="50%" valign="top">

**Complément · q0 sin(πx/L)** (Tableau 2b)

| N | E_N (°C) | p |
|---|---|---|
| 10 | 1,7·10⁻¹ | 2,0053 |
| 20 | 4,2·10⁻² | 2,0013 |
| 40 | 1,0·10⁻² | 2,0003 |
| 80 | 2,6·10⁻³ | 2,0001 |
| 160 | 6,5·10⁻⁴ | – |

<sub>L'erreur est divisée par 4 quand h est divisé par 2 : ordre 2.</sub>

</td>
</tr>
</table>

<p align="center"><img src="assets/readme/diagram-exactness.svg" width="100%" alt="Le terme de troncature (h²/12)·d⁴T/dx⁴ est nul pour q constant (Tex de degré 2, E_N ≤ 9,2·10⁻¹³ °C) et pour q linéaire (Tex de degré 3, E_N ≤ 1,1·10⁻¹² °C) ; il ne l'est pas pour la source sinusoïdale, où p = 2,00"></p>

Tout tient dans le terme de troncature (h²/12)·d⁴T/dx⁴. Pour q constant ou linéaire, la solution exacte est un polynôme de degré 2 ou 3. Sa dérivée quatrième est nulle, donc le schéma est **exact aux nœuds**. Il ne reste que l'arrondi, qui grandit avec N : cond(A) vaut déjà 161 pour N = 20.

Pour voir l'ordre 2, il faut une solution dont la dérivée quatrième n'est pas nulle. D'où le complément q0 sin(πx/L), ajouté hors énoncé et marqué « [complément] » sur la figure.

<p align="center"><img src="assets/readme/convergence.png" width="85%" alt="Partie VII en log-log : la série bleue de la source sinusoïdale suit la droite de référence O(h²) avec la pente mesurée p = 2.00 ; la série orange de la source du TP reste vers 10⁻¹³, avec la note « schéma exact, E_N = arrondi machine »"></p>

---

## 04 · Plus de source, plus de chaleur. Le pic se déplace.

<table>
<tr>
<td width="50%" align="center"><img src="assets/readme/influence-q.png" alt="Partie VIII.1 : cinq profils pour q = 0, 5 000, 10 000, 20 000 et 50 000 W/m³ ; q = 0 donne une droite, le profil le plus haut atteint 188 °C"><br><b>Source q</b> (Partie VIII.1)<br><sub>k = 50, N = 50. q = 0 donne une droite.</sub></td>
<td width="50%" align="center"><img src="assets/readme/influence-k.png" alt="Partie VIII.2 : quatre profils pour k = 10, 20, 50 et 100 W/(m·K) ; plus k est petit, plus le pic est haut, jusqu'à 188 °C pour k = 10"><br><b>Conductivité k</b> (Partie VIII.2)<br><sub>q = 10 000, N = 50. Plus k est petit, plus le pic monte.</sub></td>
</tr>
</table>

| q (W/m³) | 0 | 5 000 | 10 000 | 20 000 | 50 000 |
|---|---|---|---|---|---|
| Tmax (°C) | 100 | 100 | 101 | 118 | 188,2 |
| xmax (m) | 1,00 | 1,00 | 0,90 | 0,70 | 0,58 |

| k (W/(m·K)) | 10 | 20 | 50 | 100 |
|---|---|---|---|---|
| Tmax (°C) | 188,2 | 128,9 | 101 | 100 |
| xmax (m) | 0,58 | 0,66 | 0,90 | 1,00 |

- **Seul le rapport q/k compte.** q = 50 000 avec k = 50 et q = 10 000 avec k = 10 donnent le même profil.
- **Le maximum sort de la barre en dessous de q = 8 000 W/m³** (k = 50). Il est alors au bord chaud, à 100 °C. C'est le cas de q = 5 000.

Le maximum exact est en x* = k (TL − T0)/(q L) + L/2. Sources : [`part8_influence_q.csv`](outputs/part8_influence_q.csv), [`part8_influence_k.csv`](outputs/part8_influence_k.csv).

---

## 05 · Raffiner coûte. Ici, ça n'apporte rien.

<img src="assets/readme/maillage-temps.png" width="100%" alt="Partie VIII.3 en deux graphiques : en haut, Tmax reste à 101 °C pour N = 10 à 500, sur la ligne de la valeur exacte ; en bas, le temps par résolution, environ 41 µs pour N = 10 et 6.86 ms pour N = 500, en log-log">

| N | h (m) | Tmax (°C) | xmax (m) | Erreur (°C) | Temps / résolution |
|---|---|---|---|---|---|
| 10 | 0,1 | 101,000000 | 0,90 | 1,4·10⁻¹⁴ | 41 µs |
| 20 | 0,05 | 101,000000 | 0,90 | 2,8·10⁻¹⁴ | 28 µs |
| 50 | 0,02 | 101,000000 | 0,90 | 6,7·10⁻¹³ | 42 µs |
| 100 | 0,01 | 101,000000 | 0,90 | 7,1·10⁻¹³ | 131 µs |
| 500 | 0,002 | 101,000000 | 0,90 | 6,1·10⁻¹² | 6,86 ms |

- **Tmax ne bouge pas.** x = 0,90 m est un nœud pour chaque N, et le schéma est exact.
- **Le temps monte : × 52 entre N = 100 et N = 500.** A est stockée pleine : (N − 1)² cases pour 3(N − 1) − 2 coefficients non nuls.
- **Sous N ≈ 50, le temps ne dépend pas de N.** Le coût fixe de l'appel domine : N = 10 peut être plus lent que N = 20.

<sub>Temps mesurés avec `tic()`/`toc()`, moyennés sur au moins 0,2 s par N, sur un portable Windows 11. Ils changent d'un run à l'autre : de 6,9 à 8,6 ms pour N = 500 sur 4 runs. Source : <a href="outputs/table3_etude_maillage.csv">table3_etude_maillage.csv</a>.</sub>

---

## 06 · Une fonction. Toute la simulation.

<table>
<tr>
<td width="55%"><img src="assets/readme/simulation-chaleur.png" alt="Figure de simulation_chaleur pour N = 50 : le profil T(x) avec le maximum en orange, « Tmax = 101.00 °C en x = 0.900 m »"></td>
<td>

`simulation_chaleur(L, T0, TL, k, q, N)` (Partie IX) construit le maillage, résout le système, trouve Tmax et xmax, puis trace le profil.

```scilab
[x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 50, 10000, 50)
```

Résultat : **Tmax = 101 °C en xmax = 0,90 m**, sur 51 nœuds.

Attention à l'ordre des arguments : **k vient avant q**.

</td>
</tr>
</table>

<details>
<summary><b>Architecture : qui appelle quoi</b></summary>
<br>

```mermaid
flowchart LR
  F["functions_chaleur.sci<br/>8 fonctions du TP<br/>+ 3 du complément"] -->|exec| M["main_dashboard.sce"]
  M --> P3["III · A et b<br/>18 contrôles"]
  M --> P5["IV–V · N = 20<br/>Tmax, xmax"]
  M --> P6["VI · validation<br/>N = 10 … 100"]
  M --> P7["VII · Tableaux 1, 2, 2b<br/>N = 10 … 160"]
  M --> P8["VIII · q, k, maillage<br/>tic / toc"]
  M --> P9["IX · simulation_chaleur"]
  P3 & P5 & P6 & P7 & P8 & P9 --> TXT["outputs/tables_results.txt<br/>+ 7 fichiers CSV"]
  P5 & P6 & P7 & P8 & P9 --> PNG["outputs/dashboard_overview.png<br/>+ individual_plots/ : 7 PNG"]
```

Deux fichiers de code, et rien d'autre : ni paquet, ni accès réseau.

</details>

---

## Démarrage rapide

Windows 11, PowerShell, git. Chaque ligne ci-dessous a tourné le 8 décembre 2026.

```powershell
winget install --id Scilab.Scilab -e --silent --accept-package-agreements --accept-source-agreements
git clone https://github.com/ymhamdi/Projet-Styx-Analyse-Num-.git
cd Projet-Styx-Analyse-Num-
& "C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe" -nb -f main_dashboard.sce -quit
```

Durée : **8 s**. Le script imprime les Parties III à IX dans la console et réécrit les 16 fichiers de `outputs/`. D'un run à l'autre, seuls les 4 fichiers qui contiennent des temps changent.

- **Depuis l'invite Scilab**, dans le dossier du dépôt : `exec("main_dashboard.sce", -1)`. Testé avec `WScilex-cli.exe`, pas dans la console graphique.
- **`-quit`** ferme Scilab à la fin. Sans lui, Scilab attend à son invite.
- **Sous Windows, `scilab-cli` s'appelle `WScilex-cli.exe`.** Dans Scilab 2027, il trace et exporte aussi les figures.

### Essayez en 5 minutes

1. **Lancez la commande ci-dessus.** La console déroule les Parties III à IX, puis « FICHIERS GENERES ».
2. **Ouvrez [`outputs/tables_results.txt`](outputs/tables_results.txt).** Regardez les 18 « OK » de la Partie III, puis la « REMARQUE » sous le Tableau 2 : elle explique pourquoi p n'y est pas un ordre.
3. **Ouvrez `outputs/dashboard_overview.png`.** Panneau 3 : la série orange est une dizaine de décades sous la bleue. C'est l'arrondi contre la troncature. Panneau 6 : Tmax plat, temps qui monte.
4. **Dans l'invite Scilab, doublez la source :**
   ```scilab
   exec("functions_chaleur.sci", -1);
   [x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 50, 20000, 20);
   ```
   La console affiche « Tmax = 118.0000 C en x = 0.7000 m », et une figure s'ouvre. Le pic a reculé.
5. **Divisez k par 5 au lieu de doubler q :**
   ```scilab
   [x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 10, 10000, 50);
   ```
   « Tmax = 188.2000 C en x = 0.5800 m » : le même profil que q = 50 000 avec k = 50.

---

## Étiqueté honnêtement

| Ce que vous voyez | Ce que c'est vraiment |
|---|---|
| Températures, erreurs, ordres | Calculés par le script dans Scilab 2027.0.0. Ce sont des résultats numériques, pas des mesures sur un objet. |
| « une barre de 1 m » | Une illustration. Le TP définit un domaine 1D de longueur L = 1 m. |
| Temps de calcul | **Mesurés** avec `tic()`/`toc()` sur un portable Windows 11. Ils dépendent de la machine et du run. |
| p dans le Tableau 2 | Pas un ordre de convergence : E_N y est l'arrondi machine. |
| Source sinusoïdale, Tableau 2b | Un complément ajouté hors énoncé, marqué « [complément] » sur la figure. |
| « OK » de la Partie III | 18 contrôles imprimés, non bloquants. Il n'y a pas de suite de tests. |
| Images de cette page | Des copies figées de `outputs/` (commit `3da2bd1`), plus deux diagrammes dessinés pour cette page avec les valeurs du code. |
| Matériel, données réelles | Aucun. Rien n'est mesuré sur un banc, rien n'est simulé au sens d'un jumeau : tout est calcul. |

---

## Limites assumées

- **Aucun test automatique.** Les 18 contrôles de la Partie III sont imprimés ; un « ECHEC » ne stoppe rien.
- **Matrice pleine.** A garde (N − 1)² cases pour 3(N − 1) − 2 coefficients non nuls. Ça suffit jusqu'à N = 500. Un stockage creux ou l'algorithme de Thomas iraient plus loin ; ils ne sont pas faits.
- **Un seul cas physique.** Régime stationnaire, 1D, k constant, températures imposées aux deux bords. Pas de régime transitoire, pas de flux imposé.
- **L'ordre 2 se voit sur une source ajoutée.** Sur les deux sources du TP, le schéma est exact : l'ordre n'y est pas mesurable.
- **Une seule plateforme testée.** Scilab 2027.0.0 sous Windows 11. L'en-tête des scripts annonce aussi Scilab 6.x à 2025+ et une commande Linux : jamais lancés.
- **Aucune comparaison avec une expérience.** La seule référence est la solution exacte.

---

## Crédits et usage de l'IA

- **Scilab 2027.0.0**, sous licence GNU GPL v2.0, installé avec winget. C'est la seule dépendance.
- **Énoncé du TP :** l'équation, les paramètres de référence, les signatures des fonctions et les solutions exactes des Parties VI et VII.
- **Couleurs des figures :** la palette catégorielle par défaut des recommandations graphiques de Claude.
- **Usage de l'IA :** les deux scripts, les deux diagrammes et cette page ont été écrits avec **Claude Code** (Anthropic), le 8 décembre 2026, puis exécutés et vérifiés dans Scilab 2027.0.0. Chaque nombre de cette page a été vérifié contre un fichier ou un run, listé dans [`docs/readme-facts.md`](docs/readme-facts.md). Chaque image est une sortie du script ou un diagramme dessiné pour cette page.
- Ce dépôt est un travail d'étudiant. Ce n'est pas une publication de l'INSAT, et il n'engage pas l'équipe enseignante.

---

## Équipe

**Youssef El Mhamdi**, seul auteur.

---

## Documentation

| Fichier | Contenu |
|---|---|
| [`outputs/tables_results.txt`](outputs/tables_results.txt) | Toute la sortie console : Parties III à IX |
| [`table1_erreur_q_constant.csv`](outputs/table1_erreur_q_constant.csv) · [`table2_convergence_q_variable.csv`](outputs/table2_convergence_q_variable.csv) · [`table2b_convergence_q_sinus.csv`](outputs/table2b_convergence_q_sinus.csv) | Tableaux 1, 2 et 2b (Partie VII) |
| [`table3_etude_maillage.csv`](outputs/table3_etude_maillage.csv) | Tableau 3 (Partie VIII.3) |
| [`part5_profil_N20.csv`](outputs/part5_profil_N20.csv) | Le profil N = 20, nœud par nœud, avec la solution exacte |
| [`part8_influence_q.csv`](outputs/part8_influence_q.csv) · [`part8_influence_k.csv`](outputs/part8_influence_k.csv) | Parties VIII.1 et VIII.2 |
| [`docs/readme-facts.md`](docs/readme-facts.md) | La source de chaque nombre de cette page |

---

## Arborescence

```
.
├── functions_chaleur.sci   # les 8 fonctions du TP + 3 du complément (source sinusoïdale)
├── main_dashboard.sce      # le script maître : Parties III à IX, tableaux, figures
├── outputs/                # tables_results.txt, 7 CSV, dashboard_overview.png
│   └── individual_plots/   # les 7 figures pour le rapport (PNG)
├── docs/                   # readme-facts.md : la source de chaque nombre
└── assets/readme/          # les images de cette page : copies figées de outputs/ + 2 diagrammes
```

Licence : aucune pour l'instant (pas de fichier `LICENSE`).
