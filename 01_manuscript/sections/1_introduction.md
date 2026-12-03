# 1 Introduction

Citations are keys of `../references/references.bib`.

Soil classes summarise how a soil formed and how it behaves, and soil surveys and land evaluation are organised around them. In Soil Taxonomy a class is not chosen freely. It follows from a key: a fixed sequence of tests on diagnostic horizons, properties and soil climate regimes, applied in order until one passes [soilsurveystaff2022keys]. The key is explicit enough to be run by a computer, and its result can be traced to the attributes that decided it.

Digital maps of soil classes are nevertheless made in a different way. A learner is trained to predict the recorded class of sampled profiles from environmental covariates, and the key plays no part. For great groups across the conterminous United States, random forest and gradient boosting reached 60 % out-of-bag accuracy, but 24 to 58 % on independent validation sets [ramcharan2018]. Global maps of USDA suborders and WRB groups are made the same way [hengl2017]. Regional studies have compared learners and sampling designs [brungard2015; heung2016] and other routes from data to classes [kempen2009; odgers2014; chaney2016]. Maps of this kind reproduce the classes in the training data. They cannot say which attribute of a soil makes it belong to its class, and they do not follow changes in the Keys unless the training labels are redone.

Over the same years, soil mapping moved from classes to properties. Following the GlobalSoilMap specification [arrouays2014; chen2022], national and global products now hold texture, chemistry, organic carbon and depth on regular grids at fixed depths:
- in the United States, SOLUS maps 20 properties at 100 m [nauman2024];
- POLARIS derives properties from soil series maps [chaney2019];
- SoilGrids 2.0 maps them worldwide [poggio2021].

If a key could run on such maps, classes would follow from the properties, consistently across a country, and could be derived again when the Keys change. But a key reads more than the properties these products hold: colour, structure, clay films, horizon designations and soil climate regimes. Lagacherie calls the gap between what is mapped and what users need the "relevance challenge" [lagacherie2025]. How large that gap is for a taxonomic key has not been measured.

Computable keys have existed for decades:
- Soil Taxonomy was coded as an expert system for four orders [galbraith1998a; galbraith1998b];
- automated identification has been compared across national systems [albrecht2006];
- algorithms have named soils in a proposed universal taxonomy and compared USDA and Australian classes [hughes2017; hughes2018; hughes2018b];
- software provides the profile tools and the class hierarchy [beaudette2013; soiltaxonomy].

Checks against expert classes, however, have been small or have reported accuracy only:
- an expert-weighted approximation of the Keys placed 64 % of 36 NCSS pedons in their order [mallah2022];
- a rule set for Aridisols and Entisols reached 94 % on 309 Iraqi pedons [sabti2026];
- the documentation of soilKey, the package used here, reports accuracy at each level of Soil Taxonomy on 2,638 KSSL pedons with NASIS morphology, for an earlier version developed on 865 of them [soilkey].

None of these says which attributes limit the key, why each pedon fails, or whether the key could run on mapped inputs.

The closest work to ours assigned African profiles to WRB reference soil groups from GlobalSoilMap properties alone, by nearest centroid or random forest rather than by a key, and traced its main confusions to missing base saturation, structure and clay-illuviation data [lang2016]. The e-SOTER method mapped WRB diagnostics in Central Europe and combined them with a simplified tree, without reporting the accuracy of the groups [dobos2019]. A structured search of Scopus and the Web of Science (Sect. 2.10) found no study that ran a full taxonomic key on measured pedons at national scale to ask which inputs limit it.

A second route to class maps would keep the key and map its inputs: predict the diagnostic horizons and properties from covariates, then apply the rules. Diagnostic horizons have been mapped in a few areas [liess2012; zhi2018; piccini2019; ryland2020]. Where this indirect route has been compared with direct prediction of the class, the direct route was as accurate or more:
- for great groups on 126 Iranian profiles [jafari2012];
- for texture classes in Canada, China and Iran [saurette2022; liu2025; mirzaei2024].

These comparisons were local, and those whose validation we could check used random or leave-one-out splits. Yet the main argument for the indirect route concerns extrapolation. A rule does not depend on where a soil lies, while the relation between covariates and class does, so a rule fed by predicted diagnostics might transfer better to areas without training data. Pedologically grounded models have transferred between continents in this spirit [angelini2020]. Against this, a key applies many thresholds in sequence, and thresholds amplify the errors of predicted inputs [angelini2023]. Which effect wins can only be seen under validation that leaves out whole regions, because random cross-validation overstates accuracy when data are clustered [ploton2020; roberts2017; meyer2021].

We used 26,726 pedons of the US soil characterization database, linked to their field descriptions, and the R package soilKey [soilkey], which runs the Keys to Soil Taxonomy and records why each order passed, failed or could not be decided. We keyed every pedon under nested scenarios of what the key may read, from laboratory data alone to all recorded attributes, and from the properties SOLUS maps to everything the key reads. We asked four questions:
1. How far does the key go on measured data, and what limits it?
2. How far does it go with only a selection of the properties that a national map holds, as measured in the pedon?
3. How much is each missing group of attributes worth?
4. Does predicting the diagnostics from covariates and applying a rule give better order maps than predicting the order directly, in particular in regions left out of training?

The first three questions are answered on each pedon's own measurements. They show what the key does when these attributes are known without map error, not how accurate a map would be. The fourth was tested under random, whole-MLRA and regional cross-validation, with a design fixed before the full run and two reported amendments.
