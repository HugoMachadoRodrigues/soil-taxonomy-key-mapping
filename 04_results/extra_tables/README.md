# Extra result tables (not part of the article)

The article has no supplement and no appendix: the numbers it needs are in its text and main tables. These tables were used to write and check the Results and go to the code and data archive. They are no longer cited by table number in the text (Table S7 is the article's Table 3). Intervals are 95 % percentile intervals; the source script is given for each.

| Table | File | Content | Script |
|---|---|---|---|
| S1a | `tableS1a_cluster_sensitivity_accuracy.csv` | Order accuracy of every scenario with binomial, MLRA, MLRA-without-missing and 2° grid-block intervals; width ratio MLRA/binomial | `03_code/A_key_ceiling/11_cluster_bootstrap.R` |
| S1b | `tableS1b_cluster_sensitivity_contrasts.csv` | Ladder steps and contrasts under the three cluster definitions | same |
| S2a | `tableS2a_coordinate_sensitivity_accuracy.csv` | Accuracies with and without the 1,203 pedons with impossible coordinates | `14_coordinate_sensitivity.R` |
| S2b | `tableS2b_coordinate_sensitivity_contrasts.csv` | Ladder steps and contrasts with and without them | same |
| S3 | `tableS3_by_classification_date.txt` | Order and great-group accuracy and recall by classification date (since 1990, 1999, 2014); point estimates | `07_by_classdate.R` |
| S4 | `tableS4_extra_contrasts.csv` | Paired contrasts cited in the text and not in S1b (B-A, C-B, D-C, E-C, F-E, F-C, T-S, U-S, suborder and great-group H-F, H-C and F-C, Aridisol recall, structure against clay films) | `11b_extra_contrasts.R` |
| S5a | `tableS5a_recall_by_order_all_scenarios.csv` | Recall (%) by recorded order in every scenario | `04_summarise.R` |
| S5b | `tableS5b_recall_intervals_S_X_Z12_H.csv` | Recall by order with MLRA intervals for S, X, Z12 and H (Fig. 4) | `12_figures.R` |
| S6 | `tableS6_precision_by_order_H.csv` | Precision (user's accuracy) by assigned order, scenario H | `16_results_checks.R` |
| S7 | `tableS7_confusion_matrix_H.csv` | Confusion matrix, scenario H (rows recorded, columns assigned) | same |
| S8 | `tableS8_ablation_recall_by_order.csv` | Recall by order in Z12 and with each group removed | same |
| S9 | `tableS9_direct_vs_hybrid_secondary_tests.csv` | Kappa and balanced accuracy differences by scheme; extrapolation test (differences between schemes of hybrid minus direct) | `03_code/B_direct_vs_hybrid/06_secondary_tests.R` |
| S10 | `tableS10_diagnostic_skill.csv` | Prevalence, AUC (with MLRA or region interval), Brier score and Brier skill score of each predicted diagnostic, by scheme; added after the results | `05_diagnostic_skill.R` |
