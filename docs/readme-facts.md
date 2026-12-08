# README facts: every number and claim, with its source

The root `README.md` uses only facts from this table. Each row gives the value, where it comes
from, and its status:

- **code**: in one of the three code files. They are the report's annex A, and their line numbers
  match the annex (`chaleur.sci` 126 lines, `projet_chaleur.sce` 212, `experience_libre.sce` 107).
- **resultats**: in a file of `resultats/`, written by `outils/exporter_resultats.sce` on
  2026-12-08 (Scilab 2027.0.0, Windows 11) and committed on branch `alignement-rapport`.
- **report**: printed in the PDF report "Résolution numérique de l'équation de la chaleur par
  différences finies" (23 pages, Groupe IIA 3/2, 2026-2027). The PDF is not in the repo.
- **run 8 Dec**: produced by the command shown, on 2026-12-08.
- **measured**: a wall-clock time. It depends on the machine and changes from run to run.
- **theory**: a mathematical statement, checked by a numerical result in the same row.

There is **no automated test suite** in this repo.

## The project

| # | Claim | Value | Source | Status |
|---|---|---|---|---|
| P1 | Title and affiliation | "Résolution numérique de l'équation de la chaleur par différences finies", rapport de projet, Travaux pratiques d'analyse numérique; Université de Carthage, INSAT, Filière Informatique Industrielle et Automatique, 3e année; Groupe IIA 3/2, année universitaire 2026-2027 | report, cover page | report |
| P2 | Team | Senda Derouiche, Youssef El Mhamdi, Abdelwahed Eloued, Mayssam Hergli, Malek Soltany ("Réalisé par"); no roles given | report, cover page | report |
| P3 | Physical setting | "une barre métallique homogène et fine, de longueur L", ends at fixed temperatures, volumetric source q, steady state | report, Introduction | report |
| P4 | Equation | d²T/dx² = −q/k on 0 < x < L, T(0) = T0, T(L) = TL | report, eq. (1); `chaleur.sci` line 3 | report, code |
| P5 | Reference data | L = 1 m, T0 = 20 °C, TL = 100 °C, k = 50 W m⁻¹ K⁻¹, q = 10 000 W m⁻³ | report, Introduction; `projet_chaleur.sce` lines 10–14 | report, code |
| P6 | Code files | `chaleur.sci` (functions), `projet_chaleur.sce` (main script, Parties III–IX), `experience_libre.sce` (section 10) | report, annex A.1–A.3 | code |
| P7 | Functions in `chaleur.sci` | `matrice_chaleur` (l. 13), `second_membre` (l. 25), `second_membre_variable` (l. 37), `resolution_chaleur` (l. 51, optional `source` = "uniforme"/"variable"), `T_exacte` (l. 84), `T_exacte_variable` (l. 93), `simulation_chaleur` (l. 102) | `grep -n "^function" chaleur.sci` | code |
| P8 | Mesh | x = (0:N)'·h | `chaleur.sci` lines 60, 105 | code |
| P9 | Storage of A | dense: `-2*eye(n, n) + diag(...)`, (N−1)² entries for 3(N−1)−2 non-zeros | `chaleur.sci` lines 13–18 | code |
| P10 | Solver | `A \ b`, LU with partial pivoting | `chaleur.sci` line 73; report, section 4 | code, report |
| P11 | Variable source | q(x) = q0 (1 + x/L), q0 = 10 000 | `chaleur.sci` lines 34–43; `projet_chaleur.sce` line 95 | code |
| P12 | Free experiment | q(x) = q0 sin(πx/L), q0 = 10 000; exact solution (q0/k)(L/π)² sin(πx/L) + (TL − T0)x/L + T0; functions `second_membre_sinus`, `T_exacte_sinus`, `resolution_sinus` | `experience_libre.sce` lines 21, 30–49; report, section 10 | code, report |
| P13 | Free experiment status | header says "PROPOSITION, à valider avec le Volet 4" | `experience_libre.sce` lines 2–3 | code |
| P14 | Export tool | `outils/exporter_resultats.sce` is not in the report. It runs both scripts unchanged, saves their console output with `diary` and exports figures 1–9 with `xs2png` | `outils/exporter_resultats.sce` | code |
| P15 | Only dependency | Scilab; the scripts only `exec("chaleur.sci")`, no network, no package | `projet_chaleur.sce` line 7; `experience_libre.sce` line 19 | code |
| P16 | Scilab version used | 2027.0.0, Windows 11 | `C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe` | run 8 Dec |
| P17 | Scilab licence | GNU GPL v2.0 | `C:\Program Files\scilab-2027.0.0\COPYING` | run 8 Dec |
| P18 | Licence of this repo | none (no `LICENSE` file) | `ls LICENSE*` → none | code |
| P19 | AI use | the copy of annex A into files, the export tool, the two diagrams and the README were made with Claude Code (Anthropic) on 2026-12-08, then run in Scilab 2027.0.0 | this session | run 8 Dec |
| P20 | Questions | the report answers questions Q1 to Q30 of the subject | report, sections 1–9 | report |

## Results (this repo)

All values below were printed by the report's code, run with `outils/exporter_resultats.sce`.

| # | Claim | Value | Source | Status |
|---|---|---|---|---|
| R1 | b for N = 5 | (−28, −8, −8, −108) | `resultats/console_projet_chaleur.txt`, after "Vérification de b" | resultats |
| R2 | Solution for N = 5 | (T0 … T5) = (20, 52, 76, 92, 100, 100) °C at x = 0, 0.2, …, 1 | same file, lines 30–35 | resultats |
| R3 | Maximum, N = 20 | Tmax = 101.00 °C at x = 0.90 m | same file, line 38 | resultats |
| R4 | Exact maximum | Tmax = 101.0000 °C at x = 0.900 m | same file, line 84; theory: −100x² + 180x + 20 is maximal at x = 0.9 | resultats, theory |
| R5 | Table 2 (uniform) | E_N = 1.4211e-14, 2.8422e-14, 5.4001e-13, 6.1107e-13, 9.2371e-13 for N = 10, 20, 40, 80, 160 | same file, lines 42–46 | resultats |
| R6 | Table 3 (variable) | E_N = 2.8422e-14, 4.2633e-14, 5.6843e-13, 7.3896e-13, 1.0800e-12; p = −0.585, −3.737, −0.379, −0.547 | same file, lines 52–56 | resultats |
| R7 | Table 4 (q, k = 50, N = 100) | q = 0, 5000, 10000, 20000, 50000 → Tmax 100.00, 100.00, 101.00, 118.00, 188.20 at xmax 1.00, 1.00, 0.90, 0.70, 0.58 | same file, lines 64–68 | resultats |
| R8 | Table 5 (k, q = 10000, N = 100) | k = 10, 20, 50, 100 → Tmax 188.20, 128.90, 101.00, 100.00 at xmax 0.58, 0.66, 0.90, 1.00 | same file, lines 72–75 | resultats |
| R9 | Table 6, errors | N = 10, 20, 50, 100, 500 → 1.421e-14, 2.842e-14, 6.679e-13, 7.105e-13, 6.111e-12; Tmax 101.0000 at 0.900 for every N | same file, lines 79–83 | resultats |
| R10 | Table 6, times | 9.912e-05, 1.440e-04, 9.740e-05, 2.132e-04, 9.876e-03 s (mean of 50 solves) | same file, lines 79–83 | measured |
| R11 | Time ratio N = 500 / N = 100 | 46 (committed run: 9.876e-3 / 2.132e-4); 56 (7.590e-3 / 1.355e-4) and 61 (7.927e-3 / 1.290e-4) on two other runs the same day | three runs on 8 Dec | measured |
| R12 | Mini-project | `simulation_chaleur(1, 20, 100, 50, 10000, 100)` → Tmax = 101.0000 °C at xmax = 0.90 m | same file, line 87 | resultats |
| R13 | Table 7 (sine) | E_N = 1.6749e-01, 4.1718e-02, 1.0420e-02, 2.6044e-03, 6.5105e-04; p = 2.005, 2.001, 2.000, 2.000 | `resultats/console_experience_libre.txt`, lines 4–8 | resultats |
| R14 | Table 8 (sine, N = 100) | q0 = 0, 10000, 20000, 50000 → Tmax 100.00, 100.00, 108.83, 164.55 at xmax 1.00, 1.00, 0.72, 0.58 | same file, lines 12–15 | resultats |
| R15 | Figures | 10 PNG in `resultats/figures/`, report figures 1–9 (figure 3 has two panels: 3a, 3b) | `ls resultats/figures` | resultats |
| R16 | Run times | `projet_chaleur.sce` 6.3 and 9.2 s, `experience_libre.sce` 4.8 and 6.9 s, `outils/exporter_resultats.sce` 7.8 and 10.6 s, Scilab start-up included | `WScilex-cli.exe -nb -f <script> -quit`, timed from bash (working copy) and from PowerShell (fresh clone of the branch) | measured |
| R17 | Tour | `simulation_chaleur(1, 20, 100, 50, 20000, 20)` → Tmax 118, xmax 0.7; `simulation_chaleur(1, 20, 100, 10, 10000, 50)` → Tmax 188.2, xmax 0.58 | `WScilex-cli.exe -nb -e "exec('chaleur.sci', -1); ..." -quit` | run 8 Dec |
| R18 | Re-run | after `outils/exporter_resultats.sce` on a fresh clone, `git status` shows only `resultats/console_projet_chaleur.txt` modified (the figures and the other log are byte-identical) | fresh clone, 8 Dec | run 8 Dec |

## Theory (checked numerically)

| # | Claim | Value | Check | Status |
|---|---|---|---|---|
| T1 | Truncation error | (h²/12)·T⁽⁴⁾: zero when T is a polynomial of degree ≤ 3 | R5, R6 (round-off only) vs R13 (p = 2) | theory |
| T2 | Exact solution, uniform | −q/(2k)x² + ((TL−T0)/L + qL/(2k))x + T0 = −100x² + 180x + 20 | R4 | theory |
| T3 | Exact solution, variable | −(q0/k)(x²/2 + x³/(6L)) + ((TL−T0)/L + 2q0L/(3k))x + T0 = −(100/3)x³ − 100x² + (640/3)x + 20 | R6 (E_N ≤ 1.1e-12) | theory |
| T4 | Position of the maximum | x* = k(TL−T0)/(qL) + L/2; q = 5000 → 1.3 > L (maximum at the right end) | R7 | theory |
| T5 | Only q/k matters | k = 10, q = 10000 and k = 50, q = 50000 give the same profile | R7, R8 (188.20 at 0.58 in both) | theory |
| T6 | Error bound, sine | M4 = (q0/k)(π/L)² ≈ 1974; E_N ≤ (L²/8)(h²/12)M4 → E10 ≤ 0.2056, measured 0.1675 | report section 10 F; recomputed in Scilab on 8 Dec | theory |
| T7 | Mean sine power | (2/π)q0 ≈ 0.64 q0 | report section 10 H | theory |
| T8 | Cost of the dense LU | O(N³): factor 5³ = 125 from N = 100 to 500 | report section 8.3 | theory |

## Report values that differ here

| # | Claim | Report | This repo | Why |
|---|---|---|---|---|
| D1 | Table 3, N = 10 | 4.2633e-14, p = 0.000 | 2.8422e-14, p = −0.585 | round-off; depends on the Scilab version and linear-algebra library |
| D2 | Table 3, N = 40 | p = −0.433 | p = −0.379 | follows from D3 |
| D3 | Table 3, N = 80 | 7.6739e-13, p = −0.549 | 7.3896e-13, p = −0.547 | round-off |
| D4 | Table 3, N = 160 | 1.1227e-12 | 1.0800e-12 | round-off |
| D5 | Table 6, N = 500, error | 6.025e-12 | 6.111e-12 | round-off |
| D6 | Table 6, times | 1.490e-5, 1.936e-5, 5.450e-5, 2.135e-4, 2.404e-2 s; ratio ≈ 110 | R10, R11 | machine |

The report does not say which Scilab version it used. Every other value printed in the report
(R1–R5, R7–R9 errors up to N = 100, R12–R14, T6) is identical here.
