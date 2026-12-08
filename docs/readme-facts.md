# README facts: every number and claim, with its source

The root `README.md` uses only facts from this table. Each row gives the value, where it comes
from, and its status:

- **main**: in a file on `main` @ `3da2bd1` (the only commit so far).
- **outputs**: in a results file committed on `main` @ `3da2bd1`. These files were written by the
  run of `main_dashboard.sce` on 2026-12-08 11:58 (Scilab 2027.0.0, Windows 11).
- **run 8 Dec**: produced by the command shown, on 2026-12-08, on a fresh clone of `main` @ `3da2bd1`.
- **measured**: a wall-clock time. It depends on the machine and changes from run to run.
- **theory**: a mathematical statement, checked by a numerical result given in the same row.

There is **no automated test suite** in this repo (no test file, no test runner). The script
prints 18 checks on the matrix; they are reported as such, never as "tests".

## The project

| # | Claim | Value | Source | Status |
|---|---|---|---|---|
| P1 | Subject | TP Analyse Numérique, "Résolution numérique de l'équation de la chaleur stationnaire 1D par différences finies centrées (Volet 2 : Scilab)" | `functions_chaleur.sci` lines 3–4 | main |
| P2 | Equation | d²T/dx² = −q/k on [0, L], T(0) = T0, T(L) = TL | `functions_chaleur.sci` line 6 | main |
| P3 | Reference case | L = 1 m, T0 = 20 °C, TL = 100 °C, k = 50 W/(m·K), q = 10 000 W/m³ | `main_dashboard.sce` lines 341–345 | main |
| P4 | Scheme | T(i−1) − 2 T(i) + T(i+1) = −q h²/k at interior nodes i = 1…N−1; A is (N−1)×(N−1), −2 on the diagonal, 1 above and below; b(1) −= T0, b(N−1) −= TL | `functions_chaleur.sci` lines 8–10, 21–45 | main |
| P5 | Functions | 8 TP functions (`matrice_chaleur`, `second_membre`, `second_membre_var`, `resolution_chaleur`, `resolution_chaleur_var`, `T_exact`, `T_exact_var`, `simulation_chaleur`) + 3 "complément (hors énoncé)" (`second_membre_sin`, `resolution_chaleur_sin`, `T_exact_sin`) = 11 | `grep -c "^function" functions_chaleur.sci` → 11; lines 21–195 | main |
| P6 | Variable source | q(x) = q0 (1 + x/L), q0 = 10 000 W/m³ | `functions_chaleur.sci` line 54; `main_dashboard.sce` line 470 (`q` passed as `q0`) | main |
| P7 | Complement source | q(x) = q0 sin(πx/L), exact solution q0 L²/(k π²) sin(πx/L) + (TL−T0) x/L + T0 | `functions_chaleur.sci` lines 168–198 | main |
| P8 | Only dependency | Scilab. `main_dashboard.sce` only loads `functions_chaleur.sci`; no network call, no other package | `main_dashboard.sce` line 319 (`exec`); whole file | main |
| P9 | Scilab version used | `scilab-2027.0.0` | `outputs/tables_results.txt` line 5; `WScilex-cli.exe -nb -e "disp(getversion())"` | run 8 Dec |
| P10 | Scilab licence | GNU GPL v2.0 (since Scilab 6.0.0) | `C:\Program Files\scilab-2027.0.0\COPYING` lines 1–8 | run 8 Dec |
| P11 | Repo | public; 1 commit (`3da2bd1`, Youssef El Mhamdi, 2026-12-08); 0 commits carry a `Co-authored-by` trailer | `gh repo view --json visibility`; `git log origin/main` | run 8 Dec |
| P12 | AI use | the two scripts were written with Claude Code (Anthropic) in a session on 2026-12-08, then run and checked in Scilab 2027.0.0; the plot palette is the default categorical palette of Claude's chart guidance | this session; `main_dashboard.sce` lines 331–335 (`PAL`, `RAMP5`, `RAMP4`) | main |
| P13 | Code size | 197 + 669 = 866 lines | `wc -l functions_chaleur.sci main_dashboard.sce` | main |
| P14 | Team | Youssef El Mhamdi, sole author | owner's answer at Checkpoint 1 (8 Dec); `git log` shows one author | owner |
| P15 | Event line | "TP Analyse Numérique · INSAT" | owner's answer at Checkpoint 1 (8 Dec) | owner |
| P16 | Links | no demo video, no Volet 1 document to link | owner's answer at Checkpoint 1 (8 Dec) | owner |
| P17 | "une barre de 1 m" | an illustration chosen by the owner: the TP defines a 1D domain of length L = 1 m, not a physical object | owner's answer at Checkpoint 1; P2, P3 | owner |
| P18 | README images | `assets/readme/*.png` are byte copies of `outputs/` @ `3da2bd1` (frozen, so captions keep matching after a re-run) | `cp` from `outputs/`; same sizes as X4 | main |
| P19 | From the TP statement | the equation, the reference parameters, the function signatures and the exact solutions of Parties VI and VII were given in the owner's brief, which quotes the TP | owner's brief (session, 8 Dec); not in the repo | owner |
| P20 | Licence | no `LICENSE` file in the repo | `ls LICENSE*` → none | main |
| P21 | Storage of A | dense: `eye(n, n)` + `diag(…)`, (N−1)² entries for 3(N−1)−2 non-zeros | `functions_chaleur.sci` lines 26–30; R1 (nnz) | main |

## Results (q constant unless stated)

| # | Claim | Value | Source | Status |
|---|---|---|---|---|
| R1 | Matrix checks | **18 / 18 "OK"**, 0 "ECHEC": size, diagonal, upper, lower, zeros elsewhere, symmetry, for N = 5, 10, 20. Printed checks: the script does not stop on "ECHEC" | `outputs/tables_results.txt` lines 11–15, 25–29, 44–48; `grep -o '\bOK\b' … \| wc -l` → 18 | outputs |
| R2 | Eigenvalues of A vs −4 sin²(jπ/2N) | max gap 8.88e-16 (N=5), 6.66e-16 (N=10), 2.00e-15 (N=20) | `outputs/tables_results.txt` lines 16, 30, 49 | outputs |
| R3 | cond₂(A) | 9.47 (N=5), 39.9 (N=10), 161 (N=20) | `outputs/tables_results.txt` lines 17, 31, 50 | outputs |
| R4 | b for N = 5 | [−28, −8, −8, −108] (h = 0.2, q h²/k = 8) | `outputs/tables_results.txt` lines 72–73 | outputs |
| R5 | Reference profile, N = 20 | **Tmax = 101.000000 °C at x = 0.9000 m**; the exact continuous maximum is the same | `outputs/tables_results.txt` lines 100–101; `outputs/part5_profil_N20.csv` row i = 18 | outputs |
| R6 | Partie VI, max \|Tex − Tnum\| | 1.421e-14 (N=10), 2.842e-14 (N=20), 6.679e-13 (N=50), 7.105e-13 (N=100) | `outputs/tables_results.txt` lines 103–110 | outputs |
| R7 | Tableau 1 (q constant), E_N | 1.421e-14, 2.842e-14, 5.400e-13, 6.111e-13, 9.237e-13 for N = 10, 20, 40, 80, 160 | `outputs/table1_erreur_q_constant.csv` | outputs |
| R8 | Tableau 2 (q = q0(1+x/L)), E_N and p | E_N = 4.263e-14, 4.263e-14, 5.684e-13, 7.390e-13, 1.080e-12; p = 0.00, −3.74, −0.38, −0.55. **p is not a convergence order here** (E_N is round-off) | `outputs/table2_convergence_q_variable.csv`; remark at `outputs/tables_results.txt` lines 133–137 | outputs |
| R9 | Tableau 2b (q = q0 sin(πx/L), complement), E_N and p | E_N = 1.675e-1, 4.172e-2, 1.042e-2, 2.604e-3, 6.511e-4; p = 2.0053, 2.0013, 2.0003, 2.0001; mean **p = 2.0018** | `outputs/table2b_convergence_q_sinus.csv`; `outputs/tables_results.txt` line 148 | outputs |
| R10 | Largest error, TP sources (Tableaux 1 + 2, N ≤ 160) | **1.08e-12 °C** (q linear, N = 160) | max of R7 and R8 | outputs |
| R11 | Why the TP sources are exact | the centred difference has truncation error (h²/12) T⁗ + O(h⁴); Tex is degree 2 (q constant) or 3 (q linear), so T⁗ = 0 and the scheme is exact at the nodes; R7/R8 show round-off only; R9 shows p → 2 when T⁗ ≠ 0 | `functions_chaleur.sci` lines 168–175; R7, R8, R9 | theory |
| R12 | Influence of q (k = 50, N = 50) | q = 0 → 100 °C at 1.00 m; 5 000 → 100 °C at 1.00 m; 10 000 → 101 °C at 0.90 m; 20 000 → 118 °C at 0.70 m; 50 000 → 188.2 °C at 0.58 m | `outputs/part8_influence_q.csv` | outputs |
| R13 | Influence of k (q = 10 000, N = 50) | k = 10 → 188.2 °C at 0.58 m; 20 → 128.9 °C at 0.66 m; 50 → 101 °C at 0.90 m; 100 → 100 °C at 1.00 m | `outputs/part8_influence_k.csv` | outputs |
| R14 | Mesh study, Tmax | 101.0000000000 °C at 0.9000 m for N = 10, 20, 50, 100, 500 (x = 0.9 m is a node for each N) | `outputs/table3_etude_maillage.csv` | outputs |
| R15 | Mesh study, h and error | h = 0.1, 0.05, 0.02, 0.01, 0.002; error 1.421e-14, 2.842e-14, 6.679e-13, 7.105e-13, 6.111e-12 for N = 10, 20, 50, 100, 500 | `outputs/table3_etude_maillage.csv` column `Erreur` | outputs |
| R16 | Time per solve (committed run) | 41 µs (N=10), 28 µs (N=20), 42 µs (N=50), 131 µs (N=100), **6.86 ms (N=500)**, shown rounded as 6.9 ms; mean of `nrep` solves, ≥ 0.2 s per N, `tic()`/`toc()` | `outputs/table3_etude_maillage.csv` column `Temps_s`; `main_dashboard.sce` lines 573–590 | measured |
| R17 | Time spread, N = 500 | 6.86 to 8.55 ms (shown rounded: 6.9 to 8.6 ms) over the 4 runs recorded on 8 Dec (8.553e-3, 8.053e-3, 6.861e-3 committed, 8.426e-3 fresh clone) | session logs; fresh clone `outputs/table3_etude_maillage.csv` | measured |
| R18 | Time growth | ×52 time for ×5 N between N = 100 and 500 (exponent ≈ 2.5). The printed note "A\b en O(N^3)" is the theoretical cost of a dense solve | R16; `outputs/tables_results.txt` line 180 | measured / theory |
| R19 | Small-N timing | N = 10 can time slower than N = 20 (41 µs vs 28 µs); below N ≈ 50 the fixed cost of the call dominates. A 3-pass test gave 26 µs for N=10 on pass 1, then 53 µs after the N = 500 solves | committed R16; 3-pass timing test (session, 8 Dec) | measured |
| R21 | Where the maximum is | Tex depends on q and k only through q/k; its maximum is at x* = k (TL−T0)/(q L) + L/2. With the reference values it is inside the bar only if q > 8 000 W/m³ (x* < 1 m); for q ≤ 8 000 the maximum is the end at 100 °C. Check: q = 5 000 → 100 °C at 1.00 m (R12) | `functions_chaleur.sci` line 92; `main_dashboard.sce` line 426; R12 | theory |
| R22 | Same q/k, same profile | q = 50 000 with k = 50 and q = 10 000 with k = 10 both give 188.2 °C at 0.58 m | R12 and R13, same row values | outputs |
| R23 | Ratios used in the hook | q doubled (10 000 → 20 000); k = 10 is 5× below k = 50; mesh 10 → 500 subdivisions; time 41 µs → 6.86 ms | P3, R12, R13, R14, R16 | outputs / measured |
| R20 | Partie IX | `simulation_chaleur(1, 20, 100, 50, 10000, 50)` → Tmax = 101.000000 °C, xmax = 0.9000 m, 51 nodes | `outputs/tables_results.txt` lines 184–185 | outputs |

## Run and outputs

| # | Claim | Value | Source | Status |
|---|---|---|---|---|
| X1 | Install | `winget install --id Scilab.Scilab -e` installed Scilab 2027.0.0 to `C:\Program Files\scilab-2027.0.0` | install log, 8 Dec | run 8 Dec |
| X2 | One command | in PowerShell, on a fresh clone: `& "C:\Program Files\scilab-2027.0.0\bin\WScilex-cli.exe" -nb -f main_dashboard.sce -quit` → exit code 0, **8.1 s**, 16 files in `outputs/` | `Measure-Command` on 8 Dec 12:12 | run 8 Dec |
| X3 | Reproducible | the fresh run rewrote only 4 timing-dependent files (`table3_etude_maillage.csv`, `tables_results.txt`, `dashboard_overview.png`, `part8_mesh_perf.png`); the 12 other files came out byte-identical | `git status --short` in the fresh clone | run 8 Dec |
| X4 | Outputs | 16 files: 1 `.txt`, 7 `.csv`, 8 `.png` (1 dashboard 1540×822, 6 panels 1084×592, `part9_simulation.png` 884×472) | `ls -R outputs`; PNG headers | outputs |
| X5 | Windows CLI mode | in Scilab 2027.0.0, `WScilex-cli.exe` runs in mode "NW" and can draw and export figures; `-nw` is no longer accepted by `Scilex.exe` | `getscilabmode()` → `NW`; `Scilex.exe -nw` → "Argument "-nw" is no longer supported." | run 8 Dec |
| X7 | From the Scilab prompt | `exec('main_dashboard.sce', -1)` in the repo folder, through `WScilex-cli.exe -nb -e`: reaches "FICHIERS GENERES", writes the repo's own `outputs/`. **Not tried in the graphical console** | fresh clone, 8 Dec | run 8 Dec |
| T1 | Tour step, q doubled | `exec("functions_chaleur.sci", -1); [x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 50, 20000, 20);` prints "Tmax = 118.0000 C en x = 0.7000 m" | fresh clone, run through `WScilex-cli.exe -nb -f`, 8 Dec | run 8 Dec |
| T2 | Tour step, k = 10 | `[x, T, Tmax, xmax] = simulation_chaleur(1, 20, 100, 10, 10000, 50);` prints "Tmax = 188.2000 C en x = 0.5800 m" | same run as T1 | run 8 Dec |
| X6 | Not run | the Linux command and the "-nwni" (no-graphics) path in the script header; Scilab versions other than 2027.0.0 | — | not verified |

## Contradictions and stale claims found (listed, not fixed)

| # | Where | What it says | What is true |
|---|---|---|---|
| C1 | `main_dashboard.sce` lines 9 and 625 | "6 figures" individuelles | the script writes 7 PNGs to `outputs/individual_plots/` (`part9_simulation.png` too) |
| C2 | `functions_chaleur.sci` line 13 | "Compatible Scilab 6.x / 2023 / 2024 / 2025+" | only run on Scilab 2027.0.0 (X6) |
| C3 | `main_dashboard.sce` lines 14–16 | Linux `scilab-cli` command; "-nwni" mode gives tables only | never run (X6); on Windows the CLI is `WScilex-cli.exe` and it draws (X5) |
| C4 | `outputs/tables_results.txt` line 180 | "A\b en O(N^3)" | theoretical for a dense solve; measured exponent ≈ 2.5 between N = 100 and 500 (R18) |
| C5 | the original brief for this work (not in the repo) | Tableau 2 should confirm "p ≈ 2.00" | E_N is round-off, p = 0.00 … −3.74 is not an order (R8, R11); p ≈ 2 appears only with the complement source (R9) |
| C6 | the original brief (not in the repo) | run with `scilab-cli -nb -f main_dashboard.sce` | on Windows the binary is `WScilex-cli.exe`, and `-quit` is needed to exit (X2) |
