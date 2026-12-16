# Attributes needed to classify soils with Soil Taxonomy from soil property maps in the conterminous United States

Code, derived data, results, figures and manuscript source of an article prepared for the *Soil Science Society of America Journal*.

| | |
|---|---|
| Code and results archive | Zenodo, version 1.8: [10.5281/zenodo.25297861](https://doi.org/10.5281/zenodo.25297861) (published 16 December 2026). Earlier versions: 1.7, [10.5281/zenodo.25297275](https://doi.org/10.5281/zenodo.25297275); 1.6, [10.5281/zenodo.24801150](https://doi.org/10.5281/zenodo.24801150); 1.5, [10.5281/zenodo.24800491](https://doi.org/10.5281/zenodo.24800491); 1.4, [10.5281/zenodo.24797277](https://doi.org/10.5281/zenodo.24797277); 1.3, [10.5281/zenodo.24795417](https://doi.org/10.5281/zenodo.24795417); 1.2, [10.5281/zenodo.24793218](https://doi.org/10.5281/zenodo.24793218); 1.1, [10.5281/zenodo.24792084](https://doi.org/10.5281/zenodo.24792084); 1.0, before the review corrections, [10.5281/zenodo.24771768](https://doi.org/10.5281/zenodo.24771768) |
| Source databases (KSSL 2023, NASIS 2021) | Zenodo, version 1.1: [10.5281/zenodo.25298152](https://doi.org/10.5281/zenodo.25298152) (published 16 December 2026; version 1.0, 3 December 2026: [10.5281/zenodo.24771355](https://doi.org/10.5281/zenodo.24771355)) |
| Classification software | [soilKey](https://github.com/HugoMachadoRodrigues/soilKey) 0.9.450, with the glossic fix of 0.9.465 (`03_code/package/`) |
| Licences | code MIT ([LICENSE](LICENSE)); data, results, tables and figures CC BY 4.0 ([LICENSE-data.md](LICENSE-data.md)) |

---

## The question

Soil class maps are usually made by training a learner to predict recorded classes from environmental covariates; the taxonomic key plays no part. National soil products now map soil *properties* instead, on regular grids at fixed depths. If a key could run on such maps, classes would follow from the properties and could be derived again whenever the Keys change.

We asked four questions on 26,726 pedons of the USDA-NRCS soil characterization database (KSSL), linked to their NASIS field descriptions and keyed with soilKey:

1. How far does the Keys to Soil Taxonomy go on measured data, and what limits it?
2. How far does it go with only a selection of the properties that a national map (SOLUS) holds, measured in the pedon?
3. How much is each missing group of attributes worth?
4. Does predicting the diagnostics from covariates and applying a rule give better order maps than predicting the order directly, in regions left out of training?

## Main results

- **On measured data the key is limited by missing attributes.** With all laboratory and NASIS data and soil climate regimes from PRISM (scenario H), the key placed **60.0 %** of pedons in their recorded order (95 % interval 56.8 to 63.2, bootstrap of whole MLRAs) and 23.7 % of those with a recorded great group in it. An undecided recorded order, for want of data, was the most frequent category of disagreement (47.9 %).
- **Thirteen SOLUS-type properties do not let the key decide.** Given only those properties, as each pedon's own measurements, the key placed **9.9 %** of pedons in their recorded order, below the 27.6 % of the majority class: in 82 % of pedons the recorded order could not be decided, and 99.6 % of those lacked an attribute that SOLUS does not map at all.
- **What the key reads first is what maps lack.** Removing one group at a time from the full set cost 15.5 points for Munsell colour (16.0 with NH4OAc base saturation, which alone cost 1.2), 11.9 for horizon designations and 9.9 for structure. Clay films cost 0.3 once the designations were present, 16.5 without them; removing both cost 28.4, since the key reads the argillic horizon from either.
- **Some of the accuracy rests on the describer's interpretations.** Switching off the lookup of the NASIS diagnostic features lowered scenario H by 3.7 points (to 56.3 %) and removed all its Andisols. Holding the SOLUS-type properties to 150 cm, with contacts or at the SOLUS point depths changed scenario S by at most 0.03 points.
- **The reference itself varies.** Where the KSSL holds a second expert classification (as correlated, or by the laboratory), it agreed with the classification as sampled on 86 to 87 % of orders; where the two differed, the key gave the later expert's order more than twice as often as the reference, so the agreement of the key depends on which recorded classification is taken as the reference. Of the 681 recorded Mollisols with a mollic epipedon that the key placed in the Alfisols, the Mollisol test was undecided in 421 (385 for want of base saturation alone) and failed in 260.
- **Predicting the diagnostics did not beat predicting the order.** With whole MLRAs left out, the hybrid placed 52.4 % of pedons against 55.5 % for a random forest that predicted the order directly (−3.1 points, −5.0 to −1.5), the analysis fixed before the run. With exact probabilities instead of 25 simulated draws the accuracy gap shrank to −1.5 points (−3.3 to +0.2), and log loss still favoured the direct model.

## Figures

All twelve figures share one visual system, set in [`03_code/fig_theme.R`](03_code/fig_theme.R): Helvetica Neue with all text in black (8.5 pt base at print size), one outcome palette for what the key did with the recorded order (keyed to it, another order passed first, failed, undecided), a blue ramp for accuracy and recall, a soil-brown ramp for counts and regimes, and a rust-to-blue diverging scale for hybrid minus direct; the palettes were checked for color-vision deficiency. Figure 1 is a diagram written as SVG by [`03_code/fig1_study_design.py`](03_code/fig1_study_design.py). Every figure is saved as an SVG master in [`01_manuscript/figures/`](01_manuscript/figures) and rendered from it to PDF and 600 dpi PNG with rsvg-convert, so the three files match.

### Figure 1. Design of the study

![Design of the study](01_manuscript/figures/study_design.png)

(a) Each pedon is keyed under scenarios that differ only in what the key may read, and the trace of the key tells what became of the recorded order. (b) The order is predicted directly, or eight diagnostics are predicted and keyed, and both are scored on held-out pedons.

### Figure 2. The pedons

![The pedons](01_manuscript/figures/pedon_map.png)

Pedons per 60 km hexagon (log scale) in (a) the analysis of the key and (b) the direct-vs-hybrid test, with MLRA boundaries (version 5.2).

### Figure 3. The attribute ladder

![The attribute ladder](01_manuscript/figures/attribute_ladder.png)

From the SOLUS-type properties (S, 9.9 %) to everything the key reads (Z12, 59.9 %): the paired gain of each group of attributes, with 95 % intervals from a bootstrap of whole MLRAs, against the majority class and the agreement of two soil scientists.

### Figure 4. What the key does with each recorded order

![What the key does with each recorded order](01_manuscript/figures/key_outcomes.png)

For the pedons of each recorded order: correct (with the 95 % interval of the recall), another order passed first, the recorded order failed its criteria, or it could not be decided for want of data.

### Figure 5. Order assigned against order recorded

![Order assigned against order recorded](01_manuscript/figures/confusion_H.png)

Confusion matrix of scenario H, with the recall and the precision of each order.

### Figure 6. What the undecided pedons lack

![What the undecided pedons lack](01_manuscript/figures/missing_attributes.png)

The attributes most often missing where the recorded order could not be decided, in scenarios S and H, by whether SOLUS maps them.

### Figure 7. Recall of each order along the ladder

![Recall of each order along the ladder](01_manuscript/figures/recall_ladder.png)

Each order appears only when the attributes its test reads are given back.

### Figure 8. What each group is worth when removed

![What each group is worth when removed](01_manuscript/figures/ablation.png)

(a) Loss of accuracy when each group is removed from Z12, against its gain on the ladder. (b) Change in the recall of each order.

### Figure 9. Soil climate regimes from PRISM

![Soil climate regimes from PRISM](01_manuscript/figures/regimes.png)

Moisture and temperature regimes from the PRISM rules against the recorded regimes.

### Figure 10. Agreement between experts

![Agreement between experts](01_manuscript/figures/expert_agreement.png)

(a) Two soil scientists agree on 86 to 87 % of orders; the key agrees with either of them on 64 to 67 %. (b) Where the two disagree, the key mostly gives the order of the second, usually later, classification.

### Figure 11. Hybrid against direct prediction

![Hybrid against direct prediction](01_manuscript/figures/direct_vs_hybrid.png)

(a) Accuracy of the classifier-chain hybrid minus the direct random forest in each MLRA left out whole. (b) Overall differences with 95 % intervals under every validation, with planned (25 draws) and exact probabilities.

### Figure 12. Where the hybrid route loses

![Where the hybrid route loses](01_manuscript/figures/diagnostic_skill.png)

(a) Skill (AUC) of each predicted diagnostic under the three validations. (b) Recall of each order, hybrid minus direct.

## Tables

**The key on measured data** (Table 1 of the article; 26,726 pedons, of which 26,581 have a recorded suborder and 26,570 a recorded great group; 95 % intervals from the MLRA bootstrap)

| Scenario | Attributes the key may read | Order (%) | κ | Suborder (%) | Great group (%) |
|---|---|---:|---:|---:|---:|
| A | laboratory data only | 35.9 (30.3–41.8) | 0.240 | 16.3 | 9.3 |
| B | + NASIS morphology | 56.8 (53.0–60.6) | 0.476 | 23.0 | 15.2 |
| C | + inference from designations | 56.5 (52.7–60.5) | 0.472 | 23.0 | 15.2 |
| F | C + recorded regimes (oracle) | 61.3 (58.2–64.5) | 0.534 | 43.6 | 29.6 |
| G | C + PRISM regimes (Thornthwaite) | 58.5 (55.1–62.0) | 0.498 | 34.6 | 22.9 |
| **H** | **C + PRISM regimes (Hargreaves)** | **60.0 (56.8–63.2)** | **0.520** | **35.8** | **23.7** |
| S | 13 SOLUS-type properties + PRISM regimes | 9.9 (8.1–12.0) | 0.002 | – | – |
| Z12 | everything the key reads, plus estimates | 59.9 (56.8–63.0) | 0.518 | – | – |

**What each group is worth when removed from Z12** (figure 8; loss in percentage points, paired 95 % interval)

| Group removed | Order without it (%) | Loss |
|---|---:|---:|
| NH4OAc base saturation and Munsell colour | 43.9 | 16.0 (13.2–19.2) |
| laboratory horizon designations | 47.9 | 11.9 (9.8–14.2) |
| structure (type, grade, size) | 50.0 | 9.9 (8.4–11.6) |
| slickensides, COLE, oxalate extracts, pH 8.2 chemistry | 57.4 | 2.5 (1.5–3.8) |
| dry colour estimated from moist | 57.5 | 2.4 (1.5–3.3) |
| exchangeable Na and ESP | 58.8 | 1.1 (0.1–2.3) |
| clay films | 59.6 | 0.3 (0.02–0.65) |
| *Munsell colour alone* | 44.4 | 15.5 (12.6–18.7) |
| *NH4OAc base saturation alone* | 58.7 | 1.2 (0.7–1.7) |
| *designations and clay films together* | 31.5 | 28.4 (22.7–34.7) |

Rows in italics are the factorial runs added after the pre-submission review (section 3.4 of the article, `04_results/A_key_ceiling/summaries/review_runs_contrasts.csv`).

**Direct against hybrid prediction** (table 3; 12,660 pedons in 247 MLRAs; hybrid minus direct, paired)

| Validation | Direct (%) | Hybrid, chain (%) | Accuracy difference | Log-loss difference |
|---|---:|---:|---:|---:|
| random folds | 68.6 | 62.6 | −5.99 (−7.45 to −4.70) | +0.256 (0.211 to 0.314) |
| whole MLRAs (primary) | 55.5 | 52.4 | −3.10 (−4.99 to −1.46) | +0.194 (0.140 to 0.256) |
| ten regions | 46.4 | 43.5 | −2.90 (−6.80 to +0.31) | +0.268 (0.185 to 0.355) |
| whole MLRAs, exact probabilities | 55.5 | 54.0 | −1.46 (−3.29 to +0.15) | +0.081 (0.034 to 0.139) |
| ten regions, exact | 46.4 | 44.6 | −1.87 (−5.43 to +0.78) | +0.138 (0.073 to 0.205) |
| random folds, exact | 68.6 | 64.4 | −4.19 (−5.62 to −2.91) | +0.166 (0.125 to 0.222) |
| version 5.2 MLRA polygons, exact | 56.9 | 54.8 | −2.05 (−4.32 to −0.15) | +0.098 (0.059 to 0.147) |

All tables of the article are in [`01_manuscript/tables/`](01_manuscript/tables) as CSV.

## The manuscript

| Section | Source |
|---|---|
| Title, abstract and short summary | [`0_abstract.md`](01_manuscript/sections/0_abstract.md) |
| 1 Introduction | [`1_introduction.md`](01_manuscript/sections/1_introduction.md) |
| 2 Materials and methods | [`2_methods.md`](01_manuscript/sections/2_methods.md) |
| 3 Results | [`3_results.md`](01_manuscript/sections/3_results.md) |
| 4 Discussion | [`4_discussion.md`](01_manuscript/sections/4_discussion.md) |
| 5 Conclusions | [`5_conclusions.md`](01_manuscript/sections/5_conclusions.md) |

`01_manuscript/build_manuscript.py` assembles the sections, tables and figures into `manuscript.md` and the anonymous Word and PDF files for double-anonymous review, with a separate title page (12 pt Times New Roman, 1.15 line spacing with 6 pt between paragraphs, justified, continuous line numbers, US Letter; about 56 pages with tables and figures). The 29 equations of the methods, the tables and the figures are all in the body, with no supplementary material; citations are keys of [`references.bib`](01_manuscript/references/references.bib), and of [`data_records.json`](01_manuscript/references/data_records.json) for the two Zenodo records.

## Repository layout

| Folder | Contents |
|---|---|
| [`01_manuscript/`](01_manuscript) | sections, tables, figures, references and the build script |
| [`02_data/`](02_data) | data sources and dictionary ([README](02_data/README.md)); derived flat tables of the pedons, climate regimes and test points |
| [`03_code/A_key_ceiling/`](03_code/A_key_ceiling) | keying the pedons under every scenario, error anatomy, MLRA bootstrap, ablation, figures 2 to 10 |
| [`03_code/B_direct_vs_hybrid/`](03_code/B_direct_vs_hybrid) | the direct-vs-hybrid test, its [design, fixed before the full run](03_code/B_direct_vs_hybrid/DESIGN.md), figures 11 and 12 |
| [`03_code/`](03_code) | `fig_theme.R` (shared look of the figures) and `fig1_study_design.py` (figure 1) |
| [`03_code/package/`](03_code/package) | the exact soilKey source used, and the glossic patch |
| [`04_results/`](04_results) | per-pedon results of every scenario, summaries, key traces and fold predictions |
| [`05_zenodo/`](05_zenodo) | metadata, licences and scripts of the two Zenodo records |

Not in git because of their size, and archived on Zenodo instead: the source databases, the PRISM normals, the 1 km covariate stack and the pedon panels as soilKey objects (rebuilt by `03_code/A_key_ceiling/01_build_panel.R`).

## Reproducing

1. Get the source databases from the Zenodo record [10.5281/zenodo.25298152](https://doi.org/10.5281/zenodo.25298152), unpack them into `02_data/raw/` and check them against `SHA256_uncompressed.txt`.
2. Unpack the package copy: `cd 03_code/package && tar -xzf soilKey-0.9.450-glossic.tar.gz`.
3. Follow [`03_code/README.md`](03_code/README.md): each script states its inputs, outputs and the folder to run it from. The R version and packages are in [`environment.txt`](environment.txt).

Keying all scenarios takes hours per scenario; every per-pedon result is stored in `04_results/`, so the tables and figures can be rebuilt from them in minutes.

## Data sources

- **KSSL**: NCSS soil characterization database, GeoPackage release of 13 January 2023 (USDA-NRCS, public domain).
- **NASIS**: pedon morphology snapshot of 14 September 2021, the *Companion Pedon (Morphological) Data* of the NCSS Lab Data Mart (USDA-NRCS, public domain).
- **PRISM** 1991–2020 monthly normals at 4 km: PRISM Group, Oregon State University, <https://prism.oregonstate.edu>, accessed 1 December 2026.
- **Covariates** of the hybrid test: GMTED2010 (USGS), MODIS MOD13A3 EVI (NASA LP DAAC), USGS State Geologic Map Compilation, Annual NLCD 2021 (MRLC/USGS).
- **MLRA** boundaries version 5.2 (USDA-NRCS, Agriculture Handbook 296, 2022).

## Citation

Please cite the article once published, and the Zenodo archive ([CITATION.cff](CITATION.cff)).
