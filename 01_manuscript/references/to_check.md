# References still to check

Updated 2026-12-02. All DOIs in `references.bib` (81 entries) resolve in Crossref and their metadata come from Crossref. All closed papers have now been read in full.

## Full-text reading of 2 Dec 2026

The seven papers flagged on 1 Dec were read on 2 Dec. Their findings are now in `literature_review.md`. Only open routes were used, with no paywall bypass.

| Key | Access | Result | Still to do |
|---|---|---|---|
| hengl2017 | Full text (PLOS) | 118 WRB classes and 67 USDA suborders. 10-fold CV weighted kappa 42 % and 57 %; purity 28 % and 48 %. The ~150,000 profiles are all training data, and the number with a class is not given | None |
| dobos2019 | Full text (journal PDF) | Maps 12 diagnostic probabilities, then applies a simplified WRB tree. Group validation is qualitative only (about 22 sites in Hungary); no accuracy reported | None |
| heung2016 | Full text (Geoderma 265:62-77; PDF saved by the author, 2 Dec) | Ten classifiers trained on points sampled from a survey map, 20 covariates, 100 m, validated on 262 legacy pits. Great groups at the exact cell: 58 % at best (RF, bagged CART); orders 70 %. With one cell of tolerance: 72 % and 80 % (kNN and SVM with oversampling). Equal-class sampling cut agreement by 11 points on average. The thesis numbers match the published version at the exact cell | None |
| jafari2012 | Full text (Wiley, UF access, 2 Dec) | Direct beat indirect: bulk purity 0.66 against 0.59 (table 4), a significant difference (table 6). LOOCV, 126 profiles in a stratified random sample, 7 great groups | None |
| lang2016 | Full text (PDF saved by the author, 2 Dec) | 2136 African profiles of 11 RSGs (WISE 3.1 + WRB working group). 974 training and 122 complete validation profiles; nine properties at six depths (54 variables). Euclidean distance to normalised centroids 47 % (60 % mean per group) against RF 68 % (79 %). AWC, plant-exploitable depth and depth to bedrock left out. The authors name base saturation, structure and clay-illuviation data as the missing information | None |
| mirzaei2024 | Full text (PDF saved by the author, 2 Dec) | 200 random topsoil samples (0-30 cm), about 2000 ha, random 70/30 split (60 test samples), RF on 56 covariates. Direct kappa 0.68 (accuracy 79 %), SMOTE-balanced 0.89 (91 %), indirect 0.38 (68 %) | The paper does not say whether SMOTE was applied before or after the split; the review says so |
| saurette2022 | Full text (PDF saved by the author, 2 Dec) | 1622 profiles (1525 at 30-60 cm), random 70/30 split, RF. Direct accuracy 36 % and 36 %, kappa 0.25 and 0.27; indirect 34 % and 28 %, kappa 0.22 and 0.19 (5-15 and 30-60 cm). Distance-weighted accuracy favours indirect, 83 % and 80 % against 82 % and 78 % | None |

lang2016, mirzaei2024 and saurette2022 blocked the automated browser on 2 Dec (ScienceDirect HTTP 403, Cloudflare check), and the blocks were not bypassed. The author downloaded the PDFs by hand, saved them in this folder, and they were read in full the same day.

## Citation details (done 2 Dec 2026)

| Key | Result |
|---|---|
| arrouays2014 | Advances in Agronomy volume 125, pages 93-134, confirmed by HAL (hal-02639320); full chapter title added |
| usdanrcs2022mlra | Title confirmed; Agriculture Handbook 296, 2022 revision (May 2022), 660 pages, DOI 10.22004/ag.econ.334673 (AgEcon Search) |
| kssl_database | Frozen GeoPackage `ncss_labdata.gpkg` dated 13 January 2023 |
| nasis_morph | Snapshot of 14 September 2021 |
| prism_normals | **Corrected:** the files are the 4 km (2.5 arc-minute) normals, not 800 m. Version M4, created 29 November 2022, accessed 1 December 2026 (from the file metadata) |

## Methods references (added 2 Dec 2026)

- Cluster bootstrap: davison1997 and field2007, cited in 2.4b of the outline.
- Climate regimes: thornthwaite1948 and hargreaves1985 for PET. The outline (2.3) now states that the rules are a simplification of the Newhall simulation and compares them with winzeler2013.

## Resolved on 2 Dec 2026 (formerly "Still open")

Nothing is open. Each item, with what settled it:

- **Literature search in the article.** The search strings, counts and screening criteria of `search_log_scopus_wos.md` are in Methods 2.10, cited from the Introduction (the article has no supplement).
- **Structure and clay films mapped from covariates (Discussion 4.2).** Targeted search on 2 Dec 2026 in OpenAlex titles and abstracts (Scopus was not reachable that day) and DataCite; queries and counts are in Methods 2.10. Structure *has* been mapped: CSIRO surface-structure classes by random forest over northern Australian catchments (thomas2018structure, DataCite DOI 10.25919/5b8f303d644b9; also FGARA 2013, doi:10.4225/08/530429de72590, and 2024 catchment products) and field-scale indicator kriging of ranked structure (kerry2007). No map of clay films was found. Borderline and not cited: maps of aggregate stability or slaking (e.g. Jones et al. 2021, SOIL 7:33-46) and of compaction behaviour (Richer-de-Forges et al. 2024). The Discussion sentence was rewritten accordingly; the old claim ("no study maps structure") was wrong.
- **KSSL default coordinate (Discussion 4.4).** 38.967 N, 92.345 W geocodes (OpenStreetMap Nominatim) to 601 Business Loop 70 W, Columbia, MO, the building of the NRCS Missouri State Office (Suite 250; FSA and Rural Development share the building). The NCSS-SCD Data Content Standard (Dec 2025) says only that some older records carry county or PLSS-section centroids; the coordinate is not documented there, in the ncss-tech GitHub issues (only lab-data-delivery#17 mentions FIPS centroids) or in the literature. The Discussion now states this, with "probably" for the stand-in interpretation (an inference).
- **SOLUS property list.** Exactly 20 properties in the paper (Crossref abstract) and the data release (Ag Data Commons 10.15482/USDA.ADC/25033856): the 13 used in S plus five sand fractions, depth to bedrock and depth to restriction. Depths 0, 5, 15, 30, 60, 100 and 150 cm at 100 m. Text fixed: "about twenty" became 20 (Introduction, Discussion); Methods now lists the seven omitted properties. **Correction:** scenario T used an extra interval from 150 to 200 cm, and S and T hold values below 150 cm, the deepest SOLUS depth; the Methods and Limitations now say so (no rerun: it only gives S and T more than SOLUS, and T minus S was -0.03 points).
- **Two preprints** (Linnenbrink, Nowosad and Meyer, arXiv 2605.13689; Brenning and Suesse, arXiv 2603.29981): still without journal reference or published DOI in the arXiv API on 2 Dec 2026. Decision: not cited; the published references on spatial validation cover the point.
- **Data statement.** Closed: official covariate layers in test B (v3) and PRISM terms of use recorded in the README and the bib.
