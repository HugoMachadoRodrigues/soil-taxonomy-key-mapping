# Attributes needed to classify soils with Soil Taxonomy from soil property maps: code, derived data and results

Archive of the article "Attributes needed to classify soils with Soil Taxonomy from soil property maps in the conterminous United States". It holds the code, the exact soilKey source, the derived data and the results behind every table and figure.

Version 1.8, 16 December 2026: the record and the article take a new title ("Attributes needed to classify soils with Soil Taxonomy from soil property maps in the conterminous United States"); files otherwise as in version 1.7. Version 1.7, 16 December 2026: every figure redrawn in one visual system (shared theme in `03_code/fig_theme.R`: all text in black, palettes checked for color-vision deficiency; each figure saved as an SVG master and rendered to PDF and 600 dpi PNG), Figure 1 drawn as SVG by `03_code/fig1_study_design.py` in place of `fig1_study_design.R`, and the manuscript text revised (formal statement of the methods); no result changed. Version 1.6, 3 December 2026: the trace of the key for the 681 recorded Mollisols with a mollic epipedon keyed as Alfisols in scenario H (`03_code/A_key_ceiling/23_mollic_trace.R`, `summaries/expert_labels_mollic_trace.csv`), and the text of the article revised accordingly; no earlier result changed. Version 1.5: six new figures of the detailed results (`03_code/A_key_ceiling/22_detail_figures.R`, `03_code/B_direct_vs_hybrid/11_diagnostic_skill_figure.R`), figure files named without numbers, the confusion and ablation tables replaced by figures; no result changed. Version 1.4: moves the bar labels of Fig. 4 that the recall intervals covered; no result changed. Version 1.3: redesigned figures and tables (new figures of the study design and of the agreement between experts; figure scripts renumbered; no result changed). Version 1.2 added the agreement between expert classifications (`21_expert_labels.R`). Version 1.1 corrected the suborder and great-group denominators and Table 5; version 1.0 of 2 December 2026 preceded the review corrections.

## What the study did

- **Key ceiling.** 26,726 pedons of the USDA-NRCS soil characterization database (KSSL), linked to their NASIS field descriptions, were keyed with the R package soilKey under 27 nested scenarios of what the Keys to Soil Taxonomy may read. The scenarios run from laboratory data alone to all recorded attributes, and from the properties the SOLUS maps hold to everything the key reads. An ablation then removed each group of attributes from the full set. Intervals come from a bootstrap of whole major land resource areas (MLRAs; B = 2000).
- **Direct against hybrid.** For 12,660 pedons in 247 MLRAs, a random forest that predicts the order directly was compared with a hybrid that predicts the diagnostic features from 1 km covariates and applies an order rule. Three validations were used: random, whole MLRAs left out, and regions left out.

## Layout

| Folder | Contents |
|---|---|
| `03_code/A_key_ceiling/` | building the pedon panel, keying the scenarios, summaries, bootstrap, ablation, figures 2 to 10 (figure 1 is drawn by `03_code/fig1_study_design.py`) |
| `03_code/B_direct_vs_hybrid/` | covariates, points, the 30 validation folds, summary, figures 11 and 12; `DESIGN.md` is the design fixed before the full run, with its two amendments |
| `03_code/package/` | `soilKey-0.9.450.tar.gz` (the version used), `soilKey-0.9.450-glossic.tar.gz` (the same with the glossic-horizon fix) and `glossic.patch` (the fix as a diff) |
| `02_data/derived/` | flat tables of the pedons, soil climate regimes, point tables of test B, the official 1 km covariate stack |
| `02_data/prism/` | PRISM 1991–2020 monthly normals used for the soil climate regimes |
| `02_data/raw/official/MLRA_52_2022/` | MLRA v5.2 boundaries (USDA-NRCS, 2022), drawn in figures 2 and 11 |
| `04_results/A_key_ceiling/` | per-pedon results of every scenario, key traces, diagnoses, summaries, ablation, glossic rerun, robustness rerun |
| `04_results/B_direct_vs_hybrid/` | folds, predictions, summaries and logs of the primary run (v3); `v1_with_coordinate_stacks` and `v2_unofficial_covariates` are the earlier runs kept as sensitivity analyses |
| `04_results/extra_tables/` | further tables, not part of the article |
| `01_manuscript/tables/`, `01_manuscript/figures/` | the tables and figures as they appear in the article |
| `environment.txt` | R version and package versions |
| `MANIFEST.sha256` | SHA-256 of every file in this archive |

Data dictionary and sources: `02_data/README.md`. Step-by-step instructions for the code: `03_code/README.md` and `03_code/A_key_ceiling/README_benchmark.md`.

## Where each table and figure comes from

| Article | Script | Result files |
|---|---|---|
| Table 1, key ceiling | `03_code/A_key_ceiling/04_summarise.R`, `11_cluster_bootstrap.R` | `04_results/A_key_ceiling/summaries/summary_accuracy.csv`, `summary_cluster_bootstrap*.csv` |
| Table 2, attribute ladder | same | `summary_cluster_bootstrap_gains.csv` |
| Fig. 5, confusion matrix of scenario H | `03_code/A_key_ceiling/16_results_checks.R`, `22_detail_figures.R` | `summary_results_checks_H_confusion.csv`, `summary_results_checks_H_precision.csv` |
| Fig. 8, ablation | `run_ablation_chunks.sh`, `15_ablation_summary.R`, `22_detail_figures.R` | `04_results/A_key_ceiling/ablation/`, `summaries/summary_ablation.csv` |
| Table 3, direct against hybrid | `03_code/B_direct_vs_hybrid/02_test.R`, `03_summary.R`, `06_secondary_tests.R` | `04_results/B_direct_vs_hybrid/summary_v3.txt`, `secondary_tests.csv` |
| Fig. 1, design of the study | `03_code/fig1_study_design.py` (no data read; SVG written directly) | `01_manuscript/figures/study_design.*` |
| Fig. 2, pedon map | `03_code/A_key_ceiling/13_figure2_map.R` | `01_manuscript/figures/pedon_map.*` |
| Figs. 3, 4 and 10 | `03_code/A_key_ceiling/12_figures.R` (after `21_expert_labels.R`) | `01_manuscript/figures/attribute_ladder.*`, `key_outcomes.*`, `expert_agreement.*`, `summaries/summary_recall_cluster_bootstrap.csv` |
| Trace of the recorded Mollisols with a mollic epipedon keyed as Alfisols (sections 3.6 and 4.4) | `03_code/A_key_ceiling/23_mollic_trace.R` (after `21_expert_labels.R`) | `summaries/expert_labels_mollic_trace.csv` |
| Figs. 6, 7 and 9 | `03_code/A_key_ceiling/22_detail_figures.R` | `01_manuscript/figures/missing_attributes.*`, `recall_ladder.*`, `regimes.*` |
| Fig. 11 | `03_code/B_direct_vs_hybrid/04_figure6.R` | `01_manuscript/figures/direct_vs_hybrid.*`, `04_results/B_direct_vs_hybrid/fig6_*.csv` |
| Look of the figures (black text, validated palettes, SVG master rendered to PDF and PNG) | `03_code/fig_theme.R` | |
| Fig. 12, diagnostic skill (Sect. 3.7) | `03_code/B_direct_vs_hybrid/05_diagnostic_skill.R`, `11_diagnostic_skill_figure.R` | `diagnostic_skill.csv`, `01_manuscript/figures/diagnostic_skill.*` |
| Coordinate sensitivity | `12b_coordinate_flags.R`, `14_coordinate_sensitivity.R` | `02_data/derived/coordinate_flags.csv`, `summaries/summary_coordinate_sensitivity*.csv` |
| Checks of Sect. 3.1 to 3.7 and 4.4 added after the pre-submission review (abstention, denominators, regimes, obsolete names, label isolation, Vertisol cracks, S as SOLUS holds it, the diagnostic lookup, 2 × 2 factorials) | `run_review_chunks.sh`, `run_label_isolation.sh`, `17_review_checks.R`, `17b_obsolete_names.R`, `19_vertisol_cracks.R`, `20_review_runs_summary.R` | `04_results/A_key_ceiling/review_runs/`, `summaries/review_*.csv` |
| Exact probabilities and version 5.2 MLRA polygons in the direct-against-hybrid test (Sect. 3.7) | `03_code/B_direct_vs_hybrid/07_exact_chain.R` to `10_review_summary.R` | `04_results/B_direct_vs_hybrid/folds_exact/`, `folds_v52/`, `review_testB_*.csv` |

## How to reproduce

Software: R 4.6.2 with the packages in `environment.txt`. Install soilKey from the copy in this archive, not from CRAN, so that the version matches:

```
R CMD INSTALL 03_code/package/soilKey-0.9.450.tar.gz
```

The glossic runs use `soilKey-0.9.450-glossic.tar.gz`; the scripts pick the copy through the environment variable `SOILKEY_PKG`.

What this archive reproduces on its own:

- every table, figure and interval of the article, from the per-pedon results in `04_results/A_key_ceiling/per_pedon` and the folds in `04_results/B_direct_vs_hybrid`;
- the whole direct-against-hybrid test (`02_test.R` onwards), from `02_data/derived/test_data.rds`, `points.rds` and `covariates_official_1km.tif`.

Keying the pedons again (scenarios A to Z12) also needs the two source databases. Because of their size (6.1 GB, 2.1 GB packed) they are deposited unchanged in a companion Zenodo record, "Attributes needed to classify soils with Soil Taxonomy from soil property maps: frozen source databases (KSSL 2023 and NASIS 2021)", https://doi.org/10.5281/zenodo.25298152:

- the KSSL GeoPackage release of 13 January 2023, `ncss_labdata.gpkg`, USDA-NRCS NCSS Lab Data Mart, <https://ncsslabdatamart.sc.egov.usda.gov/>;
- the NASIS morphological snapshot of 14 September 2021, `NASIS_Morphological_09142021.sqlite`.

Put them in one folder and point `KSSL_RAW` to it. `01_build_panel.R` then rebuilds the pedon panel. The online versions of both databases change over time, so later releases may give slightly different numbers. A check run on 1 December 2026 rekeyed 25 pedons of scenario Z12 from these files and this code; all orders and great groups matched the stored results.

The covariate source layers (GMTED2010, Annual NLCD 2021, USGS SGMC, MODIS MOD13A3 EVI) are not included (5 GB); `02_data/README.md` lists the exact products, and `03_code/B_direct_vs_hybrid/00_official_covariates.R` builds `covariates_official_1km.tif` from them.

Not included on purpose: the 1 km covariate stack used in the v1 and v2 runs of test B, which is not an official product, and the point tables of v2 that hold values extracted from it. The summaries, folds and logs of those runs are included.

## Licences

- Code (`03_code/`, except `03_code/package/`): MIT licence, see `LICENSE`.
- Derived data, results, tables and figures: Creative Commons Attribution 4.0 International (CC BY 4.0), see `LICENSE-data.md`.
- `03_code/package/`: soilKey is distributed under the MIT licence; its own `LICENSE` file is inside each tarball.
- Third-party data: KSSL, NASIS and the MLRA boundaries are USDA-NRCS products in the public domain. The PRISM normals in `02_data/prism/` are redistributed under the PRISM terms of use, which allow free reproduction and redistribution with attribution: PRISM Group, Oregon State University, <https://prism.oregonstate.edu>, accessed 1 December 2026. The PRISM Group keeps ownership of these data, which are provided as is.

## Citation

Please cite the article and this archive. Machine-readable metadata are in `CITATION.cff`.

The development repository of this archive is https://github.com/HugoMachadoRodrigues/soil-taxonomy-key-mapping.
