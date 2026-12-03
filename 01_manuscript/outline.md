# Article outline

Version of 2026-12-02. **[DONE]** = number computed; **[RUNNING]** = test in progress; **[TODO]** = not done.

The full text is in `sections/`; the assembled manuscript is `manuscript.docx` for Environmental Research Communications (IOP free format; `.pdf` from LibreOffice and a plain `manuscript.md`), rebuilt by `python3 build_manuscript.py`. This outline keeps the plan and the notes behind the text.

## Working title

*Can a taxonomic key be mapped? What soil maps lack to run Soil Taxonomy across the conterminous United States*

## Message in one sentence

Current property maps are not enough to run the Soil Taxonomy key: diagnostic morphology is missing, and we show how much each missing attribute is worth. (Fixed on 2026-12-01.)

## Questions

1. How far does the key go on measured data, and what limits it? **[DONE]**
2. How far would it go with only the properties maps already have? **[DONE]**
3. How much is each group of attributes worth? **[DONE]**
4. Does predicting diagnostics and applying the rule extrapolate better than predicting the class? **[DONE: no, under all three validations; the gap narrows from random to whole-MLRA validation but not further, and never closes]**

## 1. Introduction

Full text: `sections/1_introduction.md` (draft of 2 Dec 2026). Sources and keys: `references/literature_review.md` and `references.bib`.

- Soil class maps are made directly, by learning the class from covariates; for US great groups, 60 % out-of-bag but 24-58 % on independent data [ramcharan2018; hengl2017; brungard2015].
- National property maps hold texture, chemistry, carbon and depth, not morphology [nauman2024; chaney2019; poggio2021; arrouays2014]; the "relevance challenge" [lagacherie2025].
- Computable keys exist but have been run on profiles, not tested on what maps supply [galbraith1998a; hughes2018; soilkey]; checks against expert classes cover only 36 to 309 pedons [mallah2022; sabti2026]. Closest: WRB groups from GlobalSoilMap-type properties on African profiles [lang2016]; e-SOTER [dobos2019].
- Diagnostics are mapped only locally [liess2012; ryland2020]; where direct and indirect routes were compared, the direct one was as good or better [jafari2012; saurette2022; liu2025; mirzaei2024].
- Gap: no full taxonomic key has been run at national scale on measured pedons to ask which inputs limit it, and no class-level direct-against-indirect test has used spatial validation at that scale. **[TODO: confirm in Scopus/Web of Science; see `references/to_check.md`]**
- Hypothesis for 3.5: the rule is the same everywhere; the relation between covariate and class is not, so the hybrid should extrapolate better [angelini2020].

## 2. Materials and methods

Full text: `sections/2_methods.md` (draft of 2 Dec 2026). The notes below are kept as the summary.

**2.1 Pedons.** 26,726 KSSL pedons of the CONUS with coordinates and a NASIS link. Label: classification of the sampled pedon.

**2.2 The key.** `classify_usda()` of soilKey 0.9.450 with the glossic-horizon fix of 0.9.465. First order to pass wins; "failed" and "undecided for want of data" are kept apart.

**2.3 Scenarios.** A to C: laboratory, morphology, designations. D to H: regimes from the label (oracle) or from PRISM 1991-2020. S, T, U: what SOLUS maps, with measured values (a perfect map). V to Z12: give back, one group at a time, what SOLUS lacks. Climate regimes [prism_normals] come from fixed rules, not fitted to the labels and not a soil water balance. The temperature regime uses MAST = MAAT + 1 °C. The moisture regime uses an aridity index P/PET, with PET by Thornthwaite [thornthwaite1948] (G) or Hargreaves–Samani [hargreaves1985] (H), and fixed thresholds: aridic below 0.35, ustic below 0.85, xeric with a winter-rain pattern; aquic cannot come from climate. State this as a simplification of the Newhall simulation used for national regime maps [winzeler2013]; that ours comes within 1.3 points of the label regimes (3.4) shows the simplification costs little at order level.

**2.4 Error anatomy.** Another order fired first; the true order failed; the true order stayed undecided for want of data.

**2.4b Uncertainty.** Percentile bootstrap (2,000 resamples) of whole MLRAs [davison1997; field2007], 260 clusters, same resamples for every scenario so that gains are paired. The 2,207 pedons without a recorded MLRA take that of the nearest labelled pedon (median distance 9.9 km); dropping them or using 2-degree blocks (253) leads to the same conclusions.

**2.5 Direct vs hybrid.** 12,660 pedons with recorded diagnostics and reliable coordinates, 247 MLRAs (821 at a default coordinate removed; amendment in `DESIGN.md`); climate [prism_normals], relief from GMTED2010 [danielson2011], MODIS EVI 2016-2020 [didan2021mod13a3], generalized lithology [horton2017sgmc] and NLCD 2021 land cover [usgs2024nlcd], all official layers on a 1 km grid (v3; the earlier unofficial stack is a sensitivity analysis). Random, whole-MLRA and regional validation. Design fixed before the full run. A simplified order rule, not the full key.

## 3. Results

Full text: `sections/3_results.md` (draft of 2 Dec 2026), in seven subsections: 3.1 measured data, 3.2 where the key goes wrong, 3.3 a perfect property map, 3.4 attribute groups and ablation, 3.5 regimes from climate, 3.6 robustness, 3.7 direct against hybrid. The notes below are kept as the summary; their numbering is that of the earlier outline.

### 3.1 The ceiling of the key **[DONE]**

| Scenario | Order (95 % CI) | Kappa | Suborder | Great group |
|---|---|---|---|---|
| Majority class | 27.6 (22.0-33.6) | | | |
| A: laboratory only | 35.9 (30.3-41.8) | 0.24 | 16.2 | 9.2 |
| C: + morphology and designations | 56.5 (52.7-60.5) | 0.47 | 22.9 | 15.2 |
| H: C + PRISM climate | 60.0 (56.8-63.2) | 0.52 | 35.6 | 23.5 |
| F: C + regimes from the label (oracle) | 61.3 (58.2-64.5) | 0.53 | 43.3 | 29.4 |

Intervals: MLRA bootstrap, 5.3 to 10 times wider than binomial ones. Paired differences (points):
- C minus A: +20.7 (17.7 to 24.0).
- A minus majority class: +8.3 (-2.5 to 19.0): laboratory data alone are not clearly better than the majority class.

### 3.2 A perfect property map is not enough **[DONE]**

SOLUS properties (S): 9.9 % (8.1-12.0), below the majority class (difference -17.7 points, -24.1 to -12.1). In 82 % of the pedons the true order stays undecided. Resampling to the SOLUS depths (T) gives 9.9 %.

### 3.3 What each attribute is worth **[DONE]**

| Added | Order (%) | 95 % CI | Gain (points) | 95 % CI of the gain |
|---|---|---|---|---|
| S: SOLUS properties | 9.9 | 8.1-12.0 | | |
| V: + base saturation and colour | 10.5 | 8.7-12.6 | +0.6 | 0.1 to 1.3 |
| W: + structure | 26.7 | 23.4-30.2 | +16.2 | 13.3 to 19.3 |
| X: + clay films | 43.4 | 39.7-47.0 | +16.7 | 11.7 to 22.8 |
| Y: + exchangeable Na and designations | 54.0 | 50.4-57.7 | +10.7 | 8.7 to 12.6 |
| Z: + slickensides, oxalate, pH 8.2 | 56.3 | 52.7-59.9 | +2.3 | 1.3 to 3.5 |
| Z2 to Z7: andic, consistence and others | 57.0 | 53.6-60.4 | +0.7 | 0.3 to 1.1 |
| Z8: + dry value estimated from moist | 59.4 | 56.2-62.6 | +2.4 | 1.5 to 3.3 |
| Z9 to Z12: chroma, hue, field estimates | 59.9 | 56.8-63.0 | +0.5 | 0.3 to 1.0 |

Structure, clay films and Na plus designations together (Y minus V): +43.5 points (39.1 to 48.2). The gains of structure and clay films cannot be ranked: their intervals overlap widely. Z12 and H do not differ (-0.1, -0.7 to 0.4).

Gains depend on the order in which the groups enter. In the ablation, each group was removed from the full set (Z12, 59.9 %) on its own. The loss was estimated with the paired MLRA bootstrap (B = 2000; `summaries/summary_ablation.csv`). **[DONE]**

| Removed from Z12 | Order (%) | Loss (points) | 95 % CI | Pedons that change order | Ladder gain |
|---|---|---|---|---|---|
| Base saturation and colour | 43.9 | 16.0 | 13.2 to 19.2 | 6,311 | +0.6 |
| Lab horizon designations | 47.9 | 11.9 | 9.8 to 14.2 | 7,306 | (with Na: +10.7) |
| Structure | 50.0 | 9.9 | 8.4 to 11.6 | 5,823 | +16.2 |
| Slickensides, oxalate, pH 8.2 group | 57.4 | 2.5 | 1.5 to 3.8 | 1,453 | +2.3 |
| Dry colour estimated from moist | 57.5 | 2.4 | 1.5 to 3.3 | 1,016 | +2.4 |
| Exchangeable Na and ESP | 58.8 | 1.1 | 0.1 to 2.3 | 1,012 | (with designations) |
| Clay films | 59.6 | 0.3 | 0.0 to 0.7 | 469 | +16.7 |

Removing groups one at a time changes the ranking of the ladder in two places:
- **Clay films.** They gave +16.7 points when added after structure, but cost only 0.3 points when removed from the full set. Once designations and the lab data are present, the key finds the argillic horizon without them, so clay films are mostly redundant at the order level.
- **Base saturation and colour.** They gave almost nothing on SOLUS properties alone (+0.6), because nothing yet triggered a diagnostic horizon that would need them. Removed from the full set, they are the most costly group (−16.0). They separate Alfisols from Ultisols and identify the mollic epipedon.

Structure and designations matter in both directions. The Z lab group and the estimated dry colour lose about what they gained. Without the 1,203 flagged pedons, every loss changes by less than 0.7 points.

*For section 4.* What a map must hold is base saturation, colour, structure and some record of horizons. Clay films matter little once those are present. Láng et al. guessed base saturation and structure from WRB confusions in Africa without measuring them [lang2016]; we measure both, and differ on clay films.

### 3.4 Climate nearly replaces the recorded regimes **[DONE]**

H (climate) 60.0 % against F (label) 61.3 %: -1.3 points (-2.4 to -0.6), small but not zero. H minus C: +3.5 (1.8 to 5.5). Hargreaves minus Thornthwaite (H minus G): +1.5 (0.3 to 2.7). At great group the gap to the label regimes is larger (23.5 against 29.4 %).

### 3.5 Direct vs hybrid: a negative result **[DONE, v3, all 30 folds]**

v3, official covariates, without the 821 pedons at a default coordinate (12,660 pedons, 247 MLRAs).

| Model | Whole MLRAs: order (%) | Kappa | Mean recall (%) | Log loss | Clusters: order (%) | Log loss | Random: order (%) | Log loss |
|---|---|---|---|---|---|---|---|---|
| Majority class | 30.4 | | | | | | | |
| Direct | 55.5 | 0.442 | 39.5 | 1.222 | 46.4 | 1.464 | 68.6 | 0.892 |
| Hybrid, classifier chain | 52.4 | 0.404 | 38.4 | 1.416 | 43.5 | 1.732 | 62.6 | 1.148 |
| Hybrid, independent diagnostics | 52.3 | 0.404 | 38.9 | 1.439 | 42.9 | 1.758 | 62.3 | 1.171 |
| Rule on recorded diagnostics (ceiling) | 81.8 | | | | | | | |

- Primary, chain minus direct, MLRA bootstrap: accuracy -3.10 points (95 % CI -4.99 to -1.46), log loss +0.194 (+0.140 to +0.256). Under the win rule of `DESIGN.md` the hybrid does not win; both metrics favour the direct model. The chain is more accurate in 47 of 247 MLRAs.
- Ten geographic clusters left out: accuracy -2.90 (-6.80 to +0.31), log loss +0.268 (+0.185 to +0.355); the chain is better in 5 of 10 clusters. The accuracy interval includes zero here, but log loss is clearly worse, so the hybrid does not win under the rule. Random folds (grouped by location): accuracy -5.99 (-7.45 to -4.70), log loss +0.256 (+0.211 to +0.314); the chain is better in 42 of 247 MLRAs. Extrapolation hypothesis, tested as paired differences between schemes (`06_secondary_tests.R`): from random to whole MLRAs both gaps narrow (accuracy +2.9 points, 0.9 to 4.8; log loss -0.062, -0.102 to -0.023); from whole MLRAs to regions accuracy does not change (+0.2, -2.3 to 2.8) and log loss widens (+0.074, 0.014 to 0.142). Supported for the first step only; the hybrid never wins. Kappa lower for the chain under whole MLRAs (-0.038, -0.062 to -0.018); balanced accuracy not clearly different under any spatial scheme. Both models lose 10-13 points of accuracy from random to whole-MLRA validation (direct 68.6 to 55.5, chain 62.6 to 52.4), a drop of the kind Ploton et al. (2020) report for other mapping models [ploton2020]. Mean recall is 2.1 points higher for the chain under clusters, not clearly (-1.4 to 6.7): Spodosols +29, Andisols +8, Histosols +5, against Inceptisols -18 and Alfisols -8.
- Sensitivity, v2 with the unofficial 1 km stack (same pedons and folds): direct 55.3, chain 52.4 %, difference -2.85 (-4.67 to -1.08), log loss +0.194 (+0.143 to +0.253). Changing the covariates moves no overall accuracy by more than 0.6 points and no chain-minus-direct difference by more than 0.3, and changes nothing in the conclusion; recall of rare orders moves more (Spodosols under clusters: direct 20 % in v2, 10 % in v3).
- Sensitivity, v1 with the 821 pedons (13,481 pedons, 248 MLRAs): direct 56.4, chain 53.8 %, difference -2.57 (-4.31 to -1.01), log loss +0.175 (+0.124 to +0.240). Removing the pedons changes nothing in the conclusion.
- The rule reaches 81.8 % on recorded diagnostics, so the loss comes from predicting the diagnostics from covariates.
- Diagnostic skill, whole MLRAs left out (`05_diagnostic_skill.R`, added after the results): argillic-type AUC 0.78 and Inceptisol-type 0.71 (the two most frequent), spodic 0.96, andic 0.97, mollic 0.87, low base saturation 0.90; slickensides and organic materials no Brier skill over prevalence. Worse with regions left out. The chain loses where the rule reads the weakly predicted common diagnostics.
- Scope: a simplified order rule, random forest, 1 km covariates. This is not a test of the full key.

## 4. Discussion

Full text: `sections/4_discussion.md` (draft of 2 Dec 2026): 4.1 what limits the key, 4.2 what a map would need, 4.3 direct against hybrid, 4.4 limitations, 4.5 implications. Reviewed against Results and the literature review on 2 Dec. The notes below are the earlier summary.

- The bottleneck is morphology (structure, clay films, designations), not routine chemistry.
- What maps need: morphology and diagnostics, not only properties. Section 3.5 shows that the 1 km covariates and random forest used here did not predict the diagnostics well enough for the rule to beat the direct model, so the recommendation is about what to map and observe, not a claim that this route already works.
- The scenarios are nested and use measured values: upper bounds, not map performance.
- Limits: where slickensides are not given (S and X), the key counts Vertisols as failed, not undecided, so the share lost to missing data (82 % in S) is a lower bound; 1,190 pedons (4.5 %) share two points in Columbia, Missouri, although they carry many MLRAs, so their covariates and climate are wrong (`coordinate_flags.csv`; 821 are in 3.5). Tables 1 and 2 without the 1,203 flagged pedons (`14_coordinate_sensitivity.R`, same MLRA bootstrap): order accuracy changes by at most 1.4 points (A 35.9 to 34.5), well inside every interval; S 10.2, H 59.2, Z12 59.2 %; every ladder step and contrast keeps its sign and significance (structure +16.7, films +15.2, Na and designations +10.5, H - F -1.4 [-2.4, -0.6]). Reported in the text of Sect. 3.6. In the whole-MLRA folds of 3.5, leaving the 821 out of the scoring only (they are still in the training data) gives direct 55.6, chain 52.8 and a difference of -2.74 points (-4.6 to -1.06). Section 3.5 was rerun without them (v2); v1 is reported as a sensitivity analysis; the same pedologist recorded morphology and label; old labels follow earlier editions; data are not missing at random; KSSL is not a probability sample.

## 5. Conclusions

Full text: `sections/5_conclusions.md` (draft of 2 Dec 2026). Abstract (at most 300 words) and keywords: `sections/0_abstract.md`.

## Tables

1. Key ceiling, scenarios A-H (`tables/table1_key_ceiling.csv`)
2. Attribute ladder S-Z12 (`tables/table2_attribute_ladder.csv`)
3. Confusion matrix of H, with recall and precision (`tables/table3_confusion_matrix_H.csv`)
4. Ablation from Z12 (`tables/table4_ablation.csv`)
5. Direct against hybrid, v3 (`tables/table5_direct_vs_hybrid.csv`)

No supplement and no appendix (authors' decision, 2 Dec 2026): everything the article needs is in the text, the five tables and the five figures. The literature search is in Methods 2.10. The extra result tables used to check the text are kept in `04_results/extra_tables/` and go to the code and data archive, not to the article.

## Figures

1. Map of pedons, with MLRA v5.2 boundaries **[DONE]**
2. Accuracy ladder S to Z12, with H and the majority class **[DONE]**
3. Error anatomy by order **[DONE]**
4. Recall by order in S, X, Z12 and H **[DONE]**
5. Hybrid minus direct: (a) map by MLRA, (b) intervals by validation scheme **[DONE]**
