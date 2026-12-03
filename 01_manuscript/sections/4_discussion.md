# 4 Discussion

Citations are keys of `../references/references.bib`.

## 4.1 What limits the key: morphology and base saturation

Run by soilKey on each pedon's own measurements, the Keys to Soil Taxonomy placed six in ten pedons in their recorded order, and one in four in its great group (scenario H). Two earlier checks against expert classes worked at much smaller scale:
- an expert-weighted approximation of the Keys placed 64 % of 36 NCSS pedons [mallah2022];
- a rule set for two orders reached 94 % on 309 Iraqi pedons [sabti2026].

Our test applies the key, down to great group, to 26,726 pedons across the conterminous United States, and it records why each pedon was misclassified.

What stops the key most often is the absence of an attribute rather than a wrong decision. Undecided recorded orders were the most frequent category of the trace, 48 % of the disagreements in H, though not a majority. Two kinds of attribute matter most:
- **Morphology**, as recorded in the field: structure, colour and the horizon designations. Morphology raised accuracy by about 20 points over the laboratory data alone, which were not clearly better than the majority class.
- **Base saturation**, a laboratory measurement but one that national products do not map. It was the attribute most often missing.

The ablation measures each group against everything else in Z12:
- Munsell colour cost the most (Mollisols and Spodosols could no longer be recognised); the NH4OAc base saturation alone cost little, probably because the base saturation by sum of cations, which Z12 also reads, could stand in for it (we did not remove both);
- the designations came next (Aridisols and Spodosols disappeared);
- structure followed (Inceptisols collapsed).

Slickensides and the oxalate and andic laboratory group matter for few pedons, but without that group Vertisols and Andisols could not be reached at all.

The comparison with Láng et al. needs care, because they worked in WRB with GlobalSoilMap properties and no designations [lang2016]. They traced the confusions among African reference soil groups to missing base saturation, structure and clay-illuviation data, and named CaCO3, coatings and mottles as further gaps. Our ablation agrees on base saturation and structure, and calcium carbonate was the second attribute most often missing in H. In a setting like theirs, without designations, clay films were worth 17 points in our ladder, which also agrees. Only once the designations were present did removing the films cost almost nothing (0.3 points); without the designations they were worth 16.5 points, and removing both cost 28.4. The key reads the argillic horizon from either. The value of an attribute thus depends on what else is recorded, which a list of desirable properties cannot show.

The reference classes are expert judgements made over decades and under several editions of Soil Taxonomy, not an independent truth. In pedons classified since 2014, the key matched 64 % of orders and 30 % of great groups. Among pedons classified since 1999, recall rose for some orders (Spodosols, Mollisols, Andisols, Histosols) and fell for others (Ultisols, Alfisols). These are point estimates on subsets that differ in order mix and region, and the key was not rerun under each period's edition. They suggest, but do not show, that part of the disagreement lies in the labels. Two expert classifications of the same pedon give firmer evidence. The classification as correlated and that of the laboratory agreed with the classification as sampled for only 86 to 87 % of orders, and where they disagreed, the key sided with the later classification more than twice as often as with the reference. A key that reproduced every recorded order would thus not be the right target: about one order in eight is open to revision by a second expert, and the key agrees more with the revised class. Learners trained on recorded classes, such as the great-group models of Ramcharan et al. [ramcharan2018], can absorb those labels' conventions. That may favour them over a key, and it applies to our direct model in Sect. 4.3 as well.

## 4.2 What a map would need to hold for the key to run

Thirteen properties of the kind SOLUS maps [nauman2024], measured in each pedon, did not let the key decide: accuracy was below the majority class and kappa near zero. This is a statement about these attributes, not an evaluation of the SOLUS product, whose predictions at fixed depths have their own error and support. Nearly every pedon the key could not decide lacked at least one attribute that SOLUS does not map at all, so completing the mapped properties alone would not have supplied what these pedons lacked; what it would do to agreement was not tested. The direction of other changes cannot be assumed: scored against historical labels, a rule of thresholds can gain or lose agreement when missing data, depth or support change, because each change can open or close a different branch of the key. This is not a weakness of SOLUS. It follows the GlobalSoilMap specification of properties at fixed depths [arrouays2014; chen2022], as do POLARIS [chaney2019] and SoilGrids 2.0 [poggio2021], and that specification holds neither morphology nor base saturation. Lagacherie notes that many properties users need are still not mapped [lagacherie2025]. For a taxonomic key, these are, in order of their cost when removed:
- Munsell colour, and base saturation by the method each criterion of the Keys names (by sum of cations for the Ultisols, for example);
- a record of the horizon sequence, which the key reads through the designations;
- structure.

Some gaps are cheap to fill. Estimating the dry Munsell value from the moist one by a fixed rule gave as much accuracy as the whole group of slickensides, oxalate extracts and pH 8.2 chemistry (2.4 against 2.3 points). The designations are harder: they stand for the sequence of genetic horizons, which no property map holds. SSURGO records designations and depths for the horizons of each soil component, but per component of a map unit, not per grid cell, and those components already carry a recorded class. Bottom-up mapping of soil layers [odgers2011a; odgers2011b] is one route to mapping a sequence. Horizons can also be recognised from spectra [viscarrarossel2011; weerasekara2024] or images [jiang2021], but only where a profile is observed. Diagnostic horizons have been mapped locally or regionally [liess2012; zhi2018; ryland2020; dobos2019]. Structure has been mapped from covariates only as a class of surface structure, with random forests over large catchments of northern Australia in agency products [thomas2018structure], and within fields from ranked observations by indicator kriging [kerry2007]. A targeted search found no study that maps clay films from covariates (Sect. 2.10).

Climate approximates the recorded regimes at order level, but not below it. With fixed PRISM rules the key came 1.3 points short of the recorded regimes for orders, a small but clear gap. The rules recovered a smaller share of the regime gain at suborder and great-group level, where regimes name the classes. They also assigned Aridisols too often. A soil water balance such as the Newhall model [winzeler2013] may do better, but two limits remain:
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
- for great groups, the direct route had the higher purity on 126 Iranian profiles [jafari2012];
- for texture classes, where predicted fractions are only a loose analogue of predicted diagnostics, it was as accurate or better [saurette2022; liu2025; mirzaei2024]. The one exception was a distance-weighted accuracy that favoured the indirect route [saurette2022].

Our test adds national scale, whole-MLRA and regional validation, and a measured reference for the rule on recorded diagnostics. The closest regional precedent, e-SOTER, mapped WRB diagnostics and applied a simplified tree, but reported no accuracy for the resulting groups [dobos2019].

The skill of the predicted diagnostics, analysed after the results, is consistent with where the hybrid lost. The common argillic-type and Inceptisol-type horizons had little skill beyond their prevalence, and slickensides and organic materials none. The chain lost recall in the orders that the rule assigns through these diagnostics. In each joint draw the rule keys the predicted diagnostics in sequence, so an error in an early diagnostic changes every later decision. Threshold-based indices computed from separately predicted properties amplify their errors in the same way [angelini2023]. Modelling the dependence between diagnostics with a classifier chain [read2011] changed accuracy by less than a point. The gap left by the rule itself, 82 % on recorded diagnostics, shows that the rule could be improved too. Our results suggest that larger gains would come from better prediction of the common diagnostics, but we did not test this.

We expected the rule to extrapolate better, because it does not depend on where a pedon lies. Pedologically grounded models have transferred between continents in this spirit [angelini2020]. The test supported the expectation only in part. From random to whole-MLRA validation the gap between hybrid and direct narrowed in both accuracy and log loss. From whole MLRAs to regions it did not narrow in accuracy, and the log-loss gap widened. Balanced accuracy was higher for the chain with regions left out, but not clearly, and these intervals rest on ten units. The direct model lost 13 points of accuracy from random to whole-MLRA validation. This is a smaller version of the loss of skill under spatial validation reported for other mapping models [ploton2020]. With regions left out, several diagnostics had no skill over their prevalence. That is consistent with predicting outside the area of applicability of the models [meyer2021], which we did not compute.

The comparison has a narrow scope:
- a simplified order rule with eight targets, not the key;
- one random-forest learner, not tuned;
- about twenty covariates at 1 km, coarser than the 100 m of SOLUS [nauman2024], and no SOLUS properties, which were fitted to these pedons.

Finer covariates, property maps as inputs, joint prediction of several soil variables [angelini2017; nauman2026] or another learner might change the size of the gap. The result therefore does not show that the hybrid route cannot work. It shows that with this rule, learner and covariates the common diagnostics were not predicted well enough for the rule to beat a learner trained on the classes. The hybrid keeps an advantage the direct route lacks: its errors can be traced to a diagnostic [jafari2012].

## 4.4 Limitations

*Measured attributes, not map accuracy.* Every scenario of the key uses each pedon's own measurements. Its accuracies show what the key does when these attributes are known without map error. They are not upper bounds for a key fed by maps: map error, other depths or another support could move agreement with the historical labels either way. The KSSL is not a probability sample. Neither the key accuracies nor the cross-validated accuracies of the hybrid test estimate the accuracy of a map [wadoux2021; debruin2022]. The whole-MLRA and regional folds test transfer to unsampled areas, not map quality. The MLRA bootstrap widens the intervals to account for clustering, but cannot correct for where pedons were sampled. The results concern the conterminous United States, the KSSL and Soil Taxonomy; other sampling programmes, data densities and classification systems may behave differently.

*Circularity with the labels.* The key does not read the labels it is scored against: with the recorded classification removed from 450 random pedons before keying, scenario H gave the same order and great group for all of them. The inputs are another matter. Horizon designations and NASIS diagnostic features are the describer's interpretations, made with a classification in mind. The morphology that the key reads and the class it is scored against were often recorded at the same visit. Scenario H reads the NASIS diagnostic features. The targets of the hybrid and its 81.8 % reference come from them, and its low-base-saturation target from the key run in H. Switching their lookup off lowered H by 3.7 points, to 56.3 %, and removed all its Andisols; switching it on raised Z12 by 1.4 points. Up to 3.7 points of H, and its Andisols, therefore rest on the describer's diagnostic features; Z12 matched H overall only because two differences cancel. The designations, which Z12 also reads, remain interpretive.

*Missing data.* A pedologist records what the classification at hand needs, so attributes are not missing at random. Part of what the error anatomy and scenario S attribute to missing data therefore reflects recording practice as well as the needs of the key. Laboratory methods also changed over the decades the KSSL spans.

*The implementation.* soilKey is developed by the author [soilkey] and has not been validated independently on classified pedons beyond its own documentation and this work. Any error in its code counts as an error of the key. Its documentation reports development on 865 KSSL pedons and a check on 2,638, taken from the start of the database; their identifiers were not stored. Removing the first 2,638, 5,276 or 10,000 pedons of the panel in database order raised the accuracy of H to 60.5, 61.6 and 63.1 %, so the pedons the package was developed on do not inflate it.
- **Glossic correction.** One such error was found and corrected during this work. It changed great groups but no order.
- **Attributes treated as absent.** The Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, which is the case in 26,014 pedons. Read as undecided instead, it would change the order of 4 pedons in H, all to their recorded Vertisols, and would move up to 505 pedons of S from failed to undecided, so the share stopped by missing data in S is a lower bound. Other criteria may be handled the same way; we did not check them all.
- **Attributes not read.** The loader does not read consistence or effervescence in B to H, so H does not hold every NASIS attribute.
- **Unexplained assignments.** Some assignments in H are unexplained: 76 Oxisols with none in the reference set, 1,613 Mollisols keyed as Alfisols, and 737 Ultisols that failed their own criteria. Each may be an implementation error, a label error or a gap in the data. For the Mollisols keyed as Alfisols, the record is coherent: where NASIS diagnostic features exist, 89 % record a mollic epipedon, which the key did not accept from the measured colour, thickness or base saturation. These pedons therefore point to the thresholds of the key, as read on the measured data, or to the implementation, rather than to the label. The categories of error in Fig. 3 come from the trace of the key, not from a pedological audit; the comparison with a second expert classification (Sect. 3.6) bounds the share of disagreement that lies in the labels, but does not assign each pedon.
- **Scenario S.** It holds 13 of the 20 properties SOLUS maps. It omits the five sand fractions, which the key does not read, and the depths to bedrock and to a restriction. Cutting the pedons at 150 cm, the deepest SOLUS depth, adding the R and Cr contacts that stand for those two depths, or giving the values at the SOLUS point depths changed accuracy by at most 0.03 points (Sect. 3.3).

*Climate regimes.* The PRISM normals are for 1991–2020, while many pedons were classified decades earlier. The thresholds of the rules were fixed, not calibrated. Neither the rules nor the Newhall model give the aquic regime.

*The hybrid test.* It uses the 12,660 pedons with recorded NASIS diagnostic features and reliable coordinates, a subset of those in the key analysis on which the key did better (65.7 % in H, against 54.8 % for the other pedons; 66.3 against 53.3 % with both weighted to the same order shares). It used one learner without tuning or class weighting, and three orders have fewer than 310 pedons. The number of trees and draws was reduced after one smoke-test fold had been seen. The design was fixed before the full run, but its two amendments were not blind, so all three runs are reported. The skill of the predicted diagnostics was analysed after the results.

*Coordinates.* 1,190 KSSL pedons share two points in Columbia, Missouri, although they carry many different MLRAs. The points lie at the street address of the USDA office building that houses the NRCS Missouri State Office [nrcs_mo_office], so they probably stand for unknown locations. The data standard of the database warns only that some older records carry the coordinates of a county or survey-section centroid [ncss_scd_standard2025]; we found this office coordinate described neither there nor in the literature. Location error in legacy profiles is common and costly [grimm2010; samuelrosa2020; lagacherie2024; shi2024]. Leaving out these and 13 other pedons with impossible coordinates changed the key results by at most 1.4 points. The hybrid test excluded them, because their covariates would have been those of Columbia. Users of KSSL coordinates should screen for them.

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
