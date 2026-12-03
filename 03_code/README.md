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

The published numbers are in `04_results/A_key_ceiling/per_pedon` (glossic fix included). `10_export_tables.R` writes the flat tables of `02_data/derived`. `11_cluster_bootstrap.R` computes the MLRA-bootstrap intervals of tables 1 and 2 (`summaries/summary_cluster_bootstrap*`) and checks that the estimates reproduce the tables. `12b_coordinate_flags.R` lists pedons whose coordinates cannot be right (`02_data/derived/coordinate_flags.csv`); `13_figure1_map.R` draws figure 1. `14_coordinate_sensitivity.R` repeats the bootstrap of tables 1 and 2 without those pedons (`summaries/summary_coordinate_sensitivity*.csv`). `run_ablation_chunks.sh` runs the ablation of section 3.3 (scenarios `Z12_no_*` in `02_classify_scenarios.R`, to `04_results/A_key_ceiling/ablation`), and `15_ablation_summary.R` summarises it. `12_figures.R` draws figures 2 to 4 and writes the recall intervals (`summaries/summary_recall_cluster_bootstrap.csv`). The `run_*` scripts write to `04_results/A_key_ceiling/rerun*` and some wait for the flag file of an earlier run, which must exist or be removed from the script.

Checked on 2026-12-01: 25 pedons of scenario Z12 rerun from this archive alone; all orders and great groups equal the stored results.

## B_direct_vs_hybrid

`01_build_points.R` (points and covariates), `02_test.R` (30 folds), `03_summary.R` (table and confidence intervals), `04_figure5.R` (figure 5, from `04_results/B_direct_vs_hybrid/folds`; it also writes `fig5_by_mlra.csv` and `fig5_intervals.csv`). Design in `DESIGN.md`, with the v2 amendment (pedons at a default coordinate removed). Results of v1 are in `04_results/B_direct_vs_hybrid/v1_with_coordinate_stacks`.
