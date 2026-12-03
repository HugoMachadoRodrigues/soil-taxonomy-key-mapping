---
title: "Can a taxonomic key be mapped? What soil maps lack to run Soil Taxonomy across the conterminous United States"
author: "Hugo Rodrigues"
abstract: |
  Soil class maps are usually made by learning classes from covariates. They are not derived by a taxonomic key, because national maps hold soil properties and keys also read morphology. We asked how far the Keys to Soil Taxonomy go on measured data, and how far they would go with only what a national property map holds. We keyed 26,726 pedons of the US soil characterization database with the R package soilKey, under nested scenarios of the attributes the key may read. Intervals come from a bootstrap of whole major land resource areas (MLRAs). With the laboratory data, the NASIS field descriptions as soilKey reads them and soil climate regimes from PRISM, the key placed 60.0 % of pedons in their recorded order (95 % interval 56.8 to 63.2) and 23.7 % of those with a recorded great group in it. Where the test of an order could not be decided for want of data, the key moved on to the next order; had it stopped there, it would have decided only 7.1 % of pedons. In the trace of the key, an undecided recorded order was the most frequent kind of disagreement. Two expert classifications of the same pedon agreed on the order in only 86 to 87 % of cases, and where they differed the key more often matched the later one. With only 13 properties of the kind the SOLUS maps provide, taken as each pedon's own measurements, accuracy fell to 9.9 %. This is below the 27.6 % of the majority class: the key could not decide the recorded order in 82 % of pedons, and nearly all of these lacked attributes that SOLUS does not map. Giving back the missing groups one at a time raised accuracy by 50 points. Removing them one at a time from the full set showed what costs most: Munsell colour, 15.5 points (16.0 with NH4OAc base saturation, which alone cost 1.2); horizon designations, 11.9; and structure, 9.9. Clay films cost 0.3 points once designations were present, and 16.5 without them. We also predicted the diagnostic features from 1 km covariates and applied an order rule. In ten folds of whole MLRAs this hybrid placed 52.4 % of pedons, against 55.5 % for a random forest that predicted the order directly (difference −3.1 points, −5.0 to −1.5); with exact instead of simulated probabilities the difference was −1.5 points (−3.3 to 0.2). The hybrid recalled more Andisols and had a similar balanced accuracy, but its log loss was worse under every validation, and it did not win under the rule fixed before the run. Property maps lack what a key reads first: morphology, the horizon sequence and base saturation.
lang: en-GB
---
# 1 Introduction

Soil classes summarise how a soil formed and how it behaves, and soil surveys and land evaluation are organised around them. In Soil Taxonomy a class is not chosen freely. It follows from a key: a fixed sequence of tests on diagnostic horizons, properties and soil climate regimes, applied in order until one passes [@soilsurveystaff2022keys]. The key is explicit enough to be run by a computer, and its result can be traced to the attributes that decided it.

Digital maps of soil classes are nevertheless made in a different way. A learner is trained to predict the recorded class of sampled profiles from environmental covariates, and the key plays no part. For great groups across the conterminous United States, random forest and gradient boosting reached 60 % out-of-bag accuracy, but 24 to 58 % on independent validation sets [@ramcharan2018]. Global maps of USDA suborders and WRB groups are made the same way [@hengl2017]. Regional studies have compared learners and sampling designs [@brungard2015; @heung2016] and other routes from data to classes [@kempen2009; @odgers2014; @chaney2016]. Maps of this kind reproduce the classes in the training data. They cannot say which attribute of a soil makes it belong to its class, and they do not follow changes in the Keys unless the training labels are redone.

Over the same years, soil mapping moved from classes to properties. Following the GlobalSoilMap specification [@arrouays2014; @chen2022], national and global products now hold texture, chemistry, organic carbon and depth on regular grids at fixed depths:
- in the United States, SOLUS maps 20 properties at 100 m [@nauman2024];
- POLARIS derives properties from soil series maps [@chaney2019];
- SoilGrids 2.0 maps them worldwide [@poggio2021].

If a key could run on such maps, classes would follow from the properties, consistently across a country, and could be derived again when the Keys change. But a key reads more than the properties these products hold: colour, structure, clay films, horizon designations and soil climate regimes. Lagacherie calls the gap between what is mapped and what users need the "relevance challenge" [@lagacherie2025]. How large that gap is for a taxonomic key has not been measured.

Computable keys have existed for decades:
- Soil Taxonomy was coded as an expert system for four orders [@galbraith1998a; @galbraith1998b];
- automated identification has been compared across national systems [@albrecht2006];
- algorithms have named soils in a proposed universal taxonomy and compared USDA and Australian classes [@hughes2017; @hughes2018; @hughes2018b];
- software provides the profile tools and the class hierarchy [@beaudette2013; @soiltaxonomy].

Checks against expert classes, however, have been small or have reported accuracy only:
- an expert-weighted approximation of the Keys placed 64 % of 36 NCSS pedons in their order [@mallah2022];
- a rule set for Aridisols and Entisols reached 94 % on 309 Iraqi pedons [@sabti2026];
- the documentation of soilKey, the package used here, reports accuracy at each level of Soil Taxonomy on 2,638 KSSL pedons with NASIS morphology, for an earlier version developed on 865 of them [@soilkey].

None of these says which attributes limit the key, why each pedon fails, or whether the key could run on mapped inputs.

The closest work to ours assigned African profiles to WRB reference soil groups from GlobalSoilMap properties alone, by nearest centroid or random forest rather than by a key, and traced its main confusions to missing base saturation, structure and clay-illuviation data [@lang2016]. The e-SOTER method mapped WRB diagnostics in Central Europe and combined them with a simplified tree, without reporting the accuracy of the groups [@dobos2019]. A structured search of Scopus and the Web of Science (Sect. 2.10) found no study that ran a full taxonomic key on measured pedons at national scale to ask which inputs limit it.

A second route to class maps would keep the key and map its inputs: predict the diagnostic horizons and properties from covariates, then apply the rules. Diagnostic horizons have been mapped in a few areas [@liess2012; @zhi2018; @piccini2019; @ryland2020]. Where this indirect route has been compared with direct prediction of the class, the direct route was as accurate or more:
- for great groups on 126 Iranian profiles [@jafari2012];
- for texture classes in Canada, China and Iran [@saurette2022; @liu2025; @mirzaei2024].

These comparisons were local, and those whose validation we could check used random or leave-one-out splits. Yet the main argument for the indirect route concerns extrapolation. A rule does not depend on where a soil lies, while the relation between covariates and class does, so a rule fed by predicted diagnostics might transfer better to areas without training data. Pedologically grounded models have transferred between continents in this spirit [@angelini2020]. Against this, a key applies many thresholds in sequence, and thresholds amplify the errors of predicted inputs [@angelini2023]. Which effect wins can only be seen under validation that leaves out whole regions, because random cross-validation overstates accuracy when data are clustered [@ploton2020; @roberts2017; @meyer2021].

We used 26,726 pedons of the US soil characterization database, linked to their field descriptions, and the R package soilKey [@soilkey], which runs the Keys to Soil Taxonomy and records why each order passed, failed or could not be decided. We keyed every pedon under nested scenarios of what the key may read, from laboratory data alone to all recorded attributes, and from the properties SOLUS maps to everything the key reads. We asked four questions:
1. How far does the key go on measured data, and what limits it?
2. How far does it go with only a selection of the properties that a national map holds, as measured in the pedon?
3. How much is each missing group of attributes worth?
4. Does predicting the diagnostics from covariates and applying a rule give better order maps than predicting the order directly, in particular in regions left out of training?

The first three questions are answered on each pedon's own measurements. They show what the key does when these attributes are known without map error, not how accurate a map would be. The fourth was tested under random, whole-MLRA and regional cross-validation, with a design fixed before the full run and two reported amendments.

# 2 Materials and methods

The study has two parts (Fig. 1). In the first, the key was run on measured pedon data under scenarios that withhold groups of attributes or give them back (Sects. 2.1 to 2.7). In the second, maps of the order predicted directly were compared with maps made by predicting diagnostics and keying them (Sect. 2.8).


![**Figure 1.** Design of the study. (a) The key on measured data: each of the 26,726 KSSL pedons is keyed with soilKey under scenarios that differ only in which attributes the key may read (Sect. 2.3; Tables 1 and 2). The order, suborder and great group the key assigns are compared with those recorded by the soil scientist, and the trace of the key, which records for each order tested whether its criteria passed, failed or could not be decided, gives the outcome for the recorded order used in Fig. 4. The trace drawn is an example: the Andisol test is undecided, the key goes on, and the first order to pass (Mollisols) is assigned; Gelisols and Oxisols, tested between the orders drawn, are left out. Sect. 3.2 also reports the stricter rule that stops at the first undecided test. (b) Direct against hybrid prediction (Sect. 2.8): random forests predict from the covariates either the order or eight diagnostics, the diagnostics are keyed with a ten-step first-match rule, and both routes are scored on held-out pedons.](figures/fig1_study_design.png)

## 2.1 Pedons and reference classes

We used the National Cooperative Soil Survey (NCSS) soil characterization database (KSSL) in its GeoPackage release of 13 January 2023 [@kssl_database], linked by pedon identifier to a snapshot of the National Soil Information System (NASIS) morphology of 14 September 2021 [@nasis_morph]. Both were frozen copies, because the online versions change. We kept every pedon in the conterminous United States that had coordinates, a link to a NASIS pedon and a recorded soil order: 26,726 pedons (Fig. 2).

The reference class of each pedon is the classification of the sampled pedon recorded in the KSSL (order, suborder and great group), with its date. These classes were assigned by soil scientists over several decades and under several editions of Soil Taxonomy; they are the expert judgement against which the key is scored, not a truth independent of it. We return to their age, and to how far two experts agree, in Sect. 2.7.


![**Figure 2.** Pedons per 60 km hexagon (log scale) in (a) the analysis of the key and (b) the direct-vs-hybrid test. Not drawn: 1,190 pedons of (a) that share two points in Columbia, Missouri, with many recorded MLRAs (821 of them were removed from the test in (b), Sect. 2.8), and 13 pedons of (a) placed in Canada or offshore. Thin grey lines: MLRA boundaries, version 5.2 [@usdanrcs2022mlra]; dark lines: states (R package `maps`).](figures/fig2_pedon_map.png)

## 2.2 The key

The pedons were classified with the function `classify_usda()` of the R package soilKey [@soilkey], which implements the Keys to Soil Taxonomy, 13th edition [@soilsurveystaff2022keys; @soiltaxonomy], down to the great group. We used a fixed copy of version 0.9.450 with one correction from version 0.9.465 to the glossic horizon test, which acts only at the great group and below. The package copy is archived with the code.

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

*What a selection of mapped properties allows.* Scenario S gives the key only properties of the kind that the national SOLUS maps provide [@nauman2024]: clay, silt, sand, organic carbon, pH in water, cation exchange capacity at pH 7, effective cation exchange capacity, calcium carbonate, gypsum, electrical conductivity, sodium adsorption ratio, bulk density and coarse fragments. These are 13 of the 20 SOLUS properties; the other seven are the five sand fractions, depth to bedrock and depth to a restriction. S also has the climate regimes of H. The values are the pedon's own measurements in its observed horizons, including those below 150 cm, not map predictions. S therefore asks whether these attributes, known without prediction error, let the key decide. It is not a test of the SOLUS product, whose values are predictions at fixed depths, with their own error and support. Where a pedon lacked a measurement, S lacked it too; Sect. 3.3 reports what the undecided pedons lacked besides these properties. T replaces the horizons by depth-weighted means over the intervals between the SOLUS depths (0, 5, 15, 30, 60, 100 and 150 cm) and from 150 to 200 cm, and U adds the laboratory horizon designations to S.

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


Table: **Table 1.** The key on measured data: scenarios A to H, 26,726 KSSL pedons. Order, suborder and great group: share of pedons (%) keyed to their recorded class. Balanced accuracy: mean of the per-order recalls (%). κ: Cohen's kappa at order level. Below each value, in brackets: 95 % percentile intervals from a bootstrap of whole MLRAs (2,000 resamples of 260 MLRAs). D to F read the regimes from the recorded classification and are optimistic (oracle). The majority class (Mollisols) is 27.6 % (22.0 to 33.6). Paired differences between scenarios are given in Sects. 3.1 and 3.5.

| Scenario | Attributes the key may read | Order (%) | Balanced accuracy (%) | κ | Suborder (%) | Great group (%) |
|-----------|-----------------------------|----------:|----------:|------------:|-----------:|------------:|
| A | KSSL laboratory data | 35.9 [30.3, 41.8] | 26.4 | 0.240 [0.189, 0.293] | 16.3 [12.0, 20.9] | 9.3 [6.4, 12.2] |
| B | A + NASIS morphology | 56.8 [53.0, 60.6] | 45.5 | 0.476 [0.435, 0.513] | 23.0 [18.1, 28.0] | 15.2 [11.0, 19.6] |
| C | B + diagnostic horizons inferred from designations | 56.5 [52.7, 60.5] | 45.3 | 0.472 [0.430, 0.509] | 23.0 [18.1, 27.9] | 15.2 [11.1, 19.5] |
| D | C + recorded temperature regime (oracle) | 56.8 [53.0, 60.7] | 45.8 | 0.475 [0.434, 0.512] | 24.5 [19.8, 29.3] | 16.3 [12.2, 20.6] |
| E | C + recorded moisture regime (oracle) | 61.0 [57.9, 64.3] | 51.8 | 0.531 [0.497, 0.564] | 41.9 [37.2, 47.0] | 28.3 [24.5, 32.8] |
| F | C + both recorded regimes (oracle) | 61.3 [58.2, 64.5] | 52.3 | 0.534 [0.501, 0.566] | 43.6 [39.2, 48.6] | 29.6 [25.9, 34.0] |
| G | C + both regimes from PRISM (Thornthwaite) | 58.5 [55.1, 62.0] | 48.4 | 0.498 [0.461, 0.532] | 34.6 [28.9, 41.1] | 22.9 [18.2, 28.4] |
| H | C + both regimes from PRISM (Hargreaves) | 60.0 [56.8, 63.2] | 51.6 | 0.520 [0.484, 0.552] | 35.8 [30.4, 41.8] | 23.7 [19.1, 28.8] |

Table: **Table 2.** The attribute ladder: order accuracy as the groups of attributes that SOLUS does not map are given back one at a time (26,726 pedons). S reads the properties SOLUS maps, as measured in each pedon, and the PRISM regimes of H; every later scenario adds to the one before. Gain: paired difference from the previous scenario in percentage points, computed from unrounded accuracies, so it can differ by 0.1 from the difference of the rounded ones. All values are measured or recorded in the pedon, so the accuracies show what the key does with these attributes known without map error, not map accuracy. Z7 uses base saturation by sum of cations only where the NH4OAc value is missing and the sum gives 50 % or more. The estimates of Z8 to Z12 apply only where the attribute is not recorded: dry Munsell value, moist value + 2 below a moist value of 4 and + 1 from 4 up; dry chroma, the moist chroma (1 where it is 0); dry hue, the moist hue; the NASIS field texture class where clay and sand are not measured; the NASIS field clay estimate where laboratory clay is missing. Balanced accuracy, κ and intervals as in Table 1.

| Scenario | Attributes added | Order (%) | Gain (points) | Balanced accuracy (%) | κ |
|---------|-----------------------------------------|-----------:|-----------:|----------:|------------:|
| S | SOLUS properties + climate | 9.9 [8.1, 12.0] | – | 13.7 | 0.002 [−0.005, 0.012] |
| V | S + base saturation + colour | 10.5 [8.7, 12.6] | 0.6 [0.1, 1.3] | 14.2 | 0.010 [0.001, 0.021] |
| W | V + structure (consistence empty) | 26.7 [23.4, 30.2] | 16.2 [13.3, 19.3] | 20.7 | 0.151 [0.127, 0.176] |
| X | W + clay films | 43.4 [39.7, 47.0] | 16.7 [11.7, 22.8] | 28.0 | 0.322 [0.284, 0.356] |
| Y | X + exchangeable sodium + horizon designations | 54.0 [50.4, 57.7] | 10.7 [8.7, 12.6] | 39.2 | 0.445 [0.407, 0.479] |
| Z | Y + slickensides, COLE, oxalate Al, Fe and Si, bases, CEC and acidity at pH 8.2 | 56.3 [52.7, 59.9] | 2.3 [1.3, 3.5] | 45.5 | 0.476 [0.437, 0.512] |
| Z2 | Z + phosphate retention + volcanic glass | 56.5 [53.0, 60.0] | 0.2 [0.0, 0.5] | 47.4 | 0.479 [0.441, 0.514] |
| Z3 | Z2 + pH in NaF + field-moist bulk density | 56.6 [53.1, 60.0] | 0.1 [0.0, 0.2] | 47.9 | 0.481 [0.443, 0.515] |
| Z4 | Z3 + 0.02–2 mm fraction | 56.6 [53.2, 60.0] | 0.0 [0.0, 0.1] | 48.2 | 0.481 [0.443, 0.515] |
| Z5 | Z4 + NASIS rupture resistance | 56.7 [53.3, 60.1] | 0.1 [0.1, 0.2] | 48.2 | 0.482 [0.444, 0.516] |
| Z6 | Z5 + NASIS effervescence + KSSL estimated organic carbon | 56.8 [53.3, 60.2] | 0.0 [0.0, 0.1] | 48.3 | 0.483 [0.445, 0.517] |
| Z7 | Z6 + base saturation by sum of cations as a lower bound | 57.0 [53.6, 60.4] | 0.2 [0.1, 0.4] | 48.3 | 0.485 [0.447, 0.519] |
| Z8 | Z7 + dry value estimated from moist | 59.4 [56.2, 62.6] | 2.4 [1.5, 3.3] | 49.6 | 0.512 [0.477, 0.544] |
| Z9 | Z8 + dry chroma estimated from moist | 59.4 [56.2, 62.6] | 0.0 [0.0, 0.0] | 49.6 | 0.512 [0.477, 0.544] |
| Z10 | Z9 + dry hue taken as moist | 59.4 [56.2, 62.6] | 0.0 [0.0, 0.0] | 49.6 | 0.512 [0.477, 0.544] |
| Z11 | Z10 + NASIS field texture class | 59.8 [56.7, 63.0] | 0.4 [0.2, 0.8] | 50.1 | 0.517 [0.482, 0.549] |
| Z12 | Z11 + NASIS field clay estimate | 59.9 [56.8, 63.0] | 0.1 [0.0, 0.2] | 50.1 | 0.518 [0.483, 0.549] |

## 2.4 Soil climate regimes from climate

Scenarios G and H, and every scenario from S onward, take the soil temperature and moisture regimes from the PRISM 1991–2020 monthly normals at 4 km [@prism_normals], with fixed rules that were not fitted to the recorded regimes.

*Temperature regime.*
- The mean annual soil temperature is the mean annual air temperature plus 1 °C.
- The summer soil temperature is damped from the air temperature, using 0.6 times the annual amplitude.
- The cryic regime is assigned where the mean summer soil temperature is below 15 °C.

*Moisture regime.* It comes from the aridity index P/PET, with potential evapotranspiration from Thornthwaite [@thornthwaite1948] (scenario G) or Hargreaves–Samani [@hargreaves1985] (H and later). The rules are applied in this order:
- aridic below 0.35;
- xeric where winter precipitation is at least three times summer precipitation and the index is below 1.2;
- ustic below 0.85;
- perudic where precipitation exceeds PET in every month;
- udic otherwise.

The aquic regime cannot be derived from climate and was left blank.

This is a simplification of the soil water balance simulated by the Newhall model, which has been used for national regime maps [@winzeler2013; @wang2015]. We judge its cost by comparing H with F, which uses the recorded regimes (Sect. 3.5).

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

The pedons are clustered in space, so binomial intervals are too narrow. Confidence intervals come from a percentile bootstrap that resamples whole major land resource areas (MLRAs) [@usdanrcs2022mlra] with replacement [@davison1997; @field2007]: 2,000 resamples, 260 clusters. Every scenario uses the same resamples, so differences between scenarios are paired. The 2,207 pedons with no recorded MLRA take that of the nearest pedon with one (median distance 9.9 km).

Differences are computed from unrounded accuracies, so they can differ by 0.1 point from the difference of the rounded values.

We checked the conclusions in four ways:
- **Spatial clusters:** dropping the 2,207 pedons without a recorded MLRA, and using 2° grid blocks (253 clusters) instead of MLRAs.
- **Coordinates:** dropping 1,203 pedons whose coordinates cannot be right. Of these, 1,190 share two points 15 m apart in Columbia, Missouri, although they carry many different MLRAs, and 13 fall in Canada or offshore.
- **Agreement between experts:** the KSSL also holds the classification of a pedon as correlated and the classification by the Soil Survey Laboratory, for 15,181 and 8,341 pedons of the panel. For these pedons we measured how often each agrees with the classification as sampled at order level, and scored the key of scenario H against each, with the same MLRA bootstrap. For the pedons recorded as Mollisols that H keyed as Alfisols, we checked whether NASIS records a mollic epipedon.
- **Age of the reference class:** scoring again on the pedons classified since 1990, 1999 and 2014, when the Andisol order, the second edition of Soil Taxonomy and the 12th edition of the Keys appeared. The key itself was not rerun.

## 2.8 Direct against hybrid prediction

The key cannot be mapped unless its inputs are, so we asked whether predicting the diagnostics and then applying a rule gives better order maps than predicting the order directly (Fig. 1b). We expected the hybrid route to extrapolate better, because the rule holds everywhere while the relation between covariates and class does not [@angelini2020]. The design, including the primary metric and the rule for a win, was written down before the full run (`03_code/B_direct_vs_hybrid/DESIGN.md`).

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
- **Climate:** the PRISM monthly normals of mean temperature and precipitation, January and July minimum and maximum temperature, and the aridity index [@prism_normals].
- **Relief from GMTED2010 elevation** [@danielson2011]: elevation, slope, terrain ruggedness, topographic position at 5 and 21 cells, and the local relief (standard deviation in 11 cells).
- **Vegetation:** the mean MODIS MOD13A3 enhanced vegetation index of 2016–2020 [@didan2021mod13a3].
- **Geology:** the generalized lithology of the USGS State Geologic Map Compilation, 33 classes [@horton2017sgmc].
- **Land cover:** Annual NLCD 2021, as the majority class in each cell [@usgs2024nlcd].

SOLUS, SSURGO and STATSGO layers were not used, because they were fitted to, or drawn with, these pedons.

*Models.* All models are probability random forests [@breiman2001], fitted with ranger [@wright2017ranger] (150 trees, minimum node size 5).
- **Direct:** predicts the order from the covariates.
- **Hybrid (classifier chain)** [@read2011]: predicts the seven diagnostics in sequence, each from the covariates and the diagnostics before it, then low base saturation. It draws 25 joint realisations per pedon and keys each one with a fixed first-match rule:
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
- **Current MLRA polygons.** The KSSL records MLRAs of earlier editions, and 46 of the 247 codes in the panel are not symbols of version 5.2. We overlaid the pedons on the version 5.2 polygons [@usdanrcs2022mlra] and repeated the whole-MLRA test, with the exact probabilities, using folds and bootstrap units made from the polygons (`08_mlra_overlay.R`, `09_mlra52_test.R`).

*Skill of the predicted diagnostics (added after the results).* To see where the hybrid route loses, we scored the binary forests of the independent hybrid on the held-out pedons of every fold. For each diagnostic we computed the area under the ROC curve (AUC), with a 95 % interval from the same cluster bootstrap (1,000 resamples), and the Brier skill score against the training prevalence. The forests were refitted with the same rows, covariates, settings and seed as in the hybrid. This analysis was not part of the design fixed before the run (`05_diagnostic_skill.R`).

*Amendments.* Neither amendment changed the models, settings, seeds, metrics or win rule; both changed only the data, and both are reported in `DESIGN.md`. They were not blind: v2 was made after the whole-MLRA result of v1 was known, and v3 after the results of v2. We therefore report all three runs.
1. **Pedons removed (v2).** We removed 821 pedons at the shared Columbia coordinate, because their covariates belonged to Columbia and not to their sites. The folds kept their v1 assignment.
2. **Official covariates (v3).** The covariates of an earlier run came from an unofficial 1 km stack; they were replaced by the official layers listed above. The pedons and folds of v2 were kept, so that v3 and v2 are paired. The official layers leave 210 more pedons with complete covariates; these were not added. v3 is the primary analysis, and v1 and v2 are sensitivity analyses.

## 2.9 Software and reproducibility

The analyses ran in R with the following packages:
- soilKey 0.9.450 (fixed copy with the glossic correction released in 0.9.465) [@soilkey];
- data.table, terra and sf;
- ranger [@wright2017ranger];
- ggplot2 for the figures.

The pedons were keyed in nine chunks of about 3,000 pedons. Before the glossic correction and before scenarios Z2 to Z12 were added, the panel was rebuilt and scenarios A to H and S to Z were keyed again with version 0.9.450. The order assigned to each pedon was the same in A and in S to Z, and differed for one pedon in B to H. The glossic correction later changed great groups but no order (Sect. 3.6). Scripts, the package copy, the derived tables and the per-pedon results are archived in Zenodo, with the two source databases in a companion record (Code and data availability). MLRA boundaries in the figures are those of version 5.2 [@usdanrcs2022mlra]. The KSSL records MLRAs of earlier editions, which the bootstrap uses as recorded.

## 2.10 Literature search

To check the gap stated in the Introduction, we searched Scopus and the Web of Science Core Collection on 2 December 2026, in titles, abstracts and keywords, with no limit on date or document type. Four queries combined terms for classification systems and keys with terms for digital soil mapping, diagnostic horizons, direct and indirect prediction of classes, and automated classification of profiles. They returned 44, 12, 54 and 34 records in Scopus; the two run in the Web of Science returned 27 and 22, all also in Scopus. A fifth search, for maps of structure or clay films, was run in OpenAlex on the same day because Scopus was then unavailable to us (80 records). The queries are archived with the code (`03_code/literature_search.md`).

We screened every record by title, and by abstract where the title could be relevant, for four kinds of study: a taxonomic key run on data, diagnostic horizons mapped from covariates, classes derived from mapped properties, and a comparison of direct and indirect prediction of classes. The relevant studies are those cited in the Introduction. None ran a full taxonomic key on measured pedons at national scale, measured what missing morphology costs a key, or compared direct and indirect prediction of classes under spatial validation at national scale.

# 3 Results

Accuracies are in per cent and differences in percentage points. Intervals are 95 % percentile intervals. In Sects. 3.1 to 3.6 they come from the bootstrap of whole MLRAs (Sect. 2.7). In Sect. 3.7 they come from whole MLRAs for the random and whole-MLRA schemes and from the ten regions for the regional scheme (Sect. 2.8). Differences between scenarios are paired. We call a difference clear only when its interval excludes zero; the intervals are not adjusted for multiplicity. Contrasts not shown in the tables are given in the text with their intervals.

## 3.1 The key on measured data

Mollisols were the most frequent order: 27.6 % of the 26,726 pedons (22.0 to 33.6), the no-information rate. With the laboratory data alone (scenario A), the key placed 35.9 % of pedons in their recorded order (30.3 to 41.8; Table 1). This was not clearly better than the majority class (+8.3 points, −2.5 to 19.0).

The NASIS morphology raised accuracy by 20.9 points (B minus A, 17.9 to 24.2), to 56.8 %. Inferring diagnostic horizons from the designations (C) lowered it by 0.24 points (0.12 to 0.35); Table 1 rounds the two accuracies to 56.8 and 56.5 %.

The best attainable scenario, H, adds soil climate regimes derived from PRISM to C. It reached 60.0 % at order level (56.8 to 63.2; Table 1, Fig. 3), with kappa 0.52 (0.48 to 0.55) and balanced accuracy 51.6 %. At lower levels it reached:
- suborders, 35.8 % (30.4 to 41.8);
- great groups, 23.7 % (19.1 to 28.8).

With all recorded attributes and the recorded regimes (F), the key matched 61.3 % of orders, 43.6 % of suborders and 29.6 % of great groups.

The suborder and great-group accuracies are over the 26,581 pedons with a recorded suborder and the 26,570 with a recorded great group. In A and B, 1,915 and 1,896 pedons were not placed at these levels and count as wrong. Of the recorded names, 3,198 suborders and 4,264 great groups (16.0 %) are not taxa of the 13th edition, mostly former Borolls, Ochrepts, Orthids and Boralfs, so the key cannot match them. Among pedons whose recorded name is a 13th-edition taxon, H reached 40.7 % at suborder level and 28.2 % at great-group level.


![**Figure 3.** Correct soil order as the attribute groups that SOLUS does not map are given back one at a time, from S (the properties of the kind SOLUS maps, as measured in the pedon) to Z12 (every attribute the key reads, with the estimates of Z8 to Z12), and with the full data as the soilKey loader reads them and PRISM climate (H); 26,726 KSSL pedons. Dark bars: accuracy, with its 95 % interval; blue bars: paired gain of each step over the one above, with its 95 % interval in brackets. Z2 to Z7 and Z9 to Z12 are drawn as one step each; Table 2 gives every scenario. Intervals from a bootstrap of whole MLRAs (260 clusters). Grey band and dashed line: always predicting the majority class (Mollisols), with its interval. Blue-grey band and lines: agreement at order level between the classification as sampled and a second expert classification, correlated or by the laboratory (Sect. 3.6, Fig. 5), on the pedons that have one (15,181 and 8,341). All values are measured or recorded in the pedon, except those estimated in Z8 to Z12, so they show what the key does with these attributes known without map error; they are not map accuracies.](figures/fig3_attribute_ladder.png)

## 3.2 Where the key goes wrong

In scenario H, 16,038 pedons (60.0 %) were keyed to their recorded order (Fig. 4). The other 10,688 split three ways:
- in 5,124 (19.2 %) the recorded order could not be decided for want of data, and the key moved on;
- in 2,882 (10.8 %) the recorded order was tested and failed;
- in 2,682 (10.0 %) an earlier order passed first.

An undecided recorded order was thus the most frequent category of the trace: 19.2 % of all pedons and 47.9 % of the 10,688 disagreements, even with every laboratory and NASIS attribute available. Among the 5,124 undecided pedons, the attributes most often missing were:
- base saturation by NH4OAc, 2,685 pedons;
- calcium carbonate, 1,793;
- dry Munsell value, 1,634;
- organic carbon, 1,452.

A pedon often lacked several of these at once, so the counts overlap and do not add up.

Moving on past an undecided order is what lets the key classify most pedons at all. Had it stopped at the first undecided order, it would have reached a conclusive decision for only 7.1 % of pedons in H, with an accuracy of 71.6 % among them, and for 0.7 % in S. The first undecided order was most often the Andisols, then the Spodosols, whose tests need oxalate extracts, phosphate retention or volcanic glass that few pedons have. Letting undecided Gelisols and Oxisols pass changed the conclusive share by at most 0.3 points.

In number, Mollisols were the most affected order. The Mollisol criteria could not be decided in 2,736 of the 7,368 Mollisols (37.1 %), and base saturation was missing in 1,966 of these. They failed in a further 928. As a share, undecided cases were as common among Spodosols (497 of 1,197, 41.5 %) and Andisols (183 of 476, 38.4 %):
- the undecided Spodosols mostly lacked oxalate-extractable Al and Fe (464 of 497);
- every one of the 183 undecided Andisols lacked phosphate retention and volcanic glass.

Among Ultisols, 737 of 3,007 were tested and failed.

Recall in H (Fig. 4, Table 3):
- highest for Alfisols, 78.6 % (73.4 to 82.2);
- 57.7 to 68.7 % for Entisols, Histosols, Aridisols, Inceptisols and Ultisols;
- 48.9 % for Vertisols (41.0 to 57.3);
- 46.0 % for Mollisols (41.5 to 50.6);
- 41.0 % for Andisols (24.0 to 50.7);
- lowest for Spodosols, 32.2 % (25.6 to 38.5).

The 3 Gelisols were never recovered.

Precision, the share of pedons assigned to an order that belong to it by their recorded class, shows the other side of these errors (Table 3):
- **High.** 87.8 % for Mollisols, 87.1 % for Spodosols and 90.4 % for Histosols: when the key reached these orders, it was usually right.
- **Low for the orders that collect errors.** 60.8 % for Alfisols (8,307 pedons assigned, including 1,613 Mollisols and 793 Ultisols), 42.1 % for Entisols and 41.2 % for Inceptisols, the late orders that collect pedons whose earlier orders were undecided.
- **Aridisols.** 58.4 % (790 of 1,900 assigned pedons belonged to other orders).
- **Oxisols.** Absent from the reference set, they were assigned to 76 pedons.


![**Figure 4.** What the key does with the pedons of each recorded order, in four scenarios: S (SOLUS-type properties), X (the ladder up to clay films), Z12 (everything the key reads, with the estimates) and H (full data); the title of each panel gives its overall accuracy. Each bar divides the pedons of a recorded order (number in parentheses) by the trace of the key. Correct: the key assigned the recorded order (its share is the recall). Another order passed first: the key stopped at an order tested earlier. Recorded order failed its criteria: the key tested the recorded order and rejected it. Recorded order undecided: the key lacked the data to decide it. Numbers: shares of 15 % or more. Black bars: 95 % interval of the recall from a bootstrap of whole MLRAs (none where the recall is zero). Gelisols (3 pedons) are left out. In S and X nearly all Vertisols count as failed: without records of cracks or slickensides, soilKey reads the cracks criterion of the Vertisols as absent rather than undecided (Sect. 2.2). Half pass once slickensides are added (Z), so part of the "failed" class reflects missing morphology and the undecided share is a lower bound.](figures/fig4_key_outcomes.png)

Table: **Table 3.** Confusion matrix of scenario H (all laboratory and NASIS data, regimes from PRISM; 26,726 pedons). Rows: recorded order; columns: order assigned by the key (Alf, Alfisols; And, Andisols; Ari, Aridisols; Ent, Entisols; Gel, Gelisols; His, Histosols; Inc, Inceptisols; Mol, Mollisols; Oxi, Oxisols; Spo, Spodosols; Ult, Ultisols; Ver, Vertisols). Bold: correct. Recall: share of the pedons of a recorded order keyed to it (intervals in Fig. 4). Precision: share of the pedons assigned to an order that belong to it. Oxisols are absent from the reference set.

| Recorded | Alf | And | Ari | Ent | Gel | His | Inc | Mol | Oxi | Spo | Ult | Ver | n | Recall (%) |
|------------|-----:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|-----:|------:|------:|
| Alfisols | **5047** | 9 | 246 | 262 | 0 | 0 | 304 | 140 | 10 | 27 | 356 | 20 | 6421 | 78.6 |
| Andisols | 39 | **195** | 2 | 41 | 0 | 0 | 160 | 25 | 0 | 5 | 9 | 0 | 476 | 41.0 |
| Aridisols | 241 | 2 | **1110** | 149 | 0 | 0 | 128 | 37 | 12 | 0 | 0 | 4 | 1683 | 66.0 |
| Entisols | 123 | 4 | 201 | **1716** | 1 | 9 | 366 | 53 | 7 | 2 | 14 | 2 | 2498 | 68.7 |
| Gelisols | 0 | 0 | 0 | 3 | **0** | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 3 | 0.0 |
| Histosols | 9 | 0 | 0 | 78 | 0 | **216** | 14 | 1 | 0 | 2 | 0 | 0 | 320 | 67.5 |
| Inceptisols | 272 | 74 | 118 | 540 | 0 | 10 | **1998** | 120 | 8 | 17 | 73 | 16 | 3246 | 61.6 |
| Mollisols | 1613 | 19 | 196 | 676 | 0 | 0 | 1375 | **3387** | 9 | 3 | 12 | 78 | 7368 | 46.0 |
| Spodosols | 139 | 13 | 0 | 328 | 0 | 3 | 248 | 1 | 0 | **386** | 79 | 0 | 1197 | 32.2 |
| Ultisols | 793 | 7 | 0 | 255 | 0 | 1 | 169 | 16 | 28 | 1 | **1735** | 2 | 3007 | 57.7 |
| Vertisols | 31 | 0 | 27 | 28 | 0 | 0 | 93 | 78 | 2 | 0 | 0 | **248** | 507 | 48.9 |
| Assigned | 8307 | 323 | 1900 | 4076 | 1 | 239 | 4855 | 3858 | 76 | 443 | 2278 | 370 | 26,726 |  |
| Precision (%) | 60.8 | 60.4 | 58.4 | 42.1 | 0.0 | 90.4 | 41.2 | 87.8 | 0.0 | 87.1 | 76.2 | 67.0 |  |  |

## 3.3 The selected SOLUS properties rarely let the key decide

Scenario S gave the key 13 properties of the kind SOLUS maps, as the pedon's own measurements, plus the climate regimes of H. It is free of prediction error. It placed 9.9 % of pedons in their recorded order (8.1 to 12.0). This was 17.7 points below the majority class (−24.1 to −12.1), and kappa was 0.002 (−0.005 to 0.012), indistinguishable from chance.

In the trace of the key, the low accuracy came from undecided tests rather than failed ones:
- In 21,945 pedons (82.1 %) the recorded order was undecided. In a further 1,771 it failed, and in 360 an earlier order passed.
- Orders that cannot be decided are skipped, so most pedons ran through the key to its last orders. 23,192 pedons (86.8 %) were keyed as Entisols.
- 2,220 of the 2,650 correct answers were Entisols, 252 Inceptisols and 172 Histosols.
- Recall was zero for Mollisols, Ultisols, Aridisols, Spodosols, Vertisols and Andisols, and 0.1 % for Alfisols.

Among the 21,945 undecided pedons, the attributes most often missing were all ones SOLUS does not map:
- base saturation, 13,418;
- moist Munsell value and chroma, 12,199;
- dry Munsell value, 11,642;
- structure, 11,124;
- rupture resistance, 10,488;
- clay films, 9,630.

Scenario S kept the gaps in each pedon's own measurements, so a complete property map might seem to decide more. Most undecided pedons lacked more than that: 21,862 of the 21,945 (99.6 %) lacked at least one attribute that SOLUS does not map, and only 83 (0.4 %) lacked only attributes SOLUS maps or the climate regimes. This co-occurrence is what we observed. We did not test what completing the mapped properties would do, and a first-match key could then take another branch.

In S, 505 of the 507 Vertisols failed rather than stayed undecided. Without records of cracks or slickensides, soilKey reads the cracks criterion of the Vertisols as absent (Sect. 2.2). Counted as undecided, they would raise the undecided share to at most 22,450 pedons (84.0 %). The 82.1 % is therefore a lower bound on the share of pedons for which missing data stopped the key (Fig. 4).

Resampling the same values to the SOLUS depths (T) changed nothing: 9.9 % (8.1 to 11.9); T minus S was −0.03 points (−0.11 to 0.03). Nor did holding S as the SOLUS product holds it. Cutting every horizon at 150 cm (S150) changed accuracy by 0.00 points (−0.03 to 0.02), adding the R and Cr contacts (S150c) by +0.02 (−0.01 to 0.06), and giving the values at the SOLUS point depths as layers (T150p) by +0.01 (−0.07 to 0.09). The undecided share stayed between 81.2 and 82.9 %. Adding only the laboratory horizon designations to S (U) raised accuracy to 31.3 % (26.6 to 35.9), a gain of 21.4 points (16.4 to 26.6).

## 3.4 What each attribute group is worth

Giving back, one group at a time, what SOLUS lacks raised order accuracy from 9.9 % in S to 59.9 % in Z12 (56.8 to 63.0). This is a gain of 50.0 points (46.1 to 54.1; Table 2, Fig. 3). Three groups carried most of it:
- structure (W): +16.2 points (13.3 to 19.3);
- clay films (X): +16.7 points (11.7 to 22.8);
- exchangeable sodium with the horizon designations (Y): +10.7 points (8.7 to 12.6).

Together they gave 43.5 points (Y minus V, 39.1 to 48.2). Structure and clay films cannot be ranked: the paired difference between their gains was 0.6 points (−6.8 to 8.5), and without the flagged pedons their order reverses (Sect. 3.6).

The other steps were smaller:
- base saturation and colour, the first step (V): +0.6 points (0.1 to 1.3);
- slickensides, COLE, oxalate extracts and pH 8.2 chemistry (Z): +2.3 (1.3 to 3.5);
- the further laboratory and NASIS attributes of Z2 to Z7: +0.7 in total (0.3 to 1.1);
- dry Munsell value estimated from the moist one (Z8): +2.4 (1.5 to 3.3);
- the remaining estimates, Z9 to Z12: +0.5 (0.3 to 1.0).

Kappa rose from 0.002 in S to 0.52 in Z12. Overall, Z12 and H did not differ (−0.1 points, −0.7 to 0.4), but two differences cancel in this. Switching off the lookup of the NASIS diagnostic features in H (H_nodiag) lowered accuracy by 3.7 points (2.8 to 4.8), to 56.3 %. Switching it on in Z12 (Z12_diag) raised accuracy by 1.4 points (1.0 to 1.8), to 61.2 %. With the lookup the same in both, H fell short of Z12 by 3.6 points without it (2.6 to 4.7) and by 1.2 with it (0.8 to 1.8), which reflects the other differences between the two configurations (Sect. 2.3). The lookup can act only on the 14,285 pedons with recorded diagnostic features. It changed the order of 1,489 pedons in H, 1,155 to their recorded order and 157 away from it, mostly in orders whose tests need rarely measured data:
- without it, H found no Andisols (41.0 % with it);
- Histosols fell from 67.5 to 56.2 %, Mollisols from 46.0 to 37.3 % and Spodosols from 32.2 to 26.3 %.

The groups acted on particular orders (Fig. 4 shows S, X, Z12 and H):
- **Mollisols.** Recall rose from 0 in S to 41 % with structure (W). It stayed near 40 % until Z7, then rose to 48.1 % in Z12 (43.6 to 52.7), most of that with the estimated dry value (Z8), which the mollic epipedon test reads.
- **Alfisols and Ultisols.** Alfisols rose from 0.1 to 77.0 % and Ultisols from 0 to 57.7 %.
- **Vertisols, Aridisols, Spodosols and Andisols.** They stayed at zero recall through X:
  - Aridisols appeared at Y (66 %), with the designations;
  - Vertisols appeared only when slickensides were given (Z, 49 %);
  - Andisols appeared only with phosphate retention, volcanic glass and the other andic attributes of Z2 to Z4 (30 %);
  - Spodosols rose in steps: 19 % at Y, 26 % with the oxalate extracts (Z) and 35 % at Z8.
- **Entisols and Inceptisols.** They gave pedons up to other orders as those became reachable. Entisols fell from 88.9 % in S to 49.3 % in X and recovered to 67.6 % in Z12. Inceptisols rose from 8 % in S to 77 % with structure (W), then fell to 60 % in Z12.

The gain of a group depended on when it entered the ladder. Removing each group from Z12 on its own gave a different ranking (Table 4):
- **Base saturation and colour, with the estimated dry colour.** Removing them cost the most, 16.0 points (13.2 to 19.2). The matching ladder steps (V and Z8) gave 3.0. Without them, recall fell to zero for Mollisols (from 48.1 %) and Spodosols (from 34.5 %), and to 34.3 % for Aridisols (from 67.9 %). These are the orders whose tests read colour and base saturation, through the mollic epipedon, the spodic horizon and the epipedon test of the Aridisols. In the ladder these attributes entered before structure and clay films, when the key had no diagnostic horizon that needed them. Removed apart (Sect. 2.6), the colour carried nearly all of the loss:
  - without the moist and dry Munsell colour, the key lost 15.5 points (12.6 to 18.7) and again found no Mollisols or Spodosols;
  - without the NH4OAc base saturation, it lost 1.2 points (0.7 to 1.7), mostly in Ultisols (54.4 %) and Mollisols (45.3 %). The base saturation by sum of cations, which Z12 also reads, bounds the NH4OAc value from below where it is 50 % or more, and the Ultisol test reads it directly;
  - the two losses nearly add up: their interaction, 0.7 points (0.4 to 1.1), is small, although its interval excludes zero.
- **Designations.** Removing them cost 11.9 points (9.8 to 14.2). Aridisols and Spodosols fell to zero, Alfisols to 60.3 % and Ultisols to 41.3 %.
- **Structure.** Removing it cost 9.9 points (8.4 to 11.6). Inceptisols fell from 60.3 to 10.8 % and Mollisols to 29.5 %.
- **The Z group.** Removing it cost 2.5 points (1.5 to 3.8): Vertisols and Andisols fell to zero and Ultisols to 42.2 %.
- **The estimated dry colour on its own.** Removing it cost 2.4 (1.5 to 3.3), mostly through Mollisols (38.7 %).
- **Exchangeable sodium.** Removing it cost 1.1 points (0.1 to 2.3), through Ultisols (42.1 %).
- **Clay films.** Removing them cost only 0.3 points (0.02 to 0.65), against a ladder gain of 16.7. Recall of Alfisols fell from 77.0 to 74.5 % and of Ultisols from 57.7 to 56.5 %. With the designations present, the key found Alfisols and Ultisols nearly as often without the films. Without the designations, removing the films cost 16.5 points (11.4 to 22.8), close to their gain on the ladder. Removing both cost 28.4 points (22.7 to 34.7), far more than the 12.3 points of the two removed one at a time (interaction −16.2, −22.5 to −11.1). Without either, the key found 3.7 % of Alfisols and 6.4 % of Ultisols, and keyed most of the rest as Inceptisols. It recognises the argillic horizon from clay films or from a Bt designation, and either one suffices.

For the ablation, a pedon whose input a removal did not change kept its Z12 result. On 60 pedons this shortcut gave the same classes as a full run.


Table: **Table 4.** Ablation from Z12 (59.9 %; 26,726 pedons): order accuracy with one group of attributes removed at a time. Loss: Z12 minus the scenario without the group, in percentage points, with its paired 95 % interval from the bootstrap of whole MLRAs. Pedons changed: pedons whose assigned order changed. Gain on the ladder: the gain when the group was added in Table 2, for comparison. Last column: the loss without the 1,203 pedons with impossible coordinates (Sect. 3.6). Removing the designations leaves the inference from designations on, with nothing to read; removing the dry colour estimates keeps the recorded dry colour.

| Group removed from Z12 | Order without it (%) | Loss (points) | Pedons changed | Gain on the ladder (points) | Loss without flagged pedons (points) |
|------------------------------|--------:|----------------:|--------:|-------------:|----------------:|
| NH4OAc base saturation and Munsell colour (with their estimates) | 43.9 | 15.97 [13.20, 19.17] | 6,311 | 0.6 (V); 3.0 with Z8 | 16.56 [13.74, 19.59] |
| lab horizon designations | 47.9 | 11.94 [9.75, 14.23] | 7,306 | 10.7 with Na (Y) | 11.84 [9.51, 14.22] |
| structure (type, grade, size) | 50.0 | 9.93 [8.44, 11.60] | 5,823 | 16.2 (W) | 10.11 [8.54, 11.79] |
| slickensides, COLE, oxalate Al/Fe/Si, bases and CEC at pH 8.2 | 57.4 | 2.47 [1.46, 3.76] | 1,453 | 2.3 (Z) | 2.55 [1.51, 3.99] |
| dry colour estimated from moist (Z8–Z10) | 57.5 | 2.38 [1.51, 3.33] | 1,016 | 2.4 (Z8) | 2.47 [1.58, 3.50] |
| exchangeable Na and ESP | 58.8 | 1.06 [0.10, 2.33] | 1,012 | 10.7 with designations (Y) | 1.08 [0.11, 2.50] |
| clay films | 59.6 | 0.31 [0.02, 0.65] | 469 | 16.7 (X) | 0.24 [−0.04, 0.59] |

## 3.5 Regimes from climate

Taking the soil climate regimes from PRISM added 3.5 points to C (H minus C, 1.8 to 5.5). This was 1.3 points short of the recorded regimes (H minus F, −2.4 to −0.6): a small difference, but not zero. The recorded regimes show where the gain lies (Table 1):
- the moisture regime alone (E) gave 4.5 points (3.0 to 6.4);
- the temperature regime alone (D) gave 0.3 (0.1 to 0.5).

Potential evapotranspiration by Hargreaves–Samani beat Thornthwaite by 1.5 points (H minus G, 0.3 to 2.7). The Aridisols alone account for more than that:
- their recall rose by 40.5 points (29.8 to 52.4), from 25 % in G to 66 % in H, worth about 2.6 points of overall accuracy;
- losses elsewhere offset part of this; for example, Alfisol recall fell from 82 to 79 %.

Where the recorded classification names the regime, the PRISM rules agreed with it for 80.6 % of the 18,441 pedons with a recorded moisture regime other than aquic, and for 75.6 % of the 20,874 with a recorded temperature regime. Two confusions dominate. The rules made 2,726 of the 4,361 recorded frigid pedons cryic, and gave an aridic regime to 691 recorded ustic and 553 recorded xeric pedons. Of the 3,904 pedons with an aquic regime, which climate cannot give, the rules made 2,904 udic.

Climate also made the key assign Aridisols too often. In H, Aridisols passed before the recorded order in 761 pedons, against 206 with the recorded regimes (F). These 761 were Alfisols (246), Entisols (201), Mollisols (196) and Inceptisols (118). Recall of the true Aridisols was still 5.6 points lower than in F (−9.6 to −2.8).

Below the order, the regime matters more, because suborders and great groups are named by it:
- at suborder level, H fell 7.7 points short of F (−9.9 to −5.8), although it gained 12.8 over C (9.3 to 16.1);
- at great-group level, H fell 5.9 points short of F (−7.6 to −4.4) and gained 8.4 over C (5.9 to 10.7).

The recorded regimes added 4.8 points over C at order level (3.2 to 6.7), 20.6 at suborder level (17.6 to 23.6) and 14.3 at great-group level (12.4 to 16.4). The climate rules thus recovered about three quarters of the order-level gain, but under two thirds of the suborder gain and three fifths of the great-group gain.

## 3.6 Robustness of the key results

*Spatial clustering.* The MLRA intervals were 5.3 to 10.0 times wider than binomial intervals that ignore clustering. Two alternatives gave similar results:
- dropping the 2,207 pedons without a recorded MLRA;
- using 2° grid blocks (253 clusters) instead of MLRAs.

Every ladder step of Table 2 kept its sign under both, and so did every contrast tested: A and S against the majority class; C minus A; H minus C, F and G; G minus C; Z12 minus S, Z8 and H; Y minus V; and Z7 minus Z. Whether its interval excluded zero changed only for steps of 0.21 points or less (Z2 minus Z, Z3 minus Z2, Z6 minus Z5). Laboratory data alone remained indistinguishable from the majority class under all three cluster definitions.

*Coordinates.* The primary analysis keeps the 1,190 pedons at the shared Columbia coordinate. Their location enters only through the climate regimes taken from PRISM (and the 2° blocks above); their MLRAs are the recorded ones. Leaving out all 1,203 pedons with impossible coordinates changed order accuracy by at most 1.4 points, in scenario A (35.9 to 34.5 %). S became 10.2 % and both H and Z12 59.2 %.

Every ladder step and each of the contrasts above kept its sign and whether its interval excluded zero; for example:
- structure +16.7 points (13.7 to 19.8);
- clay films +15.2 (11.1 to 20.5);
- H minus F −1.4 (−2.4 to −0.6).

Every ablation loss changed by 0.6 points or less (Table 4). The loss from clay films became 0.2 points (−0.04 to 0.59), now including zero.

*Agreement between experts.* Where a second expert classification exists, it agreed with the classification as sampled at order level for 87.0 % of pedons as correlated (85.3 to 88.6; 15,181 pedons) and 86.1 % as classified by the laboratory (84.4 to 87.8; 8,341 pedons; Fig. 5a). The key agreed more often with the second classification than with the reference:
- with the correlated order, 63.4 % against 59.7 %, a difference of 3.8 points (2.7 to 4.7);
- with the laboratory order, 60.7 % against 55.7 %, a difference of 5.0 points (3.7 to 6.4).

Where the two experts disagreed, the key gave the second expert's order for 53.4 % of the 1,974 pedons (48.8 to 57.6) and the reference order for 24.4 % (21.3 to 28.0) against the correlated class, and 57.0 % against 21.1 % for the 1,159 pedons with a laboratory class. In 95 % and 91 % of these pedons with both dates, the second classification was the later one (Fig. 5b). The key agreed with at least one of the two experts for 66.6 % (63.4 to 69.6) and 63.7 % (60.4 to 66.7) of pedons.

Of the 1,613 recorded Mollisols that H keyed as Alfisols, 767 have NASIS diagnostic features, and 681 of these (88.8 %) record a mollic epipedon, against 97.3 % of the recorded Mollisols keyed as Mollisols. The describer recorded a mollic epipedon that the key did not accept.

*Age of the reference class.* These subsets leave out the 2,715 pedons without a classification date, and their results are point estimates.
- **Numbers.** Pedons classified since 1990, 1999 and 2014 numbered 16,267, 10,782 and 2,025.
- **Order level.** H reached 62.6, 61.3 and 64.1 % and Z12 62.1, 60.2 and 61.8 %, against 60.0 and 59.9 % on all pedons. Laboratory data alone fell from 35.9 to 27.3 % since 2014. S stayed between 8.8 and 12.1 %.
- **Great groups.** The accuracy of H rose from 23.7 to 29.7 % since 2014.
- **Ladder.** It was steep in every period, but the size of its steps moved. Among pedons classified since 2014, structure gave 24.9 points and clay films 8.4.
- **Recall.** Among pedons classified since 1999, recall in H was higher than overall for Spodosols (52 against 32 %), Mollisols (55 against 46 %), Andisols (50 against 41 %) and Histosols (79 against 68 %), and lower for Ultisols (50 against 58 %) and Alfisols (75 against 79 %).

*Reproducibility.* The panel was rebuilt and scenarios A to H and S to Z keyed again, before the glossic correction and before Z2 to Z12 existed. The order of every pedon was the same in A and in S to Z, and differed for one pedon in B to H. The glossic correction changed no order in any scenario; it changed only great groups (Sect. 2.2).


![**Figure 5.** Agreement between expert classifications, as a reference for the agreement of the key (Sect. 3.6). Besides the classification of the pedon as sampled, the reference of this study, the KSSL holds a classification as correlated for 15,181 pedons and one by the Soil Survey Laboratory for 8,341. (a) Share of pedons whose two classifications give the same order: the two soil scientists (dark points), and the key in scenario H against the classification as sampled, against the second classification and against either; 95 % intervals from a bootstrap of whole MLRAs. (b) Pedons whose two expert classifications differ in order, by whose order the key gives. Right: share of these pedons, among those with both classifications dated, in which the second classification is the later one.](figures/fig5_expert_agreement.png)

## 3.7 Direct against hybrid prediction

Table 5 and Fig. 6 give the comparison on 12,660 pedons in 247 MLRAs. Three orders are small: Histosols (154 pedons), Vertisols (269) and Andisols (303). The rule applied to the recorded diagnostics reached 81.8 %, an empirical reference for this rule (Sect. 2.8), and the majority class (Mollisols) was 30.4 %. These pedons are easier for the key than the rest of the panel: scenario H placed 65.7 % of them in their recorded order, against 54.8 % of the other 14,066. The order shares of the two sets differed by up to 5.4 points (Mollisols, 30.4 against 25.0 %), but composition does not explain the gap: weighted to the joint shares of the ten orders present in both, H placed 66.3 and 53.3 %.

*Primary comparison.* With ten folds of whole MLRAs, the direct random forest placed 55.5 % of pedons in their recorded order. The chain hybrid placed 52.4 % and the independent hybrid 52.3 %. Chain minus direct was:
- −3.10 points in accuracy (−4.99 to −1.46);
- +0.194 in log loss (+0.140 to +0.256).

Both intervals exclude zero against the hybrid, so under the rule fixed before the run the hybrid does not win. The independent hybrid was no better: −3.14 points (−4.97 to −1.45), log loss +0.216 (+0.167 to +0.277).

By MLRA, unweighted (Fig. 6a), the chain was more accurate in 47 MLRAs (3,521 pedons), less accurate in 112 (7,081 pedons) and tied in 88. The tied MLRAs were mostly small (median 11 pedons).

*Secondary outcomes.* Kappa was lower for the chain under whole-MLRA validation (−0.038, −0.062 to −0.018). Balanced accuracy did not differ clearly (−1.1 points, −3.3 to 0.9).

*Other validations* (Fig. 6b). The hybrid did not win under either:
- **Ten regions left out.** The chain was 2.90 points less accurate (−6.80 to +0.31), an interval that includes zero, and its log loss was clearly worse (+0.268, +0.185 to +0.355). The independent hybrid was clearly less accurate (−3.56, −7.48 to −0.17). The chain was more accurate in 5 of the 10 regions. These intervals rest on ten resampling units.
- **Random folds.** The chain was 5.99 points less accurate (−7.45 to −4.70), with log loss +0.256 (+0.211 to +0.314).

*Extrapolation.* The design predicted that the hybrid-minus-direct difference would improve from random to whole-MLRA to regional validation. The test compares the paired differences between schemes; positive accuracy values mean the gap narrowed. It supported the first step only:
- **Random to whole MLRAs.** The accuracy gap narrowed by 2.9 points (0.9 to 4.8) and the log-loss gap by 0.062 (0.023 to 0.102).
- **Whole MLRAs to regions.** The accuracy gap did not change (+0.2 points, −2.3 to 2.8), and the log-loss gap widened by 0.074 (0.014 to 0.142).
- **Random to regions.** The accuracy gap narrowed by 3.1 points (0.1 to 5.8), but the log-loss gap did not change (+0.012, −0.049 to 0.087).

Both routes lost accuracy as validation moved away from the training data:
- the direct model went from 68.6 % with random folds to 55.5 % with whole MLRAs left out and 46.4 % with regions left out;
- the chain went from 62.6 to 52.4 and 43.5 %.

The rule lost less than the direct model in MLRAs absent from training, but did not overtake it, and gained nothing more in regions absent from training.

*By order.* Under whole-MLRA validation, the chain had higher recall than the direct model for Andisols (26 against 12 %) and slightly higher for Entisols, Histosols, Aridisols and Mollisols. It had lower recall for:
- Alfisols, 53 against 62 %;
- Ultisols, 38 against 48 %;
- Inceptisols, 34 against 40 %;
- Vertisols, 6 against 13 %.

With regions left out, balanced accuracy was 2.1 points higher for the chain, but not clearly (−1.4 to 6.7). The orders behind it were:
- gains for Spodosols (+29 points, 39 against 10 %), Andisols (+8), Histosols (+5), Vertisols (+3) and Entisols (+2);
- losses for Inceptisols (−18) and Alfisols (−8).

*The diagnostics themselves* (analysis added after the results). With whole MLRAs left out, the ranking of the diagnostics depends on the metric.

By AUC, four diagnostics ranked lowest:
- the Inceptisol-type horizon, 0.71 (0.68 to 0.74), present in 36.3 % of pedons;
- the argillic-type horizon, 0.78 (0.74 to 0.81), in 53.5 %;
- slickensides, 0.78 (0.73 to 0.83);
- organic soil materials, 0.79 (0.72 to 0.88).

The other four ranked well:
- andic properties, 0.97 (0.95 to 0.99);
- the spodic horizon, 0.96 (0.94 to 0.98);
- low base saturation among argillic-type pedons, 0.90 (0.86 to 0.93);
- the mollic epipedon, 0.87 (0.83 to 0.89).

By Brier skill score against the training prevalence:
- slickensides (−0.02) and organic materials (0.02) had no skill;
- the Inceptisol-type (0.13) and argillic-type horizons (0.25) had little;
- the mollic, spodic, andic and low-base-saturation targets had 0.33 to 0.39.

With regions left out, skill fell further:
- AUC 0.69 for argillic-type, 0.63 for Inceptisol-type, 0.67 for slickensides and 0.54 for organic materials (0.38 to 0.96);
- Brier skill scores were negative for slickensides, andic properties and organic materials.

With random folds every AUC was 0.81 or higher.

The recall changes follow this pattern only in part:
- **Losses.** The chain lost recall mostly in orders whose rule reads the weakly predicted argillic-type and Inceptisol-type horizons (Alfisols, Ultisols, Inceptisols) and slickensides (Vertisols).
- **Gains.** It gained for Andisols, whose rule reads the well-ranked andic properties.
- **Exception.** It also gained for Andisols with regions left out, where the Brier skill score of andic properties was slightly negative.

*Exact probabilities* (added after the results). Replacing the 25 draws by the exact sum over the diagnostic states raised the accuracy of the hybrid under every validation and narrowed its gap to the direct model:
- **Whole MLRAs.** The chain placed 54.0 % of pedons, 1.46 points below the direct model (−3.29 to +0.15), an interval that includes zero. Its log loss was still worse (+0.081, +0.034 to +0.139). The independent hybrid gave −1.23 points (−3.30 to +0.51) and +0.105 (0.060 to 0.163); without the smoothing, the chain gave −1.51 points (−3.35 to +0.11).
- **Ten regions.** −1.87 points (−5.43 to +0.78), log loss +0.138 (0.073 to 0.205).
- **Random folds.** −4.19 points (−5.62 to −2.91), log loss +0.166 (0.125 to 0.222).

Under whole MLRAs, balanced accuracy was now slightly higher for the chain (+0.7 points, −1.5 to +2.5), and its recall of Andisols rose to 33 % against 12 % for the direct model. The draws had thus overstated the accuracy loss of the hybrid by about half. Under the win rule, the verdict stands: no accuracy interval excluded zero in favour of the hybrid, and its log loss was clearly worse under every validation.

*Current MLRA polygons* (added after the results). The recorded MLRA code matched the version 5.2 polygon that contains the pedon for 72 % of pedons. Of the 214 polygons with pedons, 166 were split across the folds of the historical codes, and 2,219 pedons (17.5 %) lay outside the main fold of their polygon. With folds and bootstrap units made from the polygons, the direct model placed 56.9 % of pedons and the exact chain 54.8 %: −2.05 points (−4.32 to −0.15), log loss +0.098 (0.059 to 0.147). The independent hybrid gave −2.20 points (−4.62 to +0.05).

*Sensitivity.* Neither the covariates nor the pedons at the default coordinate changed the verdict under the win rule:
- **Unofficial covariates (v2).** With the earlier covariate stack on the same pedons and folds, the direct model reached 55.3 % and the chain 52.4 %. Chain minus direct was −2.85 points (−4.67 to −1.08), log loss +0.194 (+0.143 to +0.253). No overall accuracy moved by more than 0.6 points, but two details did. The chain was more accurate in 60 MLRAs rather than 47. With regions left out, its accuracy interval excluded zero (−2.95, −6.60 to −0.01).
- **With the 821 pedons (v1).** Keeping the pedons at the default coordinate (13,481 pedons, 248 MLRAs; the random folds were not completed), the direct model reached 56.4 % and the chain 53.8 %. Chain minus direct was −2.57 points (−4.31 to −1.01), log loss +0.175 (+0.124 to +0.240).


Table: **Table 5.** Direct against hybrid prediction of the soil order on held-out pedons (primary run v3: 12,660 pedons in 247 MLRAs, official covariates; ten folds under each validation), in the order of Fig. 6. Accuracy: share of pedons assigned their recorded order. κ: Cohen's kappa. Mean recall: mean of the per-order recalls (balanced accuracy). Log loss: mean negative log probability of the recorded order, with probabilities floored at 0.001; lower is better. Difference: hybrid minus direct, paired, with its 95 % interval from the bootstrap of whole MLRAs (of the ten regions for the regional validation) below it; a negative accuracy difference and a positive log-loss difference favour the direct model. Random folds are grouped by location; whole MLRAs and ten regions: each fold leaves out whole MLRAs or one region. Chain: classifier chain. Hybrid rows without “exact” take their probabilities from 25 draws, as fixed in the design (the planned analysis); rows marked exact sum over the diagnostic states instead (added after the results, Sect. 3.7). MLRA polygons v5.2: folds and bootstrap units from the current MLRA polygons that contain the pedons, instead of the recorded codes; exact probabilities only.

| Model | Accuracy (%) | κ | Mean recall (%) | Log loss | Accuracy difference (points) | Log-loss difference |
|--------------------------|---------:|-------:|--------:|-------:|------------------:|------------------:|
| **Random folds** |  |  |  |  |  |  |
| Direct | 68.6 | 0.611 | 59.0 | 0.892 | – | – |
| Hybrid, chain | 62.6 | 0.538 | 53.3 | 1.148 | −5.99 [−7.45, −4.70] | 0.256 [0.211, 0.314] |
| Hybrid, independent | 62.3 | 0.534 | 53.2 | 1.171 | −6.30 [−7.76, −4.99] | 0.279 [0.233, 0.337] |
| Hybrid, chain, exact | 64.4 | 0.560 | 54.9 | 1.059 | −4.19 [−5.62, −2.91] | 0.166 [0.125, 0.222] |
| Hybrid, independent, exact | 64.1 | 0.557 | 54.6 | 1.085 | −4.51 [−5.92, −3.30] | 0.193 [0.152, 0.248] |
| **Whole MLRAs** |  |  |  |  |  |  |
| Direct | 55.5 | 0.442 | 39.5 | 1.222 | – | – |
| Hybrid, chain | 52.4 | 0.404 | 38.4 | 1.416 | −3.10 [−4.99, −1.46] | 0.194 [0.140, 0.256] |
| Hybrid, independent | 52.3 | 0.404 | 38.9 | 1.439 | −3.14 [−4.97, −1.45] | 0.216 [0.167, 0.277] |
| Hybrid, chain, exact | 54.0 | 0.424 | 40.2 | 1.303 | −1.46 [−3.29, 0.15] | 0.081 [0.034, 0.139] |
| Hybrid, independent, exact | 54.3 | 0.426 | 41.0 | 1.328 | −1.23 [−3.30, 0.51] | 0.105 [0.060, 0.163] |
| **Ten regions** |  |  |  |  |  |  |
| Direct | 46.4 | 0.313 | 27.6 | 1.464 | – | – |
| Hybrid, chain | 43.5 | 0.286 | 29.7 | 1.732 | −2.90 [−6.80, 0.31] | 0.268 [0.185, 0.355] |
| Hybrid, independent | 42.9 | 0.281 | 29.2 | 1.758 | −3.56 [−7.48, −0.17] | 0.293 [0.222, 0.377] |
| Hybrid, chain, exact | 44.6 | 0.294 | 29.8 | 1.602 | −1.87 [−5.43, 0.78] | 0.138 [0.073, 0.205] |
| Hybrid, independent, exact | 44.9 | 0.300 | 30.4 | 1.622 | −1.55 [−5.72, 1.55] | 0.157 [0.100, 0.228] |
| **MLRA polygons v5.2** |  |  |  |  |  |  |
| Direct | 56.9 | 0.460 | 40.7 | 1.192 | – | – |
| Hybrid, chain, exact | 54.8 | 0.437 | 41.3 | 1.290 | −2.05 [−4.32, −0.15] | 0.098 [0.059, 0.147] |
| Hybrid, independent, exact | 54.7 | 0.435 | 42.3 | 1.317 | −2.20 [−4.62, 0.05] | 0.125 [0.086, 0.178] |

![**Figure 6.** Hybrid against direct prediction of the soil order (12,660 pedons with recorded diagnostics, 247 MLRAs; 821 pedons at a default coordinate removed; official covariates, v3). (a) Validation with each MLRA left out whole, as planned: accuracy of the classifier-chain hybrid (25 draws) minus that of the direct random forest in each MLRA, at the mean position of its pedons; size, pedons in the MLRA; values beyond ±40 points (8 MLRAs, all small) are drawn at ±40. Grey lines: MLRA boundaries, version 5.2 [@usdanrcs2022mlra]; the KSSL records MLRAs of earlier editions (46 of the 247 codes are not in version 5.2), so MLRAs are drawn as points, not as polygons. (b) Overall difference from the direct model, with 95 % intervals (Table 5), for the classifier-chain hybrid (circles) and the independent hybrid (triangles), with probabilities from 25 draws as planned (blue) or summed exactly over the diagnostic states (orange; added after the results, Sect. 3.7). Intervals from a bootstrap of whole MLRAs (random and whole-MLRA validations), of the ten regions (regional validation) or of the v5.2 polygons. Random folds are grouped by location. The accuracy of the direct model is given under each validation.](figures/fig6_direct_vs_hybrid.png)

# 4 Discussion

## 4.1 What limits the key: morphology and base saturation

Run by soilKey on each pedon's own measurements, the Keys to Soil Taxonomy placed six in ten pedons in their recorded order, and one in four in its great group (scenario H). Two earlier checks against expert classes worked at much smaller scale:
- an expert-weighted approximation of the Keys placed 64 % of 36 NCSS pedons [@mallah2022];
- a rule set for two orders reached 94 % on 309 Iraqi pedons [@sabti2026].

Our test applies the key, down to great group, to 26,726 pedons across the conterminous United States, and it records why each pedon was misclassified.

What stops the key most often is the absence of an attribute rather than a wrong decision. Undecided recorded orders were the most frequent category of the trace, 48 % of the disagreements in H, though not a majority. Two kinds of attribute matter most:
- **Morphology**, as recorded in the field: structure, colour and the horizon designations. Morphology raised accuracy by about 20 points over the laboratory data alone, which were not clearly better than the majority class.
- **Base saturation**, a laboratory measurement but one that national products do not map. It was the attribute most often missing.

The ablation measures each group against everything else in Z12:
- Munsell colour cost the most (Mollisols and Spodosols could no longer be recognised); the NH4OAc base saturation alone cost little, probably because the base saturation by sum of cations, which Z12 also reads, could stand in for it (we did not remove both);
- the designations came next (Aridisols and Spodosols disappeared);
- structure followed (Inceptisols collapsed).

Slickensides and the oxalate and andic laboratory group matter for few pedons, but without that group Vertisols and Andisols could not be reached at all.

The comparison with Láng et al. needs care, because they worked in WRB with GlobalSoilMap properties and no designations [@lang2016]. They traced the confusions among African reference soil groups to missing base saturation, structure and clay-illuviation data, and named CaCO3, coatings and mottles as further gaps. Our ablation agrees on base saturation and structure, and calcium carbonate was the second attribute most often missing in H. In a setting like theirs, without designations, clay films were worth 17 points in our ladder, which also agrees. Only once the designations were present did removing the films cost almost nothing (0.3 points); without the designations they were worth 16.5 points, and removing both cost 28.4. The key reads the argillic horizon from either. The value of an attribute thus depends on what else is recorded, which a list of desirable properties cannot show.

The reference classes are expert judgements made over decades and under several editions of Soil Taxonomy, not an independent truth. In pedons classified since 2014, the key matched 64 % of orders and 30 % of great groups. Among pedons classified since 1999, recall rose for some orders (Spodosols, Mollisols, Andisols, Histosols) and fell for others (Ultisols, Alfisols). These are point estimates on subsets that differ in order mix and region, and the key was not rerun under each period's edition. They suggest, but do not show, that part of the disagreement lies in the labels. Two expert classifications of the same pedon give firmer evidence. The classification as correlated and that of the laboratory agreed with the classification as sampled for only 86 to 87 % of orders, and where they disagreed, the key sided with the later classification more than twice as often as with the reference. A key that reproduced every recorded order would thus not be the right target: about one order in eight is open to revision by a second expert, and the key agrees more with the revised class. Learners trained on recorded classes, such as the great-group models of Ramcharan et al. [@ramcharan2018], can absorb those labels' conventions. That may favour them over a key, and it applies to our direct model in Sect. 4.3 as well.

## 4.2 What a map would need to hold for the key to run

Thirteen properties of the kind SOLUS maps [@nauman2024], measured in each pedon, did not let the key decide: accuracy was below the majority class and kappa near zero. This is a statement about these attributes, not an evaluation of the SOLUS product, whose predictions at fixed depths have their own error and support. Nearly every pedon the key could not decide lacked at least one attribute that SOLUS does not map at all, so completing the mapped properties alone would not have supplied what these pedons lacked; what it would do to agreement was not tested. The direction of other changes cannot be assumed: scored against historical labels, a rule of thresholds can gain or lose agreement when missing data, depth or support change, because each change can open or close a different branch of the key. This is not a weakness of SOLUS. It follows the GlobalSoilMap specification of properties at fixed depths [@arrouays2014; @chen2022], as do POLARIS [@chaney2019] and SoilGrids 2.0 [@poggio2021], and that specification holds neither morphology nor base saturation. Lagacherie notes that many properties users need are still not mapped [@lagacherie2025]. For a taxonomic key, these are, in order of their cost when removed:
- Munsell colour, and base saturation by the method each criterion of the Keys names (by sum of cations for the Ultisols, for example);
- a record of the horizon sequence, which the key reads through the designations;
- structure.

Some gaps are cheap to fill. Estimating the dry Munsell value from the moist one by a fixed rule gave as much accuracy as the whole group of slickensides, oxalate extracts and pH 8.2 chemistry (2.4 against 2.3 points). The designations are harder: they stand for the sequence of genetic horizons, which no property map holds. SSURGO records designations and depths for the horizons of each soil component, but per component of a map unit, not per grid cell, and those components already carry a recorded class. Bottom-up mapping of soil layers [@odgers2011a; @odgers2011b] is one route to mapping a sequence. Horizons can also be recognised from spectra [@viscarrarossel2011; @weerasekara2024] or images [@jiang2021], but only where a profile is observed. Diagnostic horizons have been mapped locally or regionally [@liess2012; @zhi2018; @ryland2020; @dobos2019]. Structure has been mapped from covariates only as a class of surface structure, with random forests over large catchments of northern Australia in agency products [@thomas2018structure], and within fields from ranked observations by indicator kriging [@kerry2007]. A targeted search found no study that maps clay films from covariates (Sect. 2.10).

Climate approximates the recorded regimes at order level, but not below it. With fixed PRISM rules the key came 1.3 points short of the recorded regimes for orders, a small but clear gap. The rules recovered a smaller share of the regime gain at suborder and great-group level, where regimes name the classes. They also assigned Aridisols too often. A soil water balance such as the Newhall model [@winzeler2013] may do better, but two limits remain:
- its national regime map agreed with the earlier map over 75.6 % of the area;
- the aquic regime cannot come from climate at all.

Regime maps need the same scrutiny as property maps before they feed a key.

## 4.3 Predicting the diagnostics did not beat predicting the class

Applied to the recorded diagnostics, the simplified order rule placed 82 % of pedons. Applied to diagnostics predicted from 1 km covariates, it placed 52.4 % with whole MLRAs left out, against 55.5 % for a random forest that predicted the order directly. With exact rather than simulated probabilities the gap halved, to 1.5 points, and its interval included zero, so the verdict rests on log loss, which favoured the direct model in every run, and on the absence of any gain in accuracy, not on a clear loss; only with the version 5.2 polygons did the interval of the accuracy loss exclude zero, and only just (−2.05 points, −4.32 to −0.15). The hybrid did not win in any run:
- with or without a classifier chain;
- with simulated or exact probabilities, and with historical MLRA codes or the version 5.2 polygons;
- with the earlier or the official covariates;
- under all three validations in v2 and v3, and under whole-MLRA and regional validation in v1, which kept the pedons at the default coordinate.

This agrees with the earlier comparisons we found, all smaller and without spatial validation:
- for great groups, the direct route had the higher purity on 126 Iranian profiles [@jafari2012];
- for texture classes, where predicted fractions are only a loose analogue of predicted diagnostics, it was as accurate or better [@saurette2022; @liu2025; @mirzaei2024]. The one exception was a distance-weighted accuracy that favoured the indirect route [@saurette2022].

Our test adds national scale, whole-MLRA and regional validation, and a measured reference for the rule on recorded diagnostics. The closest regional precedent, e-SOTER, mapped WRB diagnostics and applied a simplified tree, but reported no accuracy for the resulting groups [@dobos2019].

The skill of the predicted diagnostics, analysed after the results, is consistent with where the hybrid lost. The common argillic-type and Inceptisol-type horizons had little skill beyond their prevalence, and slickensides and organic materials none. The chain lost recall in the orders that the rule assigns through these diagnostics. In each joint draw the rule keys the predicted diagnostics in sequence, so an error in an early diagnostic changes every later decision. Threshold-based indices computed from separately predicted properties amplify their errors in the same way [@angelini2023]. Modelling the dependence between diagnostics with a classifier chain [@read2011] changed accuracy by less than a point. The gap left by the rule itself, 82 % on recorded diagnostics, shows that the rule could be improved too. Our results suggest that larger gains would come from better prediction of the common diagnostics, but we did not test this.

We expected the rule to extrapolate better, because it does not depend on where a pedon lies. Pedologically grounded models have transferred between continents in this spirit [@angelini2020]. The test supported the expectation only in part. From random to whole-MLRA validation the gap between hybrid and direct narrowed in both accuracy and log loss. From whole MLRAs to regions it did not narrow in accuracy, and the log-loss gap widened. Balanced accuracy was higher for the chain with regions left out, but not clearly, and these intervals rest on ten units. The direct model lost 13 points of accuracy from random to whole-MLRA validation. This is a smaller version of the loss of skill under spatial validation reported for other mapping models [@ploton2020]. With regions left out, several diagnostics had no skill over their prevalence. That is consistent with predicting outside the area of applicability of the models [@meyer2021], which we did not compute.

The comparison has a narrow scope:
- a simplified order rule with eight targets, not the key;
- one random-forest learner, not tuned;
- about twenty covariates at 1 km, coarser than the 100 m of SOLUS [@nauman2024], and no SOLUS properties, which were fitted to these pedons.

Finer covariates, property maps as inputs, joint prediction of several soil variables [@angelini2017; @nauman2026] or another learner might change the size of the gap. The result therefore does not show that the hybrid route cannot work. It shows that with this rule, learner and covariates the common diagnostics were not predicted well enough for the rule to beat a learner trained on the classes. The hybrid keeps an advantage the direct route lacks: its errors can be traced to a diagnostic [@jafari2012].

## 4.4 Limitations

*Measured attributes, not map accuracy.* Every scenario of the key uses each pedon's own measurements. Its accuracies show what the key does when these attributes are known without map error. They are not upper bounds for a key fed by maps: map error, other depths or another support could move agreement with the historical labels either way. The KSSL is not a probability sample. Neither the key accuracies nor the cross-validated accuracies of the hybrid test estimate the accuracy of a map [@wadoux2021; @debruin2022]. The whole-MLRA and regional folds test transfer to unsampled areas, not map quality. The MLRA bootstrap widens the intervals to account for clustering, but cannot correct for where pedons were sampled. The results concern the conterminous United States, the KSSL and Soil Taxonomy; other sampling programmes, data densities and classification systems may behave differently.

*Circularity with the labels.* The key does not read the labels it is scored against: with the recorded classification removed from 450 random pedons before keying, scenario H gave the same order and great group for all of them. The inputs are another matter. Horizon designations and NASIS diagnostic features are the describer's interpretations, made with a classification in mind. The morphology that the key reads and the class it is scored against were often recorded at the same visit. Scenario H reads the NASIS diagnostic features. The targets of the hybrid and its 81.8 % reference come from them, and its low-base-saturation target from the key run in H. Switching their lookup off lowered H by 3.7 points, to 56.3 %, and removed all its Andisols; switching it on raised Z12 by 1.4 points. Up to 3.7 points of H, and its Andisols, therefore rest on the describer's diagnostic features; Z12 matched H overall only because two differences cancel. The designations, which Z12 also reads, remain interpretive.

*Missing data.* A pedologist records what the classification at hand needs, so attributes are not missing at random. Part of what the error anatomy and scenario S attribute to missing data therefore reflects recording practice as well as the needs of the key. Laboratory methods also changed over the decades the KSSL spans.

*The implementation.* soilKey is developed by the author [@soilkey] and has not been validated independently on classified pedons beyond its own documentation and this work. Any error in its code counts as an error of the key. Its documentation reports development on 865 KSSL pedons and a check on 2,638, taken from the start of the database; their identifiers were not stored. Removing the first 2,638, 5,276 or 10,000 pedons of the panel in database order raised the accuracy of H to 60.5, 61.6 and 63.1 %, so the pedons the package was developed on do not inflate it.
- **Glossic correction.** One such error was found and corrected during this work. It changed great groups but no order.
- **Attributes treated as absent.** The Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, which is the case in 26,014 pedons. Read as undecided instead, it would change the order of 4 pedons in H, all to their recorded Vertisols, and would move up to 505 pedons of S from failed to undecided, so the share stopped by missing data in S is a lower bound. Other criteria may be handled the same way; we did not check them all.
- **Attributes not read.** The loader does not read consistence or effervescence in B to H, so H does not hold every NASIS attribute.
- **Unexplained assignments.** Some assignments in H are unexplained: 76 Oxisols with none in the reference set, 1,613 Mollisols keyed as Alfisols, and 737 Ultisols that failed their own criteria. Each may be an implementation error, a label error or a gap in the data. For the Mollisols keyed as Alfisols, the record is coherent: where NASIS diagnostic features exist, 89 % record a mollic epipedon, which the key did not accept from the measured colour, thickness or base saturation. These pedons therefore point to the thresholds of the key, as read on the measured data, or to the implementation, rather than to the label. The categories of error in Fig. 4 come from the trace of the key, not from a pedological audit; the comparison with a second expert classification (Sect. 3.6) bounds the share of disagreement that lies in the labels, but does not assign each pedon.
- **Scenario S.** It holds 13 of the 20 properties SOLUS maps. It omits the five sand fractions, which the key does not read, and the depths to bedrock and to a restriction. Cutting the pedons at 150 cm, the deepest SOLUS depth, adding the R and Cr contacts that stand for those two depths, or giving the values at the SOLUS point depths changed accuracy by at most 0.03 points (Sect. 3.3).

*Climate regimes.* The PRISM normals are for 1991–2020, while many pedons were classified decades earlier. The thresholds of the rules were fixed, not calibrated. Neither the rules nor the Newhall model give the aquic regime.

*The hybrid test.* It uses the 12,660 pedons with recorded NASIS diagnostic features and reliable coordinates, a subset of those in the key analysis on which the key did better (65.7 % in H, against 54.8 % for the other pedons; 66.3 against 53.3 % with both weighted to the same order shares). It used one learner without tuning or class weighting, and three orders have fewer than 310 pedons. The number of trees and draws was reduced after one smoke-test fold had been seen. The design was fixed before the full run, but its two amendments were not blind, so all three runs are reported. The skill of the predicted diagnostics was analysed after the results.

*Coordinates.* 1,190 KSSL pedons share two points in Columbia, Missouri, although they carry many different MLRAs. The points lie at the street address of the USDA office building that houses the NRCS Missouri State Office [@nrcs_mo_office], so they probably stand for unknown locations. The data standard of the database warns only that some older records carry the coordinates of a county or survey-section centroid [@ncss_scd_standard2025]; we found this office coordinate described neither there nor in the literature. Location error in legacy profiles is common and costly [@grimm2010; @samuelrosa2020; @lagacherie2024; @shi2024]. Leaving out these and 13 other pedons with impossible coordinates changed the key results by at most 1.4 points. The hybrid test excluded them, because their covariates would have been those of Columbia. Users of KSSL coordinates should screen for them.

*Inference.* The intervals are not adjusted for multiplicity. The main conclusions rest on intervals well away from zero. Several secondary statements rest on intervals close to zero, and the age subsets have no intervals at all:
- the widening of the log-loss gap from whole MLRAs to regions, and the narrowing of the accuracy gap from random folds to regions;
- the regional loss of the independent hybrid, and that of the chain with the unofficial covariates;
- the accuracy loss of the hybrid with the version 5.2 polygons;
- the loss from clay films.

## 4.5 Implications

The attributes that national property products lack are mostly those the key reads first: morphology, the horizon sequence and base saturation. Producing more of the same properties, or the same properties with less error, would not supply what the key reads first. The next generation of maps would need to hold those attributes, or to predict the diagnostics with far more skill than the covariates of this study gave.

For producers of property maps, the ablation sets an order of priority. Munsell colour cost most when removed, then the horizon designations, then structure. Removing the NH4OAc base saturation cost 1.2 points while the base saturation by sum of cations remained available; we did not test a map that holds only one of them. The Keys name the method for each criterion, the sum of cations for the Ultisols among them, so a map would need base saturation by the methods those criteria name. Colour is a value at a depth, like the properties already mapped, so it fits the GlobalSoilMap specification more easily than the other two. The horizon sequence and structure describe the profile rather than a value at a fixed depth, and would need another kind of product.

For the hybrid route, the skill of the predicted diagnostics, analysed after the results, points to the common diagnostics, the argillic-type and Inceptisol-type horizons, rather than to the rule. A hybrid map seems worth building only where these can be predicted with clearly more skill than their prevalence gives.

Until then, two uses of a computable key are realistic:
- on profiles, as a check of recorded classes;
- as a guide to what field and laboratory programmes should record, so that their data can be classified again as the Keys change.

The trace of each decision supports both:
- for an undecided order, it names the attributes that were missing;
- for a failed or pre-empted one, it names the test that went wrong.

# 5 Conclusions

We ran the Keys to Soil Taxonomy, through soilKey, on 26,726 KSSL pedons of the conterminous United States under nested scenarios of what the key may read. Three conclusions follow.

1. **On measured data the key is limited by missing attributes.** With the laboratory data, the NASIS data that soilKey reads and soil climate regimes from PRISM, it placed 60.0 % of pedons in their recorded order and 23.7 % of those with a recorded great group in it. Two expert classifications of the same pedon agreed on the order for 86 to 87 % of pedons, and the key sided more often with the later one, so part of the remaining disagreement lies in the labels. The attribute most often missing was base saturation. The groups whose removal cost most were:
   - Munsell colour, 15.5 points (the NH4OAc base saturation alone cost 1.2, probably because the base saturation by sum of cations could stand in for it);
   - the horizon designations, 11.9;
   - structure, 9.9.

   Clay films cost 0.3 points once the designations were present, and 16.5 without them. Of the 60.0 %, 3.7 points came from the diagnostic features recorded by the describer.

2. **Thirteen properties of the kind national maps hold do not let the key run, even without prediction error.** With only these properties, measured in the pedon, accuracy was 9.9 %, below the 27.6 % of the majority class. For 82 % of pedons the recorded order could not be decided, and 99.6 % of those lacked an attribute that SOLUS does not map at all. For a key to run, maps would need to hold base saturation, colour, structure and some record of the horizon sequence. Climate can supply the regimes at order level at a small cost (1.3 points), but less well below it.

3. **Predicting the diagnostics and applying a rule did not beat predicting the order directly.** With ten folds of whole MLRAs, the hybrid placed 52.4 % of pedons against 55.5 % for the direct model (−3.1 points, −5.0 to −1.5). With exact probabilities the accuracy gap fell to 1.5 points and was no longer clear, but log loss favoured the direct model under every validation, and the hybrid did not win under any. The gap narrowed from random to whole-MLRA validation but not further. The most frequent diagnostics were predicted with little skill from 1 km covariates. This was one simplified rule, one learner and one set of covariates, so the route remains open, but it needs better predicted diagnostics before a key can add value to class maps.

The decision trace of a computable key turns each misclassification into a missing attribute or a failed test. That makes the key useful now as a check of recorded classes, and as a guide to what soil surveys should record so that their data can be classified again as the Keys change.

# Code and data availability

The data are public. The KSSL characterization database was used in its GeoPackage release of 13 January 2023 [@kssl_database] and the NASIS morphology in its snapshot of 14 September 2021 [@nasis_morph]. The soil climate regimes were derived from the PRISM 1991–2020 normals [@prism_normals]. The MLRA boundaries [@usdanrcs2022mlra] and the covariate layers of Sect. 2.8 are the published versions cited there. soilKey is on CRAN [@soilkey]. The scripts, the source of soilKey 0.9.450 as used (with and without the glossic correction), the design document of the direct-against-hybrid test with its amendments, the derived tables and covariates, the PRISM normals, the per-pedon results and key traces of every scenario, and the tables and figures of this article are archived on Zenodo [@rodrigues2026archive, https://doi.org/10.5281/zenodo.24795417]; the same material is kept on GitHub (https://github.com/HugoMachadoRodrigues/soil-taxonomy-key-mapping). The code is under the MIT licence and the data and results under CC BY 4.0. The archive's README shows which script produces each table and figure, and how to key the pedons again from the two source databases. Because the online versions of these databases change, the copies used here are deposited unchanged in a companion record under CC0 [@soilsurveystaff2026frozen, https://doi.org/10.5281/zenodo.24771355].

# Author contributions

HR conceived and designed the study, curated the data, wrote the software (including soilKey), carried out the analyses, made the figures and wrote the manuscript.

# Competing interests

The author develops the R package soilKey used in this study and declares no other competing interests.

# Acknowledgements

The author thanks the soil scientists of the USDA-NRCS National Cooperative Soil Survey, who described and sampled the pedons, and the staff of the Kellogg Soil Survey Laboratory, who analysed them and keep the characterization database public. The PRISM Group at Oregon State University provided the climate normals.

# Financial support

This research received no external funding.

# References

::: {#refs}
:::
