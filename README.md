# Can a taxonomic key be mapped?

**What soil maps lack to run Soil Taxonomy across the conterminous United States**

Code, derived data, results, figures and manuscript source of an article in preparation for *SOIL* (Copernicus).

| | |
|---|---|
| Code and results archive | Zenodo, version 1.4: [10.5281/zenodo.24797277](https://doi.org/10.5281/zenodo.24797277) (published 3 December 2026). Earlier versions: 1.3, [10.5281/zenodo.24795417](https://doi.org/10.5281/zenodo.24795417); 1.2, [10.5281/zenodo.24793218](https://doi.org/10.5281/zenodo.24793218); 1.1, [10.5281/zenodo.24792084](https://doi.org/10.5281/zenodo.24792084); 1.0, before the review corrections, [10.5281/zenodo.24771768](https://doi.org/10.5281/zenodo.24771768) |
| Source databases (KSSL 2023, NASIS 2021) | Zenodo, [10.5281/zenodo.24771355](https://doi.org/10.5281/zenodo.24771355) (published 3 December 2026) |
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
- **Part of the disagreement lies in the labels.** Where the KSSL holds a second expert classification (as correlated, or by the laboratory), it agreed with the classification as sampled on 86 to 87 % of orders; where the two differed, the key gave the later expert's order more than twice as often as the reference.
- **Predicting the diagnostics did not beat predicting the order.** With whole MLRAs left out, the hybrid placed 52.4 % of pedons against 55.5 % for a random forest that predicted the order directly (−3.1 points, −5.0 to −1.5), the analysis fixed before the run. With exact probabilities instead of 25 simulated draws the accuracy gap shrank to −1.5 points (−3.3 to +0.2), and log loss still favoured the direct model.

## Figures

### Figure 1. Design of the study

![The two parts of the study, from the data to the outcome](01_manuscript/figures/fig1_study_design.png)

(a) Each pedon is keyed under scenarios that differ only in what the key may read, and the trace of the key tells what became of the recorded order. (b) The order is predicted directly, or eight diagnostics are predicted and keyed, and both are scored on held-out pedons.

### Figure 2. The pedons

![Pedons per 60 km hexagon in the analysis of the key and in the direct-vs-hybrid test](01_manuscript/figures/fig2_pedon_map.png)

Pedons per 60 km hexagon (log scale) in (a) the analysis of the key and (b) the direct-vs-hybrid test, with MLRA boundaries (version 5.2).

### Figure 3. The attribute ladder

![Order accuracy as attribute groups are given back one at a time](01_manuscript/figures/fig3_attribute_ladder.png)

From the SOLUS-type properties (S, 9.9 %) to everything the key reads (Z12, 59.9 %): the paired gain of each group of attributes, with 95 % intervals from a bootstrap of whole MLRAs, against the majority class and the agreement of two soil scientists.

### Figure 4. What the key does with each recorded order

![Outcome of the key by recorded order in four scenarios](01_manuscript/figures/fig4_key_outcomes.png)

For the pedons of each recorded order: correct (with the 95 % interval of the recall), another order passed first, the recorded order failed its criteria, or it could not be decided for want of data.

### Figure 5. Agreement between experts

![Agreement between two expert classifications and between the key and each](01_manuscript/figures/fig5_expert_agreement.png)

(a) Two soil scientists agree on 86 to 87 % of orders; the key agrees with either of them on 64 to 67 %. (b) Where the two disagree, the key mostly gives the order of the second, usually later, classification.

### Figure 6. Hybrid against direct prediction

![Hybrid minus direct accuracy by MLRA and overall](01_manuscript/figures/fig6_direct_vs_hybrid.png)

(a) Accuracy of the classifier-chain hybrid minus the direct random forest in each MLRA left out whole. (b) Overall differences with 95 % intervals under every validation, with planned (25 draws) and exact probabilities.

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

**What each group is worth when removed from Z12** (Table 4; loss in percentage points, paired 95 % interval)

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

Rows in italics are the factorial runs added after the pre-submission review (Sect. 3.4 of the article, `04_results/A_key_ceiling/summaries/review_runs_contrasts.csv`).

**Direct against hybrid prediction** (Table 5; 12,660 pedons in 247 MLRAs; hybrid minus direct, paired)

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

`01_manuscript/build_manuscript.py` assembles the sections, tables and figures into `manuscript.md` and the Copernicus Word file; citations are keys of [`references.bib`](01_manuscript/references/references.bib), and of [`data_records.json`](01_manuscript/references/data_records.json) for the two Zenodo records.

## Repository layout

| Folder | Contents |
|---|---|
| [`01_manuscript/`](01_manuscript) | sections, tables, figures, references and the build script |
| [`02_data/`](02_data) | data sources and dictionary ([README](02_data/README.md)); derived flat tables of the pedons, climate regimes and test points |
| [`03_code/A_key_ceiling/`](03_code/A_key_ceiling) | keying the pedons under every scenario, error anatomy, MLRA bootstrap, ablation, figures 1 to 4 |
| [`03_code/B_direct_vs_hybrid/`](03_code/B_direct_vs_hybrid) | the direct-vs-hybrid test, its [design, fixed before the full run](03_code/B_direct_vs_hybrid/DESIGN.md), figure 5 |
| [`03_code/package/`](03_code/package) | the exact soilKey source used, and the glossic patch |
| [`04_results/`](04_results) | per-pedon results of every scenario, summaries, key traces and fold predictions |
| [`05_zenodo/`](05_zenodo) | metadata, licences and scripts of the two Zenodo records |

Not in git because of their size, and archived on Zenodo instead: the source databases, the PRISM normals, the 1 km covariate stack and the pedon panels as soilKey objects (rebuilt by `03_code/A_key_ceiling/01_build_panel.R`).

## Reproducing

1. Get the source databases from the Zenodo record [10.5281/zenodo.24771355](https://doi.org/10.5281/zenodo.24771355), unpack them into `02_data/raw/` and check them against `SHA256_uncompressed.txt`.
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
