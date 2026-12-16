# Code

All paths are relative to this archive. Run each script from its own folder.

```
cd 03_code/package
tar -xzf soilKey-0.9.450.tar.gz
tar -xzf soilKey-0.9.450-glossic.tar.gz
```

## A_key_ceiling

Steps and scenarios: `README_benchmark.md` (its run commands show the original `cache` and `results` folders; the scripts here use the folders of this archive). `SOILKEY_PKG` picks the package copy, `KSSL_RAW` the folder with the KSSL and NASIS files. The runs use:

| Runs | Package |
|---|---|
| scenarios A to Y, Z | first run on earlier soilKey versions; rerun A to Z with 0.9.450 on a rebuilt panel gave the same accuracy tables (`04_results/A_key_ceiling/robustness_rebuilt_panel`) |
| Z2 to Z12 | `soilKey-0.9.450` |
| pedons the glossic test can reach, all scenarios | `soilKey-0.9.450-glossic` (`glossic.patch`) |

The published numbers are in `04_results/A_key_ceiling/per_pedon` (glossic fix included). `10_export_tables.R` writes the flat tables of `02_data/derived`. `11_cluster_bootstrap.R` computes the MLRA-bootstrap intervals of tables 1 and 2 (`summaries/summary_cluster_bootstrap*`) and checks that the estimates reproduce the tables. `12b_coordinate_flags.R` lists pedons whose coordinates cannot be right (`02_data/derived/coordinate_flags.csv`); `13_figure2_map.R` draws figure 2. `14_coordinate_sensitivity.R` repeats the bootstrap of tables 1 and 2 without those pedons (`summaries/summary_coordinate_sensitivity*.csv`). `run_ablation_chunks.sh` runs the ablation of section 3.3 (scenarios `Z12_no_*` in `02_classify_scenarios.R`, to `04_results/A_key_ceiling/ablation`), and `15_ablation_summary.R` summarises it. `12_figures.R` draws figures 3, 4 and 10 and writes the recall intervals (`summaries/summary_recall_cluster_bootstrap.csv`). The `run_*` scripts write to `04_results/A_key_ceiling/rerun*` and some wait for the flag file of an earlier run, which must exist or be removed from the script.

Checked on 2026-12-01: 25 pedons of scenario Z12 rerun from this archive alone; all orders and great groups equal the stored results.

## Figures

`fig_theme.R` sets the look shared by all figures (Helvetica Neue, all text in black at 8.5 pt base; inks; the outcome, sequential and diverging palettes, checked for color-vision deficiency with a palette validator; export to an SVG master, rendered to PDF and 600 dpi PNG with rsvg-convert). `fig1_study_design.py` draws figure 1, the design of the study, as hand-written SVG without reading data. `A_key_ceiling/22_detail_figures.R` draws figures 5 to 9 (confusion matrix of H, attributes missing in the undecided pedons, recall along the ladder, ablation, climate regimes) from the summaries and extra tables. `B_direct_vs_hybrid/11_diagnostic_skill_figure.R` draws figure 12 (skill of the predicted diagnostics and recall, hybrid minus direct).

## B_direct_vs_hybrid

`01_build_points.R` (points and covariates), `02_test.R` (30 folds), `03_summary.R` (table and confidence intervals), `04_figure6.R` (figure 11, from `04_results/B_direct_vs_hybrid/folds` and table 3 of the article; it also writes `fig6_by_mlra.csv` and `fig6_intervals.csv`). Design in `DESIGN.md`, with the v2 amendment (pedons at a default coordinate removed). Results of v1 are in `04_results/B_direct_vs_hybrid/v1_with_coordinate_stacks`.

## Checks added after the pre-submission review (December 2026)

| Script | What it does | Output |
|---|---|---|
| `A_key_ceiling/run_review_chunks.sh` | keys S150, S150c, T150p (S as SOLUS holds it), H_nodiag and Z12_diag (NASIS diagnostic features switched off and on) and the ablations Z12_no_col, Z12_no_bs, Z12_no_desgfilms; pedons whose input a contrast does not change keep the published result | `04_results/A_key_ceiling/review_runs/` |
| `A_key_ceiling/run_label_isolation.sh` | keys 450 random pedons in H with the recorded classification removed | `review_runs/label_isolation/summary.csv` |
| `A_key_ceiling/17_review_checks.R` | abstention from the key traces, suborder and great-group denominators, PRISM against recorded regimes, H on the pedons of test B, overlap with the soilKey benchmark | `summaries/review_*.csv` |
| `A_key_ceiling/17b_obsolete_names.R` | recorded suborders and great groups that are not 13th-edition taxa | `summaries/review_obsolete_names.csv` |
| `A_key_ceiling/18_blind_check_sample.R` | stratified sample of 48 pedons for keying by hand, without the answers | `blind_check/` (not in git) |
| `A_key_ceiling/19_vertisol_cracks.R` | the Vertisol cracks criterion read as absent when nothing is recorded | `summaries/review_vertisol_item3*.csv` |
| `A_key_ceiling/20_review_runs_summary.R` | paired contrasts of the review runs with the MLRA bootstrap, and the 2 × 2 factorials | `summaries/review_runs_*.csv` |
| `A_key_ceiling/21_expert_labels.R` | agreement between the classification as sampled, as correlated and by the laboratory, the key scored against each, and the mollic check of the Mollisols keyed as Alfisols | `summaries/expert_labels*.csv`, `02_data/derived/kssl_reference_labels.csv.gz` |
| `A_key_ceiling/23_mollic_trace.R` | trace of the key for the 681 recorded Mollisols with a mollic epipedon keyed as Alfisols in H: Mollisol test undecided (and which attributes were missing) or failed | `summaries/expert_labels_mollic_trace.csv` |
| `B_direct_vs_hybrid/07_exact_chain.R` | refits the hybrids and sums exactly over the 256 diagnostic states | `folds_exact/` |
| `B_direct_vs_hybrid/08_mlra_overlay.R` | pedons on the MLRA version 5.2 polygons | `mlra_v52_overlay.csv` |
| `B_direct_vs_hybrid/09_mlra52_test.R` | whole-MLRA test with folds from the version 5.2 polygons | `folds_v52/` |
| `B_direct_vs_hybrid/10_review_summary.R` | draws, exact and version 5.2 runs side by side | `review_testB_summary.csv`, `review_testB_recall.csv` |

`literature_search.md` holds the full queries of Sect. 2.10.
