# 2 Materials and methods

Citations are keys of `../references/references.bib`.

The study has two parts (Fig. 1). In the first, the key was run on measured pedon data under scenarios that withhold groups of attributes or give them back (Sects. 2.1 to 2.7). In the second, maps of the order predicted directly were compared with maps made by predicting diagnostics and keying them (Sect. 2.8).

## 2.1 Pedons and reference classes

We used the National Cooperative Soil Survey (NCSS) soil characterization database (KSSL) in its GeoPackage release of 13 January 2023 [kssl_database], linked by pedon identifier to a snapshot of the National Soil Information System (NASIS) morphology of 14 September 2021 [nasis_morph]. Both were frozen copies, because the online versions change. We kept every pedon in the conterminous United States that had coordinates, a link to a NASIS pedon and a recorded soil order: 26,726 pedons (Fig. 2).

The reference class of each pedon is the classification of the sampled pedon recorded in the KSSL (order, suborder and great group), with its date. These classes were assigned by soil scientists over several decades and under several editions of Soil Taxonomy; they are the expert judgement against which the key is scored, not a truth independent of it. We return to their age, and to how far two experts agree, in Sect. 2.7.

## 2.2 The key

The pedons were classified with the function `classify_usda()` of the R package soilKey [soilkey], which implements the Keys to Soil Taxonomy, 13th edition [soilsurveystaff2022keys; soiltaxonomy], down to the great group. We used a fixed copy of version 0.9.450 with one correction from version 0.9.465 to the glossic horizon test, which acts only at the great group and below. The package copy is archived with the code.

The key is a first-match procedure: the orders are tested in the order of the Keys, and the first one whose criteria pass is assigned. For every order tested, soilKey records whether its criteria passed, failed, or could not be decided because an attribute the criteria read was missing. We kept "failed" and "undecided" apart, because they have different remedies: a failed test points to the data or to the key, an undecided one to a missing attribute. The package mostly returns "undecided" when data are missing, but not always: the Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, so a pedon without these records fails the test instead (Sects. 3.3 and 4.4).

## 2.3 Information scenarios

Each pedon was keyed under a series of scenarios that differ only in which attributes the key may read (Fig. 1a; Table 1 and Table 2 list them in full).

*What the key can do on measured data.*
- Scenario A gives the key the KSSL laboratory data only.
- B adds the NASIS morphology as read by the soilKey loader: Munsell colours, structure, clay films, slickensides and the other horizon descriptions. Consistence and effervescence are not read by the loader, and were added only later in the ladder (Z5, Z6).
- C adds what the key infers from horizon designations, for example an illuvial horizon from a Bt.
- D, E and F add the soil temperature regime, the moisture regime, or both, as read from the recorded classification. They take the regime from the answer and are therefore optimistic.
- G and H instead derive both regimes from climate (Sect. 2.4).
- H is our best attainable scenario: the laboratory data and the NASIS data that the loader reads, and regimes from climate only. Like B to G, it keys each pedon as the soilKey loader builds it from the KSSL and NASIS tables. Where a criterion cannot be decided from the attributes, soilKey also lets a diagnostic feature recorded by the describer in NASIS (for example slickensides or an argillic horizon) pass it; it never turns a failed criterion into a passed one.

*What a selection of mapped properties allows.* Scenario S gives the key only properties of the kind that the national SOLUS maps provide [nauman2024]: clay, silt, sand, organic carbon, pH in water, cation exchange capacity at pH 7, effective cation exchange capacity, calcium carbonate, gypsum, electrical conductivity, sodium adsorption ratio, bulk density and coarse fragments. These are 13 of the 20 SOLUS properties; the other seven are the five sand fractions, depth to bedrock and depth to a restriction. S also has the climate regimes of H. The values are the pedon's own measurements in its observed horizons, including those below 150 cm, not map predictions. S therefore asks whether these attributes, known without prediction error, let the key decide. It is not a test of the SOLUS product, whose values are predictions at fixed depths, with their own error and support. Where a pedon lacked a measurement, S lacked it too; Sect. 3.3 reports what the undecided pedons lacked besides these properties. T replaces the horizons by depth-weighted means over the intervals between the SOLUS depths (0, 5, 15, 30, 60, 100 and 150 cm) and from 150 to 200 cm, and U adds the laboratory horizon designations to S.

Three variants bring S closer to what the product holds:
- S150 cuts every horizon at 150 cm, the deepest SOLUS depth;
- S150c also gives the designations of root-limiting contacts (R and Cr layers) where they were observed, from which the key reads a lithic or paralithic contact; they stand for the depths to bedrock and to a restriction that SOLUS maps;
- T150p gives the values at the seven SOLUS depths, each to the layer around it (0–2.5, 2.5–10, 10–22.5, 22.5–45, 45–80, 80–125 and 125–150 cm).

The key reads total sand only, not its fractions, so the five sand fractions would add nothing.

*The ladder.* From S, scenarios V to Z12 give back, one group at a time, what the key reads and SOLUS does not map:
- V: base saturation (NH4OAc) and moist and dry Munsell colour.
- W: structure.
- X: clay films.
- Y: exchangeable sodium and the horizon designations.
- Z: slickensides, the coefficient of linear extensibility, oxalate-extractable Al, Fe and Si, and the bases, cation exchange capacity and acidity at pH 8.2.
- Z2 to Z7: further laboratory and NASIS attributes.
- Z8 to Z12: estimates that a mapping programme could supply cheaply:
  - dry Munsell value and chroma estimated from the moist ones where the dry colour was not recorded;
  - the dry hue taken as the moist one;
  - the NASIS field texture class and field clay estimate where laboratory particle size was missing.

The estimation rules are fixed and are given with Table 2. Z12 contains every attribute that the key reads and that the KSSL or NASIS records, plus these estimates.

Z12 and H differ in more than one way. Z12 builds each pedon from the harmonised horizon table of the panel, giving or withholding each attribute explicitly, while H keys the pedon as the soilKey loader builds it. Z12 also reads consistence, effervescence and the estimates of Z8 to Z12, and it does not read the NASIS diagnostic features. Z12 minus H is therefore a comparison of two configurations. To isolate the diagnostic features, two paired runs switch only their lookup, with the same attributes, pedons and climate: H without it (H_nodiag) and Z12 with it (Z12_diag).

## 2.4 Soil climate regimes from climate

Scenarios G and H, and every scenario from S onward, take the soil temperature and moisture regimes from the PRISM 1991–2020 monthly normals at 4 km [prism_normals], with fixed rules that were not fitted to the recorded regimes.

*Temperature regime.*
- The mean annual soil temperature is the mean annual air temperature plus 1 °C.
- The summer soil temperature is damped from the air temperature, using 0.6 times the annual amplitude.
- The cryic regime is assigned where the mean summer soil temperature is below 15 °C.

*Moisture regime.* It comes from the aridity index P/PET, with potential evapotranspiration from Thornthwaite [thornthwaite1948] (scenario G) or Hargreaves–Samani [hargreaves1985] (H and later). The rules are applied in this order:
- aridic below 0.35;
- xeric where winter precipitation is at least three times summer precipitation and the index is below 1.2;
- ustic below 0.85;
- perudic where precipitation exceeds PET in every month;
- udic otherwise.

The aquic regime cannot be derived from climate and was left blank.

This is a simplification of the soil water balance simulated by the Newhall model, which has been used for national regime maps [winzeler2013; wang2015]. We judge its cost by comparing H with F, which uses the recorded regimes (Sect. 3.5).

## 2.5 Why a pedon is misclassified

For every pedon keyed to the wrong order, we traced the first-match path and assigned it to one of three categories. They record where the path of the key left the recorded order, not whether the record, the data or the key was wrong:
- **another order fired first**: a preceding order passed, so the key never reached the recorded one;
- **the recorded order failed**: its criteria were tested and rejected;
- **the recorded order was undecided**: its criteria could not be decided for want of data, and the key moved on.

For undecided orders we counted the attributes whose absence blocked the decision.

A key that met an undecided order could also stop there instead of moving on. We therefore counted, from the same traces, the pedons whose assigned order was reached with no earlier order left undecided (conclusive decisions), and the accuracy among them. Under a relaxed rule, undecided Gelisols and Oxisols, which hold 3 and no reference pedons, do not stop the key.

## 2.6 Ablation

The ladder adds groups in one order, so the gain of a group depends on what came before it. To measure each group without that dependence, we removed it from Z12 on its own and keyed all pedons again. The seven groups were:
- NH4OAc base saturation and Munsell colour, with their estimates;
- structure;
- clay films;
- exchangeable sodium and the exchangeable sodium percentage;
- the laboratory horizon designations;
- the attributes added in Z (slickensides, COLE, oxalate extracts, pH 8.2 chemistry);
- the dry colour estimated from the moist one.

Two pairs of groups whose roles overlap were also removed together and one at a time, as 2 × 2 factorials on Z12: the designations with the clay films, and the Munsell colour with the NH4OAc base saturation.

A pedon whose input a removal did not change keeps its Z12 result. On 60 pedons we checked that this gives the same result as a full run. The loss of a group is the accuracy of Z12 minus that of Z12 without the group, computed on the same bootstrap resamples (Sect. 2.7).

## 2.7 Accuracy and uncertainty

We report:
- at order level: overall accuracy, Cohen's kappa and balanced accuracy (the mean of the per-order recalls);
- below it: suborder and great-group accuracy, over all pedons with a recorded class at that level; a pedon the key did not place at that level counts as wrong. Recorded classes were not translated between editions of the Keys, and a pedon entered the panel if it had a recorded order;
- recall by order.

The no-information rate is the share of the most frequent order (Mollisols, 27.6 %).

The pedons are clustered in space, so binomial intervals are too narrow. Confidence intervals come from a percentile bootstrap that resamples whole major land resource areas (MLRAs) [usdanrcs2022mlra] with replacement [davison1997; field2007]: 2,000 resamples, 260 clusters. Every scenario uses the same resamples, so differences between scenarios are paired. The 2,207 pedons with no recorded MLRA take that of the nearest pedon with one (median distance 9.9 km).

Differences are computed from unrounded accuracies, so they can differ by 0.1 point from the difference of the rounded values.

We checked the conclusions in four ways:
- **Spatial clusters:** dropping the 2,207 pedons without a recorded MLRA, and using 2° grid blocks (253 clusters) instead of MLRAs.
- **Coordinates:** dropping 1,203 pedons whose coordinates cannot be right. Of these, 1,190 share two points 15 m apart in Columbia, Missouri, although they carry many different MLRAs, and 13 fall in Canada or offshore.
- **Agreement between experts:** the KSSL also holds the classification of a pedon as correlated and the classification by the Soil Survey Laboratory, for 15,181 and 8,341 pedons of the panel. For these pedons we measured how often each agrees with the classification as sampled at order level, and scored the key of scenario H against each, with the same MLRA bootstrap. For the pedons recorded as Mollisols that H keyed as Alfisols, we checked whether NASIS records a mollic epipedon.
- **Age of the reference class:** scoring again on the pedons classified since 1990, 1999 and 2014, when the Andisol order, the second edition of Soil Taxonomy and the 12th edition of the Keys appeared. The key itself was not rerun.

## 2.8 Direct against hybrid prediction

The key cannot be mapped unless its inputs are, so we asked whether predicting the diagnostics and then applying a rule gives better order maps than predicting the order directly (Fig. 1b). We expected the hybrid route to extrapolate better, because the rule holds everywhere while the relation between covariates and class does not [angelini2020]. The design, including the primary metric and the rule for a win, was written down before the full run (`03_code/B_direct_vs_hybrid/DESIGN.md`).

*Data.* We used the pedons with at least one NASIS diagnostic feature, a recorded MLRA, climate covariates and reliable coordinates: 12,660 pedons in 247 MLRAs. Gelisols were excluded (2 pedons). From the NASIS diagnostic features, seven binary diagnostics were derived:
- organic soil materials at least 40 cm thick;
- a spodic horizon;
- andic soil properties;
- slickensides;
- an argillic, kandic or natric horizon;
- a mollic epipedon;
- any other diagnostic horizon or epipedon of the Inceptisol kind.

A diagnostic is coded 1 where the describer recorded it in NASIS and 0 otherwise. NASIS records the diagnostic features that are present, not those that are absent, so a 0 means that the feature was not recorded in a pedon with at least one recorded feature; this is why the panel is limited to such pedons. Organic soil materials count as present where the recorded sapric, hemic and fibric layers add up to at least 40 cm.

For the 6,777 pedons with an argillic-type horizon, an eighth target, low base saturation, was taken from the key run in scenario H: 1 where H keyed the pedon as an Ultisol, whose test reads base saturation by sum of cations below 35 % at the depth the Keys state, and 0 where H keyed it as an Alfisol or Mollisol. In the other 1,027 the key had stopped at another order and had not decided this test. They were left out of the training of this target, and count as 0 when the rule is applied to the recorded diagnostics. The target is thus an indicator derived from the key, and a 0 can also follow from how H treated undecided tests of earlier orders. Counting the 1,027 as 1 instead changes the order of 456 pedons under the rule and lowers its agreement with the recorded orders from 81.8 to 80.5 %; the models are unaffected, because these pedons were not used to train this target.

*Covariates.* All on a 1 km grid (EPSG:5070):
- **Climate:** the PRISM monthly normals of mean temperature and precipitation, January and July minimum and maximum temperature, and the aridity index [prism_normals].
- **Relief from GMTED2010 elevation** [danielson2011]: elevation, slope, terrain ruggedness, topographic position at 5 and 21 cells, and the local relief (standard deviation in 11 cells).
- **Vegetation:** the mean MODIS MOD13A3 enhanced vegetation index of 2016–2020 [didan2021mod13a3].
- **Geology:** the generalized lithology of the USGS State Geologic Map Compilation, 33 classes [horton2017sgmc].
- **Land cover:** Annual NLCD 2021, as the majority class in each cell [usgs2024nlcd].

SOLUS, SSURGO and STATSGO layers were not used, because they were fitted to, or drawn with, these pedons.

*Models.* All models are probability random forests [breiman2001], fitted with ranger [wright2017ranger] (150 trees, minimum node size 5).
- **Direct:** predicts the order from the covariates.
- **Hybrid (classifier chain)** [read2011]: predicts the seven diagnostics in sequence, each from the covariates and the diagnostics before it, then low base saturation. It draws 25 joint realisations per pedon and keys each one with a fixed first-match rule:
  1. organic → Histosols;
  2. spodic → Spodosols;
  3. andic → Andisols;
  4. slickensides → Vertisols;
  5. an aridic climate regime with an argillic-type or Inceptisol-type horizon and no mollic epipedon → Aridisols;
  6. argillic-type with low base saturation → Ultisols;
  7. mollic → Mollisols;
  8. argillic-type → Alfisols;
  9. Inceptisol-type → Inceptisols;
  10. otherwise Entisols.

  The order probabilities are the shares of the draws, smoothed with one draw distributed as the training class frequencies.
- **Hybrid (independent):** the same, with each diagnostic predicted independently.

Applied to the recorded diagnostics, the rule reproduces 81.8 % of the recorded orders. This is an empirical reference for this rule with these targets, not a ceiling of the hybrid route: another rule, or other targets, could do better.

*Validation.* Ten folds under each of three schemes:
- **random:** pedons at the same location kept together;
- **whole MLRAs:** each fold leaves out whole MLRAs;
- **ten regions** from k-means clustering of the coordinates, left out.

The primary comparison is the chain hybrid minus the direct model under whole-MLRA validation, in accuracy and in log loss (probabilities floored at 0.001). It has 95 % intervals from a bootstrap of whole MLRAs (2,000 resamples), or of the ten regions for the regional scheme.

The hybrid was to be declared better only if one interval excluded zero in its favour and the other metric was not significantly worse.

The design also fixed secondary outcomes: the regional scheme, kappa and balanced accuracy, and the hypothesis that the hybrid-minus-direct difference improves from random to whole-MLRA to regional validation. For kappa and balanced accuracy the intervals use the same units, with 1,000 resamples. Every pedon is predicted once under each scheme, so the extrapolation hypothesis was tested as the difference between two schemes of the paired hybrid-minus-direct difference, with a bootstrap of whole MLRAs (2,000 resamples; `06_secondary_tests.R`). With only ten regions, the percentile intervals of the regional scheme are less reliable than those over 247 MLRAs.

Before the full run, one smoke-test fold had been inspected, and the number of trees and draws was reduced for computing time.

*Checks of the design made after the results.* Two parts of the design were tested after the results were known:
- **Exact probabilities.** The 25 draws add simulation noise to the class probabilities of the hybrid, and with it to the log loss. We refitted the same models on the same folds, with the same settings and seeds, and replaced the draws by the exact sum over all 256 joint states of the eight targets, each weighted by its probability under the chain or under independence. The smoothing toward the training class frequencies was kept at the weight of one draw in 26 (`07_exact_chain.R`).
- **Current MLRA polygons.** The KSSL records MLRAs of earlier editions, and 46 of the 247 codes in the panel are not symbols of version 5.2. We overlaid the pedons on the version 5.2 polygons [usdanrcs2022mlra] and repeated the whole-MLRA test, with the exact probabilities, using folds and bootstrap units made from the polygons (`08_mlra_overlay.R`, `09_mlra52_test.R`).

*Skill of the predicted diagnostics (added after the results).* To see where the hybrid route loses, we scored the binary forests of the independent hybrid on the held-out pedons of every fold. For each diagnostic we computed the area under the ROC curve (AUC), with a 95 % interval from the same cluster bootstrap (1,000 resamples), and the Brier skill score against the training prevalence. The forests were refitted with the same rows, covariates, settings and seed as in the hybrid. This analysis was not part of the design fixed before the run (`05_diagnostic_skill.R`).

*Amendments.* Neither amendment changed the models, settings, seeds, metrics or win rule; both changed only the data, and both are reported in `DESIGN.md`. They were not blind: v2 was made after the whole-MLRA result of v1 was known, and v3 after the results of v2. We therefore report all three runs.
1. **Pedons removed (v2).** We removed 821 pedons at the shared Columbia coordinate, because their covariates belonged to Columbia and not to their sites. The folds kept their v1 assignment.
2. **Official covariates (v3).** The covariates of an earlier run came from an unofficial 1 km stack; they were replaced by the official layers listed above. The pedons and folds of v2 were kept, so that v3 and v2 are paired. The official layers leave 210 more pedons with complete covariates; these were not added. v3 is the primary analysis, and v1 and v2 are sensitivity analyses.

## 2.9 Software and reproducibility

The analyses ran in R with the following packages:
- soilKey 0.9.450 (fixed copy with the glossic correction released in 0.9.465) [soilkey];
- data.table, terra and sf;
- ranger [wright2017ranger];
- ggplot2 for the figures.

The pedons were keyed in nine chunks of about 3,000 pedons. Before the glossic correction and before scenarios Z2 to Z12 were added, the panel was rebuilt and scenarios A to H and S to Z were keyed again with version 0.9.450. The order assigned to each pedon was the same in A and in S to Z, and differed for one pedon in B to H. The glossic correction later changed great groups but no order (Sect. 3.6). Scripts, the package copy, the derived tables and the per-pedon results are archived in Zenodo, with the two source databases in a companion record (Code and data availability). MLRA boundaries in the figures are those of version 5.2 [usdanrcs2022mlra]. The KSSL records MLRAs of earlier editions, which the bootstrap uses as recorded.

## 2.10 Literature search

To check the gap stated in the Introduction, we searched Scopus and the Web of Science Core Collection on 2 December 2026, in titles, abstracts and keywords, with no limit on date or document type. Four queries combined terms for classification systems and keys with terms for digital soil mapping, diagnostic horizons, direct and indirect prediction of classes, and automated classification of profiles. They returned 44, 12, 54 and 34 records in Scopus; the two run in the Web of Science returned 27 and 22, all also in Scopus. A fifth search, for maps of structure or clay films, was run in OpenAlex on the same day because Scopus was then unavailable to us (80 records). The queries are archived with the code (`03_code/literature_search.md`).

We screened every record by title, and by abstract where the title could be relevant, for four kinds of study: a taxonomic key run on data, diagnostic horizons mapped from covariates, classes derived from mapped properties, and a comparison of direct and indirect prediction of classes. The relevant studies are those cited in the Introduction. None ran a full taxonomic key on measured pedons at national scale, measured what missing morphology costs a key, or compared direct and indirect prediction of classes under spatial validation at national scale.
