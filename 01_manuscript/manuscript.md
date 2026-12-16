---
title: "Can a taxonomic key be mapped? What soil maps lack to run Soil Taxonomy across the conterminous United States"
lang: en-US
---
# 1 Introduction

Soil classes summarize how a soil formed and how it behaves, and soil surveys and land evaluation are organized around them. In Soil Taxonomy a class is not chosen freely. It follows from a key: a fixed sequence of tests on diagnostic horizons, properties and soil climate regimes, applied in order until one passes [@soilsurveystaff2022keys]. The key is explicit enough to be run by a computer, and its result can be traced to the attributes that decided it.

Digital maps of soil classes are nevertheless made in a different way. A learner is trained to predict the recorded class of sampled profiles from environmental covariates, and the key plays no part. For great groups across the conterminous United States, random forest and gradient boosting reached 60% out-of-bag accuracy, but 24 to 58% on independent validation sets [@ramcharan2018]. Global maps of USDA suborders and WRB groups are made the same way [@hengl2017]. Regional studies have compared learners and sampling designs [@brungard2015; @heung2016] and other routes from data to classes [@kempen2009; @odgers2014; @chaney2016]. Maps of this kind reproduce the classes in the training data. They cannot say which attribute of a soil makes it belong to its class, and they do not follow changes in the Keys unless the training labels are redone.

Over the same years, soil mapping moved from classes to properties. Following the GlobalSoilMap specification [@arrouays2014; @chen2022], national and global products now hold texture, chemistry, organic carbon and depth on regular grids at fixed depths. In the United States, the Soil Landscapes of the United States (SOLUS) product maps 20 properties at 100 m [@nauman2024], and POLARIS derives properties from soil series maps [@chaney2019]; SoilGrids 2.0 maps them worldwide [@poggio2021].

If a key could run on such maps, classes would follow from the properties, consistently across a country, and could be derived again when the Keys change. But a key reads more than the properties these products hold: color, structure, clay films, horizon designations and soil climate regimes. Lagacherie calls the gap between what is mapped and what users need the "relevance challenge" [@lagacherie2025]. How large that gap is for a taxonomic key has not been measured.

Computable keys are not new. Soil Taxonomy was coded as an expert system for four orders in the 1990s [@galbraith1998a; @galbraith1998b], automated identification has been compared across national systems [@albrecht2006], and algorithms have named soils in a proposed universal taxonomy and set USDA classes beside Australian ones [@hughes2017; @hughes2018; @hughes2018b]. Open software now provides the profile tools and the class hierarchy that such work needs [@beaudette2013; @soiltaxonomy]. Tests against the classes that soil scientists recorded, however, have been small or have reported accuracy alone. An expert-weighted approximation of the Keys placed 64% of 36 pedons of the National Cooperative Soil Survey in their order [@mallah2022], and a rule set for Aridisols and Entisols reached 94% on 309 Iraqi pedons [@sabti2026]. The documentation of soilKey, the package used here, reports accuracy at each level of Soil Taxonomy on 2,638 pedons of the Kellogg Soil Survey Laboratory with their field descriptions, for an earlier version developed on 865 of them [@soilkey]. None of these studies says which attributes limit the key, why a given pedon fails, or whether the key could run on mapped inputs.

The closest work to ours assigned African profiles to WRB reference soil groups from GlobalSoilMap properties alone, by nearest centroid or random forest rather than by a key, and traced its main confusions to missing base saturation, structure and clay-illuviation data [@lang2016]. The e-SOTER method mapped WRB diagnostics in Central Europe and combined them with a simplified tree, without reporting the accuracy of the groups [@dobos2019]. A structured search of Scopus and the Web of Science (section 2.10) found no study that ran a full taxonomic key on measured pedons at national scale to ask which inputs limit it.

A second route to class maps would keep the key and map its inputs: predict the diagnostic horizons and properties from covariates, then apply the rules. Diagnostic horizons have been mapped in a few areas [@liess2012; @zhi2018; @piccini2019; @ryland2020]. Where this indirect route has been compared with direct prediction of the class, the direct route was as accurate or more, both for great groups on 126 Iranian profiles [@jafari2012] and for texture classes in Canada, China and Iran [@saurette2022; @liu2025; @mirzaei2024]. These comparisons were local, and those whose validation we could check used random or leave-one-out splits. Yet the main argument for the indirect route concerns extrapolation. A rule does not depend on where a soil lies, while the relation between covariates and class does, so a rule fed by predicted diagnostics might transfer better to areas without training data. Pedologically grounded models have transferred between continents in this spirit [@angelini2020]. Against this, a key applies many thresholds in sequence, and thresholds amplify the errors of predicted inputs [@angelini2023]. Which effect wins can only be seen under validation that leaves out whole regions, because random cross-validation overstates accuracy when data are clustered [@ploton2020; @roberts2017; @meyer2021].

We used 26,726 pedons of the US soil characterization database, linked to their field descriptions, and the R package soilKey [@soilkey], which runs the Keys to Soil Taxonomy and records why each order passed, failed or could not be decided. We keyed every pedon under nested scenarios of what the key may read, from laboratory data alone to all recorded attributes, and from the properties SOLUS maps to everything the key reads. We asked four questions. How far does the key go on measured data, and what limits it? How far does it go with only a selection of the properties that a national map holds, as measured in the pedon? How much is each missing group of attributes worth? And does predicting the diagnostics from covariates and then applying a rule give better order maps than predicting the order directly, in particular in regions left out of training?

The first three questions are answered on each pedon's own measurements. They show what the key does when these attributes are known without map error, not how accurate a map would be. The fourth was tested under random cross-validation, under cross-validation that leaves out whole major land resource areas (MLRAs) and under cross-validation by region, with a design fixed before the full run and two reported amendments.

# 2 Materials and methods

The study has two parts (Figure 1). In the first, the key was run on measured pedon data under scenarios that withhold groups of attributes or give them back (sections 2.1 to 2.7). In the second, maps of the order predicted directly were compared with maps made by predicting diagnostics and keying them (section 2.8).


![**Figure 1.** Study design. (a) Keying measured pedons under information scenarios and tracing each order test. (b) Direct prediction of the order against hybrid prediction through diagnostics and a first-match rule.](figures/study_design.png)

## 2.1 Pedons and reference classes

We used the National Cooperative Soil Survey (NCSS) soil characterization database of the Kellogg Soil Survey Laboratory (KSSL) in its GeoPackage release of 13 January 2023 [@kssl_database], linked by pedon identifier to a snapshot of the National Soil Information System (NASIS) morphology of 14 September 2021 [@nasis_morph]. Both were frozen copies, because the online versions change. We kept every pedon in the conterminous United States that had coordinates, a link to a NASIS pedon and a recorded soil order: $N = 26{,}726$ pedons (Figure 2).

The reference class $y_i$ of pedon $i$ is the classification of the sampled pedon recorded in the KSSL (order, suborder and great group), with its date. These classes were assigned by soil scientists over several decades and under several editions of Soil Taxonomy; they are the expert judgement against which the key is scored, not a truth independent of it. We return to their age, and to how far two experts agree, in section 2.7.


![**Figure 2.** Pedons per 60 km hexagon (log scale) used (a) to evaluate the key and (b) to compare direct and hybrid prediction. Pedons with impossible coordinates are not drawn.](figures/pedon_map.png)

## 2.2 The key

The pedons were classified with the R package soilKey [@soilkey], which implements the Keys to Soil Taxonomy, 13th edition [@soilsurveystaff2022keys; @soiltaxonomy], down to the great group. We used a fixed copy of version 0.9.450 with one correction from version 0.9.465 to the glossic horizon test, which acts only at the great group and below.

The key is a first-match procedure. Let $o_1, \dots, o_K$ be the $K = 12$ orders in the sequence of the Keys (Gelisols, Histosols, Spodosols, Andisols, Oxisols, Vertisols, Aridisols, Ultisols, Mollisols, Alfisols, Inceptisols and Entisols) and $\mathbf{x}_i$ the attributes of pedon $i$. For every order tested, soilKey records the outcome of its criteria, $\tau_k(\mathbf{x}_i) \in \{\textrm{P}, \textrm{F}, \textrm{U}\}$: passed, failed, or undecided because an attribute the criteria read was missing. The key assigns the first order that passes,

$$\hat{y}_i = o_{k^*_i}, \textrm{   } k^*_i = \textrm{min}\{k : \tau_k(\mathbf{x}_i) = \textrm{P}\}, \textrm{        (1)}$$

and the Entisols, the last order, take every pedon that reaches them, so $k^*_i$ always exists. An undecided test is thus treated like a failed one, and the key moves on. We kept the two outcomes apart, because they have different remedies: a failed test points to the data or to the key, an undecided one to a missing attribute. The package mostly returns U when data are missing, but not always. The Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, so a pedon without these records fails the test instead (sections 3.3 and 4.4).

## 2.3 Information scenarios

Let $\mathcal{A}$ be the set of attributes the key reads. A scenario $s$ is a subset $\mathcal{A}_s \subseteq \mathcal{A}$, and each pedon is keyed with the attributes outside it withheld:

$$x^{(s)}_{ia} = \begin{cases} x_{ia} & \text{if } a \in \mathcal{A}_s,\\ \text{missing} & \text{otherwise.} \end{cases} \textrm{        (2)}$$

Scenarios differ only in $\mathcal{A}_s$; the pedons, the key and its order of tests are the same (Figure 1a; Tables 1 and 2).

*What the key can do on measured data.* Scenario A gives the key the KSSL laboratory data only. Scenario B adds the NASIS morphology as the soilKey loader reads it: Munsell colors, structure, clay films, slickensides and the other horizon descriptions. The loader does not read consistence or effervescence, which enter only later, in the ladder (Z5 and Z6). Scenario C adds what the key infers from horizon designations, such as an illuvial horizon from a Bt. Scenarios D, E and F add the soil temperature regime, the moisture regime, or both, as read from the recorded classification; because they take the regime from the answer, they are optimistic (oracle scenarios). Scenarios G and H instead derive both regimes from climate (section 2.4), with potential evapotranspiration by Thornthwaite in G and by Hargreaves–Samani in H.

H is our best attainable scenario: the laboratory data, the NASIS data that the loader reads, and regimes from climate only. Like B to G, it keys each pedon as the soilKey loader builds it from the KSSL and NASIS tables. Where a criterion cannot be decided from the attributes, soilKey also lets a diagnostic feature recorded by the describer in NASIS, for example slickensides or an argillic horizon, pass it; it never turns a failed criterion into a passed one.

*What a selection of mapped properties allows.* Scenario S gives the key only properties of the kind that the national SOLUS maps provide [@nauman2024]: clay, silt, sand, organic carbon, pH in water, cation exchange capacity (CEC) at pH 7, effective CEC, calcium carbonate, gypsum, electrical conductivity, sodium adsorption ratio, bulk density and coarse fragments. These are 13 of the 20 SOLUS properties; the other seven are the five sand fractions, depth to bedrock and depth to a restriction. The key reads total sand only, not its fractions, so the five fractions would add nothing. S also has the climate regimes of H. The values are the pedon's own measurements in its observed horizons, including those below 150 cm, not map predictions. S therefore asks whether these attributes, known without prediction error, let the key decide. It is not a test of the SOLUS product, whose values are predictions at fixed depths, with their own error and support. Where a pedon lacked a measurement, S lacked it too.

Five variants bring S closer to what the product holds. T replaces the horizons by depth-weighted means over the intervals between the SOLUS depths $z_0, \dots, z_6 = 0, 5, 15, 30, 60, 100$ and 150 cm and from 150 to 200 cm,

$$\bar{x}_{[z_j, z_{j+1})} = \frac{\sum_h x_h \, \lvert [t_h, b_h) \cap [z_j, z_{j+1}) \rvert}{\sum_h \lvert [t_h, b_h) \cap [z_j, z_{j+1}) \rvert}, \textrm{        (3)}$$

where horizon $h$ extends from depth $t_h$ to $b_h$ and $\lvert\cdot\rvert$ is the length of the overlap. U adds the laboratory horizon designations to S. S150 cuts every horizon at 150 cm, the deepest SOLUS depth. S150c also gives the designations of root-limiting contacts (R and Cr layers) where they were observed, from which the key reads a lithic or paralithic contact; they stand for the depths to bedrock and to a restriction that SOLUS maps. T150p gives the values at the seven SOLUS depths, each to the layer around it (0–2.5, 2.5–10, 10–22.5, 22.5–45, 45–80, 80–125 and 125–150 cm).

*The ladder.* From S, scenarios V to Z12 give back, one group at a time, what the key reads and SOLUS does not map, so that the attribute sets are nested, $\mathcal{A}_\textrm{S} \subset \mathcal{A}_\textrm{V} \subset \dots \subset \mathcal{A}_\textrm{Z12}$, and the gain of each step is the paired difference $\Delta_s = \textrm{Acc}(s) - \textrm{Acc}(s-1)$ (section 2.7). V restores base saturation (BS) by ammonium acetate at pH 7 (NH4OAc) and the moist and dry Munsell color; W restores structure; X, clay films; and Y, exchangeable sodium and the horizon designations. Z adds slickensides, the coefficient of linear extensibility (COLE), oxalate-extractable Al, Fe and Si, and the bases, CEC and acidity at pH 8.2. Z2 to Z6 add, in turn, phosphate retention and volcanic glass; pH in NaF and field-moist bulk density; the 0.02–2 mm fraction; the NASIS rupture resistance; and the NASIS effervescence with the KSSL estimated organic carbon. Z12 contains every attribute that the key reads and that the KSSL or NASIS records, plus the following estimates.

Z7 uses the base saturation by sum of cations, $\textrm{BS}_\Sigma$, in place of the missing NH4OAc value, but only as a lower bound. The CEC by sum of cations, measured at pH 8.2, is usually larger than the CEC by NH4OAc at pH 7, so that $\textrm{BS}_\Sigma \le \textrm{BS}_{\textrm{NH}_4\textrm{OAc}}$, and

$$\widetilde{\textrm{BS}}_{\textrm{NH}_4\textrm{OAc}} = \begin{cases} \textrm{BS}_{\textrm{NH}_4\textrm{OAc}} & \text{if measured},\\ \textrm{BS}_\Sigma & \text{if } \textrm{BS}_{\textrm{NH}_4\textrm{OAc}} \text{ is missing and } \textrm{BS}_\Sigma \ge 50\%,\\ \text{missing} & \text{otherwise}, \end{cases} \textrm{        (4)}$$

which decides the 50% threshold of the Keys without asserting a value below it. Z8 to Z12 add estimates that a mapping program could supply cheaply, each applied only where the attribute is not recorded. The dry Munsell value $V_d$, chroma $C_d$ and hue $H_d$ are estimated from the moist ones (Z8 to Z10) by

$$\tilde{V}_d = \begin{cases} V_m + 2 & \text{if } V_m < 4,\\ V_m + 1 & \text{if } V_m \ge 4, \end{cases} \textrm{   } \tilde{C}_d = \textrm{max}(C_m, 1), \textrm{   } \tilde{H}_d = H_m. \textrm{        (5)}$$

Where laboratory particle size is missing, Z11 adds the NASIS field texture class and Z12 the NASIS field clay estimate.

Z12 and H differ in more than one way. Z12 builds each pedon from the harmonized horizon table of the panel, giving or withholding each attribute explicitly, while H keys the pedon as the soilKey loader builds it. Z12 also reads consistence, effervescence and the estimates of Z8 to Z12, and it does not read the NASIS diagnostic features. Z12 minus H is therefore a comparison of two configurations. To isolate the diagnostic features, two paired runs switch only their lookup, with the same attributes, pedons and climate: H without it (H_nodiag) and Z12 with it (Z12_diag).


Table: **Table 1.** Accuracy of the key on measured data in scenarios A to H (26,726 pedons). Brackets: 95% cluster-bootstrap intervals. κ: Cohen's kappa.

| Scenario | Attributes the key may read | Order (%) | Balanced accuracy (%) | κ | Suborder (%) | Great group (%) |
|-----------|-----------------------|------------:|----------:|----------------:|-----------:|------------:|
| A | KSSL laboratory data | 35.9 [30.3, 41.8] | 26.4 | 0.240 [0.189, 0.293] | 16.3 [12.0, 20.9] | 9.3 [6.4, 12.2] |
| B | A + NASIS morphology | 56.8 [53.0, 60.6] | 45.5 | 0.476 [0.435, 0.513] | 23.0 [18.1, 28.0] | 15.2 [11.0, 19.6] |
| C | B + diagnostic horizons inferred from designations | 56.5 [52.7, 60.5] | 45.3 | 0.472 [0.430, 0.509] | 23.0 [18.1, 27.9] | 15.2 [11.1, 19.5] |
| D | C + recorded temperature regime (oracle) | 56.8 [53.0, 60.7] | 45.8 | 0.475 [0.434, 0.512] | 24.5 [19.8, 29.3] | 16.3 [12.2, 20.6] |
| E | C + recorded moisture regime (oracle) | 61.0 [57.9, 64.3] | 51.8 | 0.531 [0.497, 0.564] | 41.9 [37.2, 47.0] | 28.3 [24.5, 32.8] |
| F | C + both recorded regimes (oracle) | 61.3 [58.2, 64.5] | 52.3 | 0.534 [0.501, 0.566] | 43.6 [39.2, 48.6] | 29.6 [25.9, 34.0] |
| G | C + both regimes from PRISM (Thornthwaite) | 58.5 [55.1, 62.0] | 48.4 | 0.498 [0.461, 0.532] | 34.6 [28.9, 41.1] | 22.9 [18.2, 28.4] |
| H | C + both regimes from PRISM (Hargreaves) | 60.0 [56.8, 63.2] | 51.6 | 0.520 [0.484, 0.552] | 35.8 [30.4, 41.8] | 23.7 [19.1, 28.8] |

Table: **Table 2.** Order accuracy along the attribute ladder, scenarios S to Z12 (26,726 pedons). Gain: paired difference from the previous scenario. Brackets: 95% cluster-bootstrap intervals.

| Scenario | Attributes added | Order (%) | Gain (points) | Balanced accuracy (%) | κ |
|-----------|-----------------------------------|------------:|------------:|----------:|----------------:|
| S | SOLUS properties + climate | 9.9 [8.1, 12.0] | – | 13.7 | 0.002 [−0.005, 0.012] |
| V | S + base saturation + color | 10.5 [8.7, 12.6] | 0.6 [0.1, 1.3] | 14.2 | 0.010 [0.001, 0.021] |
| W | V + structure | 26.7 [23.4, 30.2] | 16.2 [13.3, 19.3] | 20.7 | 0.151 [0.127, 0.176] |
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

Scenarios G and H, and every scenario from S onward, take the soil temperature and moisture regimes from the PRISM 1991–2020 monthly normals at 4 km [@prism_normals], with fixed rules that were not fitted to the recorded regimes. For each pedon, let $T_m$, $T^{\textrm{min}}_m$, $T^{\textrm{max}}_m$ and $P_m$ be the mean, minimum and maximum air temperature (°C) and the precipitation (mm) of month $m = 1, \dots, 12$, with $n_m$ days and mid-month day of year $J_m$, at latitude $\varphi$.

*Temperature regime.* The mean annual soil temperature is taken as the mean annual air temperature plus 1 °C, and the mean summer soil temperature is damped from the air temperature:

$$\textrm{MAAT} = \frac{1}{12} \sum_{m=1}^{12} T_m, \textrm{   } \textrm{MAST} = \textrm{MAAT} + 1, \textrm{   } \textrm{MSST} = \textrm{MAST} + 0.6 \, (\bar{T}_\textrm{JJA} - \textrm{MAAT}), \textrm{        (6)}$$

where $\bar{T}_\textrm{JJA}$ and $\bar{T}_\textrm{DJF}$ are the means of June to August and of December to February. The regime is gelic where $\textrm{MAST} < 0$ °C; cryic where $0 \le \textrm{MAST} < 8$ °C and $\textrm{MSST} < 15$ °C; frigid where $0 \le \textrm{MAST} < 8$ °C otherwise; mesic, thermic and hyperthermic where MAST lies in [8, 15), [15, 22) and [22, ∞) °C. The prefix iso- is added to frigid to hyperthermic where the damped seasonal amplitude $0.6 \, (\bar{T}_\textrm{JJA} - \bar{T}_\textrm{DJF})$ is below 6 °C.

*Potential evapotranspiration.* Both formulas need the solar declination $\delta_m$, the sunset hour angle $\omega_m$ and the day length $L_m$ (h) at mid-month [@allen1998]:

$$\delta_m = 0.409 \sin\!\left(\frac{2\pi J_m}{365} - 1.39\right), \textrm{   } \omega_m = \textrm{arccos}(-\tan\varphi \tan\delta_m), \textrm{   } L_m = \frac{24}{\pi}\,\omega_m. \textrm{        (7)}$$

The Thornthwaite estimate [@thornthwaite1948] is, with $T^+_m = \textrm{max}(T_m, 0)$,

$$\textrm{PET}^\textrm{Th}_m = 16 \left(\frac{10\,T^+_m}{I}\right)^{a} \frac{L_m}{12} \, \frac{n_m}{30}, \textrm{   } I = \sum_{m=1}^{12} \left(\frac{T^+_m}{5}\right)^{1.514}, \textrm{        (8)}$$

$$a = 6.75 \times 10^{-7} I^3 - 7.71 \times 10^{-5} I^2 + 1.792 \times 10^{-2} I + 0.49239, \textrm{        (9)}$$

in mm per month. The Hargreaves–Samani estimate [@hargreaves1985] uses the extraterrestrial radiation $R_{a,m}$ (MJ m⁻² d⁻¹) [@allen1998],

$$\textrm{PET}^\textrm{HS}_m = 0.0023 \times 0.408 \, R_{a,m} \, (T_m + 17.8) \sqrt{T^{\textrm{max}}_m - T^{\textrm{min}}_m} \; n_m, \textrm{        (10)}$$

$$R_{a,m} = \frac{24 \times 60}{\pi} \, G_{sc} \, d_{r,m} \left[\omega_m \sin\varphi \sin\delta_m + \cos\varphi \cos\delta_m \sin\omega_m\right], \textrm{   } d_{r,m} = 1 + 0.033 \cos\frac{2\pi J_m}{365}, \textrm{        (11)}$$

with the solar constant $G_{sc} = 0.0820$ MJ m⁻² min⁻¹ and the factor 0.408 converting MJ m⁻² to mm of evaporated water.

*Moisture regime.* The aridity index is the ratio of annual precipitation to potential evapotranspiration,

$$\textrm{AI} = \frac{\sum_m P_m}{\textrm{max}\left(\sum_m \textrm{PET}_m, 1\right)}, \textrm{        (12)}$$

with PET from Equation 8 in G and from Equation 10 in H and later. With $\bar{P}_\textrm{w}$ the mean monthly precipitation of November to March and $\bar{P}_\textrm{s}$ that of June to August, the regime is assigned by the first rule that holds:

$$\textrm{SMR} = \begin{cases} \text{aridic} & \text{if } \textrm{AI} < 0.35,\\ \text{xeric} & \text{if } \bar{P}_\textrm{w} \ge 3 \textrm{max}(\bar{P}_\textrm{s}, 1) \text{ and } \textrm{AI} < 1.2,\\ \text{ustic} & \text{if } \textrm{AI} < 0.85,\\ \text{perudic} & \text{if } P_m > \textrm{PET}_m \text{ for every } m,\\ \text{udic} & \text{otherwise.} \end{cases} \textrm{        (13)}$$

The aquic regime depends on saturation, cannot be derived from climate and was left blank. These rules simplify the soil water balance simulated by the Newhall model, which has been used for national regime maps [@winzeler2013; @wang2015]. We judge their cost by comparing H with F, which uses the recorded regimes (section 3.5).

## 2.5 Why a pedon is misclassified

For every pedon keyed to the wrong order, $\hat{y}_i \ne y_i = o_{r_i}$, Equation 1 places the error in exactly one of three categories, which record where the path of the key left the recorded order, not whether the record, the data or the key was wrong:

$$\text{error of } i \in \begin{cases} \text{another order passed first} & \text{if } k^*_i < r_i,\\ \text{recorded order failed} & \text{if } k^*_i > r_i \text{ and } \tau_{r_i}(\mathbf{x}_i) = \textrm{F},\\ \text{recorded order undecided} & \text{if } k^*_i > r_i \text{ and } \tau_{r_i}(\mathbf{x}_i) = \textrm{U}. \end{cases} \textrm{        (14)}$$

For undecided orders we counted, for each attribute $a$, the pedons whose missing $a$ blocked the decision, $n_a = \sum_i \mathbf{1}[a \in \mathcal{M}_{r_i}(\mathbf{x}_i)]$, where $\mathcal{M}_k(\mathbf{x})$ is the set of missing attributes that the trace lists for order $k$. A pedon can lack several attributes, so the $n_a$ overlap.

A key that met an undecided order could also stop there instead of moving on. We therefore counted, from the same traces, the pedons whose assigned order was reached with no earlier order left undecided,

$$c_i = \mathbf{1}\left[\tau_j(\mathbf{x}_i) \ne \textrm{U} \text{ for all } j < k^*_i\right], \textrm{        (15)}$$

the conclusive decisions, and the accuracy among them, $\sum_i c_i \mathbf{1}[\hat{y}_i = y_i] / \sum_i c_i$. Under a relaxed rule, undecided Gelisols and Oxisols, which hold 3 and no reference pedons, are left out of the condition in Equation 15.

## 2.6 Ablation

The ladder adds groups in one order, so the gain of a group depends on what came before it. To measure each group $g$ without that dependence, we removed it from Z12 on its own, keyed all pedons again and computed its loss

$$L_g = \textrm{Acc}(\textrm{Z12}) - \textrm{Acc}(\textrm{Z12}_{-g}). \textrm{        (16)}$$

Seven groups were removed in turn: NH4OAc base saturation and Munsell color, with their estimates; structure; clay films; exchangeable sodium and the exchangeable sodium percentage; the laboratory horizon designations; the attributes added in Z (slickensides, COLE, oxalate extracts and the chemistry at pH 8.2); and the dry color estimated from the moist one. Two pairs of groups whose roles overlap, the designations with the clay films and the Munsell color with the NH4OAc base saturation, were also removed together and one at a time, as $2 \times 2$ factorials on Z12, with the interaction

$$I_{gh} = L_g + L_h - L_{g \cup h} = \textrm{Acc}(\textrm{Z12}) - \textrm{Acc}(\textrm{Z12}_{-g}) - \textrm{Acc}(\textrm{Z12}_{-h}) + \textrm{Acc}(\textrm{Z12}_{-gh}). \textrm{        (17)}$$

$I_{gh} = 0$ when the two losses add up, and $I_{gh} < 0$ when removing both costs more than the sum of their separate losses, that is, when either group can stand in for the other. A pedon whose input a removal did not change keeps its Z12 result; on 60 pedons we checked that this gives the same result as a full run. Losses and interactions are computed on the same bootstrap resamples as the accuracies (section 2.7).

## 2.7 Accuracy and uncertainty

*Metrics.* Let $n_{jk}$ be the number of pedons recorded as order $j$ and keyed as order $k$, with row totals $n_{j\cdot}$, column totals $n_{\cdot k}$ and $N = \sum_{jk} n_{jk}$. We report the overall accuracy, the recall of each recorded order and the precision of each assigned order,

$$\textrm{Acc} = \frac{1}{N} \sum_j n_{jj}, \textrm{   } R_j = \frac{n_{jj}}{n_{j\cdot}}, \textrm{   } \Pi_k = \frac{n_{kk}}{n_{\cdot k}}, \textrm{        (18)}$$

the balanced accuracy, the mean recall over the $J$ orders present in the reference [@brodersen2010], and Cohen's kappa [@cohen1960],

$$\textrm{BA} = \frac{1}{J} \sum_{j : n_{j\cdot} > 0} R_j, \textrm{   } \kappa = \frac{p_o - p_e}{1 - p_e}, \textrm{   } p_o = \textrm{Acc}, \textrm{   } p_e = \frac{1}{N^2} \sum_j n_{j\cdot} \, n_{\cdot j}. \textrm{        (19)}$$

The no-information rate, $\textrm{max}_j n_{j\cdot}/N$, is the accuracy of always predicting the most frequent order (Mollisols, 27.6%). Suborder and great-group accuracies are computed over the pedons with a recorded class at that level, counting a pedon that the key did not place at that level as wrong. Recorded classes were not translated between editions of the Keys, and a pedon entered the panel if it had a recorded order.

*Cluster bootstrap.* The pedons are clustered in space, so binomial intervals, which treat the $N$ pedons as independent, are too narrow. Confidence intervals come from a percentile bootstrap that resamples whole major land resource areas (MLRAs) [@usdanrcs2022mlra] with replacement [@davison1997; @field2007]. Let MLRA $g = 1, \dots, G$ hold $n_g$ pedons, of which $a_g$ are correctly keyed. In resample $b$, the MLRAs are drawn $G$ times with replacement, so that MLRA $g$ enters $w_{gb}$ times, $(w_{1b}, \dots, w_{Gb}) \sim \textrm{Multinomial}(G; 1/G, \dots, 1/G)$, and

$$\textrm{Acc}^*_b = \frac{\sum_g w_{gb} \, a_g}{\sum_g w_{gb} \, n_g}, \textrm{   } b = 1, \dots, B. \textrm{        (20)}$$

Kappa and balanced accuracy are recomputed from the resampled confusion matrix $\mathbf{N}^*_b = \sum_g w_{gb} \mathbf{N}_g$, where $\mathbf{N}_g$ is the confusion matrix of MLRA $g$. The 95% interval is $[q_{0.025}, q_{0.975}]$ of the $B = 2{,}000$ replicates, with $G = 260$. Every scenario uses the same weights $w_{gb}$, so a difference between scenarios $s$ and $s'$ is paired, with replicates $\textrm{Acc}^*_b(s) - \textrm{Acc}^*_b(s')$; this holds for the ladder gains, the ablation losses (Equation 16) and the interactions (Equation 17). The 2,207 pedons with no recorded MLRA take that of the nearest pedon with one, by great-circle distance (median 9.9 km). Differences are computed from unrounded accuracies, so they can differ by 0.1 point from the difference of the rounded values. We call a difference clear when its interval excludes zero; the intervals are not adjusted for multiplicity.

*Robustness.* We checked the conclusions in four ways. For the spatial clustering, we dropped the 2,207 pedons without a recorded MLRA, and replaced the MLRAs by blocks of a 2° grid ($G = 253$). For the coordinates, we dropped 1,203 pedons whose coordinates cannot be right: 1,190 share two points 15 m apart in Columbia, Missouri, although they carry many different MLRAs, and 13 fall in Canada or offshore. For the agreement between experts, we used the two further classifications that the KSSL holds, the classification of the pedon as correlated and that by the Soil Survey Laboratory, available for 15,181 and 8,341 pedons of the panel. For these pedons we measured how often each agrees with the classification as sampled at order level, and scored the key of scenario H against each, with the same MLRA bootstrap; for the pedons recorded as Mollisols that H keyed as Alfisols, we checked whether NASIS records a mollic epipedon. Finally, for the age of the reference class, we scored the key again on the pedons classified since 1990, 1999 and 2014, the years in which the Andisol order, the second edition of Soil Taxonomy and the 12th edition of the Keys appeared; the key itself was not rerun.

## 2.8 Direct against hybrid prediction

The key cannot be mapped unless its inputs are, so we asked whether predicting the diagnostics and then applying a rule gives better order maps than predicting the order directly (Figure 1b). We expected the hybrid route to extrapolate better, because the rule holds everywhere while the relation between covariates and class does not [@angelini2020]. The design, including the primary metric and the rule for a win (Equation 26), was fixed in writing before the full run.

*Data.* We used the pedons with at least one NASIS diagnostic feature, a recorded MLRA, climate covariates and reliable coordinates: 12,660 pedons in 247 MLRAs. Gelisols were excluded (2 pedons). Seven binary diagnostics $d_1, \dots, d_7$ were derived from the NASIS diagnostic features: organic soil materials at least 40 cm thick, a spodic horizon, andic soil properties, slickensides, an argillic, kandic or natric horizon (argillic-type), a mollic epipedon, and any other diagnostic horizon or epipedon of the Inceptisol kind (Inceptisol-type). A diagnostic is coded 1 where the describer recorded it in NASIS and 0 otherwise. NASIS records the diagnostic features that are present, not those that are absent, so a 0 means that the feature was not recorded in a pedon with at least one recorded feature; this is why the panel is limited to such pedons. Organic soil materials count as present where the recorded sapric, hemic and fibric layers add up to at least 40 cm.

For the 6,777 pedons with an argillic-type horizon, an eighth target, low base saturation $d_8$, was taken from the key run in scenario H: 1 where H keyed the pedon as an Ultisol, whose test reads base saturation by sum of cations below 35% at the depth the Keys state, and 0 where H keyed it as an Alfisol or Mollisol. In the other 1,027 the key had stopped at another order and had not decided this test. They were left out of the training of this target, and count as 0 when the rule is applied to the recorded diagnostics. The target is thus an indicator derived from the key, and a 0 can also follow from how H treated undecided tests of earlier orders. Counting the 1,027 as 1 instead changes the order of 456 pedons under the rule and lowers its agreement with the recorded orders from 81.8 to 80.5%; the models are unaffected, because these pedons were not used to train this target.

*Covariates.* All covariates $\mathbf{z}$ are on a 1 km grid (EPSG:5070). Climate is described by the PRISM monthly normals of mean temperature and precipitation, the January and July minimum and maximum temperatures and the aridity index [@prism_normals]. Relief is described by elevation from GMTED2010 [@danielson2011] and by slope, terrain ruggedness, topographic position at 5 and 21 cells and local relief (the standard deviation of elevation in 11 cells) derived from it. Vegetation is the mean enhanced vegetation index of MODIS MOD13A3 for 2016–2020 [@didan2021mod13a3]; geology, the generalized lithology of the USGS State Geologic Map Compilation in 33 classes [@horton2017sgmc]; and land cover, the majority class of Annual NLCD 2021 in each cell [@usgs2024nlcd]. The SOLUS, SSURGO and STATSGO layers were not used, because they were fitted to, or drawn with, these pedons.

*The rule.* With $\alpha = 1$ where the climate rules of H give an aridic regime, the rule $\rho(\mathbf{d}, \alpha)$ assigns the first order whose condition holds, in this sequence: $d_1 = 1$, Histosols; $d_2 = 1$, Spodosols; $d_3 = 1$, Andisols; $d_4 = 1$, Vertisols; $\alpha = 1$, $d_6 = 0$ and $\textrm{max}(d_5, d_7) = 1$, Aridisols; $d_5 = d_8 = 1$, Ultisols; $d_6 = 1$, Mollisols; $d_5 = 1$, Alfisols; $d_7 = 1$, Inceptisols; and otherwise Entisols. Applied to the recorded diagnostics, the rule reproduces 81.8% of the recorded orders. This is an empirical reference for this rule with these targets, not a ceiling of the hybrid route: another rule, or other targets, could do better.

*Models.* All models are probability random forests [@breiman2001; @malley2012], fitted with ranger [@wright2017ranger] (150 trees, minimum node size 5). The direct model estimates the order probabilities $\hat{p}_D(c \mid \mathbf{z})$ from the covariates. The classifier-chain hybrid [@read2011] factorizes the joint distribution of the diagnostics as

$$p_C(\mathbf{d} \mid \mathbf{z}) = \left[\prod_{j=1}^{7} p(d_j \mid \mathbf{z}, d_1, \dots, d_{j-1})\right] p(d_8 \mid \mathbf{z}), \textrm{        (21)}$$

each factor a binary forest, while the independent hybrid uses $p_I(\mathbf{d} \mid \mathbf{z}) = \prod_{j=1}^{8} p(d_j \mid \mathbf{z})$. As planned, the order probabilities of a hybrid were estimated from $M = 25$ joint draws $\mathbf{d}^{(1)}, \dots, \mathbf{d}^{(M)}$ from $p(\mathbf{d} \mid \mathbf{z})$, keyed with the rule and smoothed with one pseudo-draw distributed as the training class frequencies $\pi_c$:

$$\hat{p}_H(c \mid \mathbf{z}) = \frac{\sum_{m=1}^{M} \mathbf{1}\left[\rho(\mathbf{d}^{(m)}, \alpha) = c\right] + \pi_c}{M + 1}. \textrm{        (22)}$$

*Scores.* Every model assigns the order of highest probability, $\hat{y}_i = \textrm{arg max}_c \hat{p}(c \mid \mathbf{z}_i)$, scored by accuracy (Equation 18), kappa and balanced accuracy (Equation 19). Its probabilities are scored by the log loss, a strictly proper scoring rule [@gneiting2007],

$$\textrm{LL} = -\frac{1}{N} \sum_{i=1}^{N} \log \tilde{p}(y_i \mid \mathbf{z}_i), \textrm{   } \tilde{p}(c \mid \mathbf{z}) = \frac{\textrm{max}\{\hat{p}(c \mid \mathbf{z}), 10^{-3}\}}{\sum_{c'} \textrm{max}\{\hat{p}(c' \mid \mathbf{z}), 10^{-3}\}}, \textrm{        (23)}$$

where the floor at $10^{-3}$ keeps a single confident error from dominating the mean.

*Validation.* Each model was validated with ten folds under three schemes [@roberts2017]: random folds, formed by assigning each distinct location (coordinates rounded to 0.001°) at random to one of ten folds, so that pedons at the same location stay together; folds formed by assigning whole MLRAs at random; and ten regions, the clusters of a $k$-means partition of the projected coordinates (Hartigan–Wong algorithm, 20 starts) [@hartigan1979], each left out in turn. Every pedon is predicted once under each scheme, by models that did not see its fold. The primary comparison is the chain hybrid minus the direct model under whole-MLRA validation,

$$\Delta_\textrm{Acc} = \textrm{Acc}_H - \textrm{Acc}_D, \textrm{   } \Delta_\textrm{LL} = \textrm{LL}_H - \textrm{LL}_D, \textrm{        (24)}$$

paired by pedon. Their 95% intervals come from the cluster bootstrap of Equation 20 applied to the per-MLRA sums of the paired differences,

$$\Delta^*_b = \frac{\sum_g w_{gb} \sum_{i \in g} \delta_i}{\sum_g w_{gb} \, n_g}, \textrm{        (25)}$$

with $\delta_i$ the hybrid-minus-direct difference in correctness or in log loss of pedon $i$ and $B = 2{,}000$, resampling the ten regions instead of the MLRAs for the regional scheme. With $[\ell, u]$ denoting an interval, the hybrid was to be declared better only if

$$\left(\ell_{\Delta \textrm{Acc}} > 0 \text{ and } \ell_{\Delta \textrm{LL}} \le 0\right) \quad \text{or} \quad \left(u_{\Delta \textrm{LL}} < 0 \text{ and } u_{\Delta \textrm{Acc}} \ge 0\right), \textrm{        (26)}$$

that is, if one metric was clearly in its favor and the other not clearly against it.

The design also fixed secondary outcomes: the regional scheme, kappa and balanced accuracy, and the hypothesis that the hybrid-minus-direct difference improves from random to whole-MLRA to regional validation. For kappa and balanced accuracy the intervals use the same units, with 1,000 resamples. The extrapolation hypothesis was tested as the difference between two schemes $s$ and $s'$ of the paired difference, $\Delta^{(s')} - \Delta^{(s)}$, with a bootstrap of whole MLRAs (2,000 resamples); a positive accuracy value, or a negative log-loss value, means that the gap narrowed. With only ten regions, the percentile intervals of the regional scheme are less reliable than those over 247 MLRAs. Before the full run, one smoke-test fold had been inspected, and the number of trees and draws was reduced for computing time.

*Checks of the design made after the results.* Two parts of the design were tested after the results were known. First, the 25 draws add simulation noise to the class probabilities of the hybrid, and with it to the log loss. We therefore refitted the same models on the same folds, with the same settings and seeds, and replaced the draws by the exact sum over the $2^8 = 256$ joint states of the eight targets,

$$p_H(c \mid \mathbf{z}) = \sum_{\mathbf{d} \in \{0,1\}^8} \mathbf{1}\left[\rho(\mathbf{d}, \alpha) = c\right] p(\mathbf{d} \mid \mathbf{z}), \textrm{        (27)}$$

with $p(\mathbf{d} \mid \mathbf{z})$ from the chain or under independence, and kept the smoothing toward the training class frequencies at the weight of one draw in 26, $\tilde{p}_H = (M p_H + \pi_c)/(M + 1)$ with $M = 25$. Second, the KSSL records MLRAs of earlier editions, and 46 of the 247 codes in the panel are not symbols of version 5.2. We overlaid the pedons on the version 5.2 polygons [@usdanrcs2022mlra] and repeated the whole-MLRA test, with the exact probabilities, using folds and bootstrap units made from the polygons.

*Skill of the predicted diagnostics.* To see where the hybrid route loses, we scored the binary forests of the independent hybrid on the held-out pedons of every fold, an analysis added after the results. For each diagnostic and fold, with predicted probabilities $\hat{p}_i$ and outcomes $d_i$, we computed the area under the receiver operating characteristic curve from the ranks $r_i$ of the $\hat{p}_i$ [@hanley1982],

$$\textrm{AUC} = \frac{\sum_{i : d_i = 1} r_i - n_1 (n_1 + 1)/2}{n_1 \, n_0}, \textrm{        (28)}$$

where $n_1$ and $n_0$ are the numbers of pedons with and without the diagnostic, with a 95% interval from the same cluster bootstrap (1,000 resamples), and the Brier skill score against the prevalence $\bar{d}$ in the training folds [@brier1950; @murphy1988],

$$\textrm{BSS} = 1 - \frac{\sum_i (\hat{p}_i - d_i)^2}{\sum_i (\bar{d} - d_i)^2}, \textrm{        (29)}$$

which is positive when the forest predicts better than the prevalence alone. The forests were refitted with the same rows, covariates, settings and seed as in the hybrid.

*Amendments.* Two amendments changed the data, but not the models, settings, seeds, metrics or win rule. They were not blind: the second run (v2) was made after the whole-MLRA result of the first (v1) was known, and the third (v3) after the results of v2. We therefore report all three runs. In v2 we removed 821 pedons at the shared Columbia coordinate, because their covariates belonged to Columbia and not to their sites; the folds kept their v1 assignment. In v3 the covariates of the earlier runs, which came from an unofficial 1 km stack, were replaced by the official layers listed above. The pedons and folds of v2 were kept, so that v3 and v2 are paired; the official layers leave 210 more pedons with complete covariates, and these were not added. v3 is the primary analysis, and v1 and v2 are sensitivity analyses.

## 2.9 Software

The analyses ran in R with soilKey 0.9.450 (the fixed copy with the glossic correction released in 0.9.465) [@soilkey], data.table, terra and sf for the data, ranger [@wright2017ranger] for the random forests and ggplot2 for the figures. The pedons were keyed in nine chunks of about 3,000. Before the glossic correction and before scenarios Z2 to Z12 were added, the panel was rebuilt and scenarios A to H and S to Z were keyed again with version 0.9.450. The order assigned to each pedon was the same in A and in S to Z, and differed for one pedon in B to H; the glossic correction later changed great groups but no order (section 3.6). MLRA boundaries in the figures are those of version 5.2 [@usdanrcs2022mlra]; the KSSL records MLRAs of earlier editions, which the bootstrap uses as recorded.

A large language model, Claude (Anthropic), was used in the research process to write and check the analysis code, to run the analyses under the author's direction, and to help search and screen the literature. Every analysis is scripted, and the author checked the code, the outputs and every cited source.

## 2.10 Literature search

To check the gap stated in the Introduction, we searched Scopus (TITLE-ABS-KEY) and the Web of Science Core Collection (TS) on 2 December 2026, with no limit on date or document type. Four queries were run. The first, ("soil taxonomy" OR "World Reference Base" OR "WRB" OR "soil classification" OR "taxonomic key") AND ("digital soil mapping" OR "soil property map\*" OR "SoilGrids" OR "SOLUS" OR "POLARIS" OR "GlobalSoilMap") AND ("diagnostic horizon\*" OR "diagnostic feature\*" OR "classification algorithm" OR "automated classification" OR "expert system" OR "key"), returned 44 records in Scopus and 27 in the Web of Science. The second, "diagnostic horizon\*" AND ("digital soil mapping" OR "machine learning" OR "random forest" OR "spatial prediction"), returned 12 in Scopus. The third, ("soil class\*" OR "great group\*" OR "reference soil group\*" OR "soil type\*" OR "soil order\*" OR "taxonomic class\*") AND (direct W/5 indirect) AND (predict\* OR map\*), returned 54 in Scopus. The fourth, ("soil taxonomy" OR "World Reference Base" OR "WRB") AND ("automat\* classif\*" OR "classification algorithm" OR "expert system" OR "computer program\*" OR "algorithm\*" OR "software") AND ("soil profile\*" OR pedon\*), returned 34 in Scopus and 22 in the Web of Science. Every Web of Science record was also in Scopus, so the second and third queries were run in Scopus only. A fifth search, for maps of structure or clay films, was run in the titles and abstracts of OpenAlex on the same day, because Scopus was then unavailable to us. It combined terms for spatial prediction ("digital soil mapping", "spatial prediction", "predictive mapping", "random forest", "machine learning", kriging, "remote sensing") with terms for clay films ("clay film", argillan, cutan, "clay coating", "clay skins", "clay illuviation"; 18 records) or for structure ("soil structure type", "structure grade", "structure type", "structural grade", pedality, "ped type", "ped size", "soil structure class"; 13 records), and "soil structure" with terms for digital soil mapping and environmental covariates (49 records).

We screened every record by title, and by abstract where the title could be relevant, for four kinds of study: a taxonomic key run on data, diagnostic horizons mapped from covariates, classes derived from mapped properties, and a comparison of direct and indirect prediction of classes. The relevant studies are those cited in the Introduction. None ran a full taxonomic key on measured pedons at national scale, measured what missing morphology costs a key, or compared direct and indirect prediction of classes under spatial validation at national scale.

# 3 Results

Accuracies are in percent and differences in percentage points. Intervals are 95% percentile intervals. In sections 3.1 to 3.6 they come from the bootstrap of whole MLRAs (section 2.7). In section 3.7 they come from whole MLRAs for the random and whole-MLRA schemes and from the ten regions for the regional scheme (section 2.8). Differences between scenarios are paired. We call a difference clear only when its interval excludes zero; the intervals are not adjusted for multiplicity. Contrasts not shown in the tables are given in the text with their intervals.

## 3.1 The key on measured data

Mollisols were the most frequent order: 27.6% of the 26,726 pedons (22.0 to 33.6), the no-information rate. With the laboratory data alone (scenario A), the key placed 35.9% of pedons in their recorded order (30.3 to 41.8; Table 1). This was not clearly better than the majority class (+8.3 points, −2.5 to 19.0).

The NASIS morphology raised accuracy by 20.9 points (B minus A, 17.9 to 24.2), to 56.8%. Inferring diagnostic horizons from the designations (C) lowered it by 0.24 points (0.12 to 0.35); Table 1 rounds the two accuracies to 56.8 and 56.5%.

The best attainable scenario, H, adds soil climate regimes derived from PRISM to C. It reached 60.0% at order level (56.8 to 63.2; Table 1, Figure 3), with kappa 0.52 (0.48 to 0.55) and balanced accuracy 51.6%. At lower levels it reached 35.8% for suborders (30.4 to 41.8) and 23.7% for great groups (19.1 to 28.8). With all recorded attributes and the recorded regimes (F), the key matched 61.3% of orders, 43.6% of suborders and 29.6% of great groups.

The suborder and great-group accuracies are over the 26,581 pedons with a recorded suborder and the 26,570 with a recorded great group. In A and B, 1,915 and 1,896 pedons were not placed at these levels and count as wrong. Of the recorded names, 3,198 suborders and 4,264 great groups (16.0%) are not taxa of the 13th edition, mostly former Borolls, Ochrepts, Orthids and Boralfs, so the key cannot match them. Among pedons whose recorded name is a 13th-edition taxon, H reached 40.7% at suborder level and 28.2% at great-group level.


![**Figure 3.** Order accuracy along the attribute ladder, from scenario S to Z12, and in H. Dark bars: accuracy; light bars: paired gain over the previous step. Bands: majority class and agreement between two expert classifications. Error bars: 95% cluster-bootstrap intervals.](figures/attribute_ladder.png)

## 3.2 Where the key goes wrong

In scenario H, 16,038 pedons (60.0%) were keyed to their recorded order (Figure 4). The other 10,688 split three ways. In 5,124 (19.2%) the recorded order could not be decided for want of data, and the key moved on; in 2,882 (10.8%) the recorded order was tested and failed; and in 2,682 (10.0%) an earlier order passed first. An undecided recorded order was thus the most frequent category of the trace: 19.2% of all pedons and 47.9% of the 10,688 disagreements, even with every laboratory and NASIS attribute available.

Moving on past an undecided order is what lets the key classify most pedons at all. Had it stopped at the first undecided order, it would have reached a conclusive decision for only 7.1% of pedons in H, with an accuracy of 71.6% among them, and for 0.7% in S. The first undecided order was most often the Andisols, then the Spodosols, whose tests need oxalate extracts, phosphate retention or volcanic glass that few pedons have. Letting undecided Gelisols and Oxisols pass changed the conclusive share by at most 0.3 points.

Figure 5 sets the order assigned by the key in H against the recorded order. Recall was highest for Alfisols, 78.6% (73.4 to 82.2), and between 57.7 and 68.7% for Entisols, Histosols, Aridisols, Inceptisols and Ultisols. It was 48.9% for Vertisols (41.0 to 57.3), 46.0% for Mollisols (41.5 to 50.6) and 41.0% for Andisols (24.0 to 50.7), and lowest for Spodosols, 32.2% (25.6 to 38.5). The 3 Gelisols were never recovered.

Precision, the share of pedons assigned to an order that belong to it by their recorded class, shows the other side of these errors (bottom row of Figure 5). It was high for Mollisols (87.8%), Spodosols (87.1%) and Histosols (90.4%): when the key reached these orders, it was usually right. It was low for the orders that collect errors. Alfisols reached 60.8%, and their 8,307 assigned pedons included 1,613 Mollisols and 793 Ultisols; Entisols reached 42.1% and Inceptisols 41.2%, the late orders that collect pedons whose earlier orders were undecided. Precision was 58.4% for Aridisols, as 790 of the 1,900 pedons assigned to them belonged to other orders. Oxisols, absent from the reference set, were assigned to 76 pedons.

In number, Mollisols were the most affected order. The Mollisol criteria could not be decided in 2,736 of the 7,368 Mollisols (37.1%), and base saturation was missing in 1,966 of these; they failed in a further 928. As a share, undecided cases were as common among Spodosols (497 of 1,197, 41.5%), which mostly lacked oxalate-extractable Al and Fe (464 of 497), and among Andisols (183 of 476, 38.4%), every one of which lacked phosphate retention and volcanic glass. Among Ultisols, 737 of 3,007 were tested and failed.

Among all 5,124 undecided pedons, the attributes most often missing were base saturation by NH4OAc (2,685 pedons), calcium carbonate (1,793), dry Munsell value (1,634) and organic carbon (1,452; Figure 6b). A pedon often lacked several of these at once, so the counts overlap and do not add up.


![**Figure 4.** Outcome of the key for the pedons of each recorded order in scenarios S, X, Z12 and H, by the categories of Equation 14. Error bars: 95% intervals of the recall.](figures/key_outcomes.png)

![**Figure 5.** Confusion matrix of scenario H: recorded order (rows) against keyed order (columns), with recall (right) and precision (bottom).](figures/confusion_H.png)

![**Figure 6.** The ten attributes most often missing among pedons whose recorded order was undecided, in (a) scenario S and (b) scenario H. Dark bars: not mapped by SOLUS; light bars: mapped by SOLUS but not measured in the pedon.](figures/missing_attributes.png)

## 3.3 The selected SOLUS properties rarely let the key decide

Scenario S gave the key 13 properties of the kind SOLUS maps, as the pedon's own measurements, plus the climate regimes of H, and is therefore free of prediction error. It placed 9.9% of pedons in their recorded order (8.1 to 12.0), 17.7 points below the majority class (−24.1 to −12.1), and its kappa of 0.002 (−0.005 to 0.012) was indistinguishable from chance.

The trace of the key shows that this low accuracy came from undecided tests rather than failed ones (Figure 4). In 21,945 pedons (82.1%) the recorded order was undecided; in a further 1,771 it failed, and in 360 an earlier order passed. Because orders that cannot be decided are skipped, most pedons ran through the key to its last orders, and 23,192 (86.8%) were keyed as Entisols. Of the 2,650 correct answers, 2,220 were Entisols, 252 Inceptisols and 172 Histosols. Recall was zero for Mollisols, Ultisols, Aridisols, Spodosols, Vertisols and Andisols, and 0.1% for Alfisols.

Every one of the attributes most often missing among the 21,945 undecided pedons is an attribute that SOLUS does not map (Figure 6a): base saturation (13,418 pedons), moist Munsell value and chroma (12,199), dry Munsell value (11,642), structure (11,124), rupture resistance (10,488) and clay films (9,630).

Scenario S kept the gaps in each pedon's own measurements, so a complete property map might seem to decide more. Most undecided pedons lacked more than that: 21,862 of the 21,945 (99.6%) lacked at least one attribute that SOLUS does not map, and only 83 (0.4%) lacked only attributes SOLUS maps or the climate regimes. This co-occurrence is what we observed. We did not test what completing the mapped properties would do, and a first-match key could then take another branch.

In S, 505 of the 507 Vertisols failed rather than stayed undecided. Without records of cracks or slickensides, soilKey reads the cracks criterion of the Vertisols as absent (section 2.2). Counted as undecided, they would raise the undecided share to at most 22,450 pedons (84.0%). The 82.1% is therefore a lower bound on the share of pedons for which missing data stopped the key.

Resampling the same values to the SOLUS depths (T) changed nothing: 9.9% (8.1 to 11.9); T minus S was −0.03 points (−0.11 to 0.03). Nor did holding S as the SOLUS product holds it. Cutting every horizon at 150 cm (S150) changed accuracy by 0.00 points (−0.03 to 0.02), adding the R and Cr contacts (S150c) by +0.02 (−0.01 to 0.06), and giving the values at the SOLUS point depths as layers (T150p) by +0.01 (−0.07 to 0.09). The undecided share stayed between 81.2 and 82.9%. Adding only the laboratory horizon designations to S (U) raised accuracy to 31.3% (26.6 to 35.9), a gain of 21.4 points (16.4 to 26.6).

## 3.4 What each attribute group is worth

Giving back, one group at a time, what SOLUS lacks raised order accuracy from 9.9% in S to 59.9% in Z12 (56.8 to 63.0), a gain of 50.0 points (46.1 to 54.1; Table 2, Figure 3). Three groups carried most of it: structure (W) added 16.2 points (13.3 to 19.3), clay films (X) 16.7 points (11.7 to 22.8), and exchangeable sodium with the horizon designations (Y) 10.7 points (8.7 to 12.6). Together they gave 43.5 points (Y minus V, 39.1 to 48.2). Structure and clay films cannot be ranked: the paired difference between their gains was 0.6 points (−6.8 to 8.5), and without the flagged pedons their order reverses (section 3.6).

The other steps were smaller. The first step, base saturation and color (V), added 0.6 points (0.1 to 1.3). Slickensides, COLE, oxalate extracts and pH 8.2 chemistry (Z) added 2.3 (1.3 to 3.5), and the further laboratory and NASIS attributes of Z2 to Z7 added 0.7 in total (0.3 to 1.1). The dry Munsell value estimated from the moist one (Z8) added 2.4 (1.5 to 3.3), and the remaining estimates, Z9 to Z12, added 0.5 (0.3 to 1.0).

Kappa rose from 0.002 in S to 0.52 in Z12. Overall, Z12 and H did not differ (−0.1 points, −0.7 to 0.4), but two differences cancel in this. Switching off the lookup of the NASIS diagnostic features in H (H_nodiag) lowered accuracy by 3.7 points (2.8 to 4.8), to 56.3%. Switching it on in Z12 (Z12_diag) raised accuracy by 1.4 points (1.0 to 1.8), to 61.2%. With the lookup the same in both, H fell short of Z12 by 3.6 points without it (2.6 to 4.7) and by 1.2 with it (0.8 to 1.8), which reflects the other differences between the two configurations (section 2.3). The lookup can act only on the 14,285 pedons with recorded diagnostic features. It changed the order of 1,489 pedons in H, 1,155 to their recorded order and 157 away from it, mostly in orders whose tests need rarely measured data. Without it, H found no Andisols (41.0% with it), and recall fell from 67.5 to 56.2% for Histosols, from 46.0 to 37.3% for Mollisols and from 32.2 to 26.3% for Spodosols.

Each group acted on particular orders (Figure 7). Mollisol recall rose from 0 in S to 41% with structure (W), stayed near 40% until Z7, and then rose to 48.1% in Z12 (43.6 to 52.7), most of that with the estimated dry value (Z8), which the mollic epipedon test reads. Alfisols rose from 0.1 to 77.0% and Ultisols from 0 to 57.7%. Vertisols, Aridisols, Spodosols and Andisols stayed at zero recall through X, and each appeared only when the attributes its test reads were given: Aridisols at Y (66%), with the designations; Vertisols only with slickensides (Z, 49%); and Andisols only with phosphate retention, volcanic glass and the other andic attributes of Z2 to Z4 (30%). Spodosols rose in steps, to 19% at Y, 26% with the oxalate extracts (Z) and 35% at Z8. Entisols and Inceptisols gave pedons up to other orders as those became reachable. Entisols fell from 88.9% in S to 49.3% in X and recovered to 67.6% in Z12, while Inceptisols rose from 8% in S to 77% with structure (W) and then fell to 60% in Z12.

The gain of a group depended on when it entered the ladder, and removing each group from Z12 on its own ranked the groups differently (Figure 8). Removing base saturation and color, with the estimated dry color, cost the most, 16.0 points (13.2 to 19.2), although the matching ladder steps (V and Z8) gave only 3.0. Without them, recall fell to zero for Mollisols (from 48.1%) and Spodosols (from 34.5%), and to 34.3% for Aridisols (from 67.9%). These are the orders whose tests read color and base saturation, through the mollic epipedon, the spodic horizon and the epipedon test of the Aridisols. In the ladder these attributes entered before structure and clay films, when the key had no diagnostic horizon that needed them. Removed apart (section 2.6), the color carried nearly all of the loss. Without the moist and dry Munsell color, the key lost 15.5 points (12.6 to 18.7) and again found no Mollisols or Spodosols. Without the NH4OAc base saturation, it lost 1.2 points (0.7 to 1.7), mostly in Ultisols (54.4%) and Mollisols (45.3%); the base saturation by sum of cations, which Z12 also reads, bounds the NH4OAc value from below where it is 50% or more, and the Ultisol test reads it directly. The two losses nearly add up: their interaction, 0.7 points (0.4 to 1.1), is small, although its interval excludes zero.

Removing the designations cost 11.9 points (9.8 to 14.2): Aridisols and Spodosols fell to zero, Alfisols to 60.3% and Ultisols to 41.3%. Removing structure cost 9.9 points (8.4 to 11.6), as Inceptisols fell from 60.3 to 10.8% and Mollisols to 29.5%. Removing the Z group cost 2.5 points (1.5 to 3.8), with Vertisols and Andisols falling to zero and Ultisols to 42.2%. The estimated dry color on its own cost 2.4 (1.5 to 3.3), mostly through Mollisols (38.7%), and exchangeable sodium 1.1 points (0.1 to 2.3), through Ultisols (42.1%).

Clay films cost only 0.3 points when removed (0.02 to 0.65), against a ladder gain of 16.7. Recall of Alfisols fell from 77.0 to 74.5% and of Ultisols from 57.7 to 56.5%: with the designations present, the key found Alfisols and Ultisols nearly as often without the films. Without the designations, removing the films cost 16.5 points (11.4 to 22.8), close to their gain on the ladder. Removing both cost 28.4 points (22.7 to 34.7), far more than the 12.3 points of the two removed one at a time (interaction −16.2, −22.5 to −11.1). Without either, the key found 3.7% of Alfisols and 6.4% of Ultisols, and keyed most of the rest as Inceptisols. It recognizes the argillic horizon from clay films or from a Bt designation, and either one suffices.

For the ablation, a pedon whose input a removal did not change kept its Z12 result. On 60 pedons this shortcut gave the same classes as a full run.


![**Figure 7.** Recall of each recorded order along the attribute ladder and in H.](figures/recall_ladder.png)

![**Figure 8.** Ablation from Z12. (a) Loss of order accuracy when each attribute group is removed (Equation 16; dots, 95% intervals) against its gain on the ladder (diamonds). (b) Change in recall by order.](figures/ablation.png)

## 3.5 Regimes from climate

Taking the soil climate regimes from PRISM added 3.5 points to C (H minus C, 1.8 to 5.5). This was 1.3 points short of the recorded regimes (H minus F, −2.4 to −0.6): a small difference, but not zero. The recorded regimes show where the gain lies (Table 1). The moisture regime alone (E) gave 4.5 points (3.0 to 6.4), and the temperature regime alone (D) 0.3 (0.1 to 0.5).

Potential evapotranspiration by Hargreaves–Samani beat Thornthwaite by 1.5 points (H minus G, 0.3 to 2.7). The Aridisols alone account for more than that. Their recall rose by 40.5 points (29.8 to 52.4), from 25% in G to 66% in H, worth about 2.6 points of overall accuracy, and losses elsewhere offset part of this gain; Alfisol recall, for example, fell from 82 to 79%.

Figure 9 compares the regimes given by the PRISM rules with those named in the recorded classification; pedons for which the rules give no regime, a gelic regime or an isohyperthermic regime are not drawn. The rules agreed with the recorded regime for 80.6% of the 18,441 pedons with a recorded moisture regime other than aquic, and for 75.6% of the 20,874 with a recorded temperature regime. Two confusions dominate. The rules made 2,726 of the 4,361 recorded frigid pedons cryic, and gave an aridic regime to 691 recorded ustic and 553 recorded xeric pedons. Of the 3,904 pedons with an aquic regime, which climate cannot give, the rules made 2,904 udic.

Climate also made the key assign Aridisols too often. In H, Aridisols passed before the recorded order in 761 pedons, against 206 with the recorded regimes (F). These 761 were Alfisols (246), Entisols (201), Mollisols (196) and Inceptisols (118). Recall of the true Aridisols was still 5.6 points lower than in F (−9.6 to −2.8).

Below the order, the regime matters more, because suborders and great groups are named by it. At suborder level H fell 7.7 points short of F (−9.9 to −5.8), although it gained 12.8 over C (9.3 to 16.1); at great-group level it fell 5.9 points short of F (−7.6 to −4.4) and gained 8.4 over C (5.9 to 10.7). The recorded regimes added 4.8 points over C at order level (3.2 to 6.7), 20.6 at suborder level (17.6 to 23.6) and 14.3 at great-group level (12.4 to 16.4). The climate rules thus recovered about three quarters of the order-level gain, but under two thirds of the suborder gain and three fifths of the great-group gain.


![**Figure 9.** Soil moisture (a) and temperature (b) regimes from the climate rules (columns) against the recorded regimes (rows).](figures/regimes.png)

## 3.6 Robustness of the key results

*Spatial clustering.* The MLRA intervals were 5.3 to 10.0 times wider than binomial intervals that ignore clustering. Two alternatives gave similar results: dropping the 2,207 pedons without a recorded MLRA, and using 2° grid blocks (253 clusters) instead of MLRAs. Every ladder step of Table 2 kept its sign under both, and so did every contrast tested: A and S against the majority class; C minus A; H minus C, F and G; G minus C; Z12 minus S, Z8 and H; Y minus V; and Z7 minus Z. Whether its interval excluded zero changed only for steps of 0.21 points or less (Z2 minus Z, Z3 minus Z2, Z6 minus Z5). Laboratory data alone remained indistinguishable from the majority class under all three cluster definitions.

*Coordinates.* The primary analysis keeps the 1,190 pedons at the shared Columbia coordinate. Their location enters only through the climate regimes taken from PRISM (and the 2° blocks above); their MLRAs are the recorded ones. Leaving out all 1,203 pedons with impossible coordinates changed order accuracy by at most 1.4 points, in scenario A (35.9 to 34.5%). S became 10.2% and both H and Z12 59.2%. Every ladder step and each of the contrasts above kept its sign and whether its interval excluded zero: structure gave +16.7 points (13.7 to 19.8), clay films +15.2 (11.1 to 20.5), and H minus F was −1.4 (−2.4 to −0.6). Every ablation loss changed by 0.6 points or less, and the loss from clay films became 0.2 points (−0.04 to 0.59), now including zero.

*Agreement between experts.* Where a second expert classification exists, it agreed with the classification as sampled at order level for 87.0% of pedons as correlated (85.3 to 88.6; 15,181 pedons) and 86.1% as classified by the laboratory (84.4 to 87.8; 8,341 pedons; Figure 10a). The key agreed more often with the second classification than with the reference: with the correlated order for 63.4% of pedons against 59.7%, a difference of 3.8 points (2.7 to 4.7), and with the laboratory order for 60.7% against 55.7%, a difference of 5.0 points (3.7 to 6.4).

Where the two experts disagreed, the key gave the second expert's order for 53.4% of the 1,974 pedons (48.8 to 57.6) and the reference order for 24.4% (21.3 to 28.0) against the correlated class, and 57.0% against 21.1% for the 1,159 pedons with a laboratory class. In 95% and 91% of these pedons with both dates, the second classification was the later one (Figure 10b). The key agreed with at least one of the two experts for 66.6% (63.4 to 69.6) and 63.7% (60.4 to 66.7) of pedons.

Of the 1,613 recorded Mollisols that H keyed as Alfisols, 767 have NASIS diagnostic features, and 681 of these (88.8%) record a mollic epipedon, against 97.3% of the recorded Mollisols keyed as Mollisols. The trace of the key splits these 681 pedons in two. In 421 the Mollisol test could not be decided, and in 385 of these base saturation was the only attribute listed as missing (none was listed in the other 36). In the remaining 260 the Mollisol test was run and failed its criteria. The trace records that the order failed, not which criterion failed, so it does not tie these failures to the epipedon or to another part of the test.

*Age of the reference class.* These subsets leave out the 2,715 pedons without a classification date, and their results are point estimates. Pedons classified since 1990, 1999 and 2014 numbered 16,267, 10,782 and 2,025. In them, H reached 62.6, 61.3 and 64.1% at order level and Z12 62.1, 60.2 and 61.8%, against 60.0 and 59.9% on all pedons. Laboratory data alone fell from 35.9 to 27.3% since 2014, while S stayed between 8.8 and 12.1%. The great-group accuracy of H rose from 23.7 to 29.7% since 2014. The ladder was steep in every period, but the size of its steps moved: among pedons classified since 2014, structure gave 24.9 points and clay films 8.4. Among pedons classified since 1999, recall in H was higher than overall for Spodosols (52 against 32%), Mollisols (55 against 46%), Andisols (50 against 41%) and Histosols (79 against 68%), and lower for Ultisols (50 against 58%) and Alfisols (75 against 79%).

*Reproducibility.* The panel was rebuilt and scenarios A to H and S to Z keyed again, before the glossic correction and before Z2 to Z12 existed. The order of every pedon was the same in A and in S to Z, and differed for one pedon in B to H. The glossic correction changed no order in any scenario; it changed only great groups (section 2.2).


![**Figure 10.** Agreement between expert classifications and the key. (a) Order agreement, with 95% intervals. (b) Pedons on which the two experts disagree, by the order the key assigns.](figures/expert_agreement.png)

## 3.7 Direct against hybrid prediction

Table 3 and Figure 11 give the comparison on 12,660 pedons in 247 MLRAs. Three orders are small: Histosols (154 pedons), Vertisols (269) and Andisols (303). The rule applied to the recorded diagnostics reached 81.8%, an empirical reference for this rule (section 2.8), and the majority class (Mollisols) was 30.4%. These pedons are easier for the key than the rest of the panel: scenario H placed 65.7% of them in their recorded order, against 54.8% of the other 14,066. The order shares of the two sets differed by up to 5.4 points (Mollisols, 30.4 against 25.0%), but composition does not explain the gap: weighted to the joint shares of the ten orders present in both, H placed 66.3 and 53.3%.

*Primary comparison.* With ten folds of whole MLRAs, the direct random forest placed 55.5% of pedons in their recorded order. The chain hybrid placed 52.4% and the independent hybrid 52.3%. Chain minus direct was −3.10 points in accuracy (−4.99 to −1.46) and +0.194 in log loss (+0.140 to +0.256). Both intervals exclude zero against the hybrid, so under the rule fixed before the run the hybrid does not win. The independent hybrid was no better: −3.14 points (−4.97 to −1.45), log loss +0.216 (+0.167 to +0.277). By MLRA, unweighted (Figure 11a), the chain was more accurate in 47 MLRAs (3,521 pedons), less accurate in 112 (7,081 pedons) and tied in 88. The tied MLRAs were mostly small (median 11 pedons).

*Secondary outcomes.* Kappa was lower for the chain under whole-MLRA validation (−0.038, −0.062 to −0.018). Balanced accuracy did not differ clearly (−1.1 points, −3.3 to 0.9).

*Other validations.* The hybrid did not win under either of the other schemes (Figure 11b). With ten regions left out, the chain was 2.90 points less accurate (−6.80 to +0.31), an interval that includes zero, and its log loss was clearly worse (+0.268, +0.185 to +0.355). The independent hybrid was clearly less accurate (−3.56, −7.48 to −0.17). The chain was more accurate in 5 of the 10 regions; these intervals rest on ten resampling units. With random folds, the chain was 5.99 points less accurate (−7.45 to −4.70), with log loss +0.256 (+0.211 to +0.314).

*Extrapolation.* The design predicted that the hybrid-minus-direct difference would improve from random to whole-MLRA to regional validation. The test compares the paired differences between schemes; positive accuracy values mean the gap narrowed. It supported the first step only. From random folds to whole MLRAs, the accuracy gap narrowed by 2.9 points (0.9 to 4.8) and the log-loss gap by 0.062 (0.023 to 0.102). From whole MLRAs to regions, the accuracy gap did not change (+0.2 points, −2.3 to 2.8), and the log-loss gap widened by 0.074 (0.014 to 0.142). From random folds to regions, the accuracy gap narrowed by 3.1 points (0.1 to 5.8), but the log-loss gap did not change (+0.012, −0.049 to 0.087).

Both routes lost accuracy as validation moved away from the training data. The direct model went from 68.6% with random folds to 55.5% with whole MLRAs left out and 46.4% with regions left out; the chain went from 62.6 to 52.4 and 43.5%. The rule lost less than the direct model in MLRAs absent from training, but did not overtake it, and gained nothing more in regions absent from training.

*By order.* Under whole-MLRA validation, the chain had higher recall than the direct model for Andisols (26 against 12%) and slightly higher for Entisols, Histosols, Aridisols and Mollisols (Figure 12b). It had lower recall for Alfisols (53 against 62%), Ultisols (38 against 48%), Inceptisols (34 against 40%) and Vertisols (6 against 13%). With regions left out, balanced accuracy was 2.1 points higher for the chain, but not clearly (−1.4 to 6.7). Behind it were gains for Spodosols (+29 points, 39 against 10%), Andisols (+8), Histosols (+5), Vertisols (+3) and Entisols (+2), and losses for Inceptisols (−18) and Alfisols (−8).

*The diagnostics themselves* (analysis added after the results). With whole MLRAs left out, the ranking of the diagnostics depends on the metric (Figure 12a). By AUC, four diagnostics ranked lowest: the Inceptisol-type horizon, 0.71 (0.68 to 0.74), present in 36.3% of pedons; the argillic-type horizon, 0.78 (0.74 to 0.81), present in 53.5%; slickensides, 0.78 (0.73 to 0.83); and organic soil materials, 0.79 (0.72 to 0.88). The other four ranked well: andic properties, 0.97 (0.95 to 0.99); the spodic horizon, 0.96 (0.94 to 0.98); low base saturation among argillic-type pedons, 0.90 (0.86 to 0.93); and the mollic epipedon, 0.87 (0.83 to 0.89). By Brier skill score against the training prevalence, slickensides (−0.02) and organic materials (0.02) had no skill, the Inceptisol-type (0.13) and argillic-type horizons (0.25) had little, and the mollic, spodic, andic and low-base-saturation targets had 0.33 to 0.39. With regions left out, skill fell further: AUC was 0.69 for the argillic-type horizon, 0.63 for the Inceptisol-type horizon, 0.67 for slickensides and 0.54 for organic materials (0.38 to 0.96), and Brier skill scores were negative for slickensides, andic properties and organic materials. With random folds every AUC was 0.81 or higher.

The recall changes follow this pattern only in part. The chain lost recall mostly in orders whose rule reads the weakly predicted argillic-type and Inceptisol-type horizons (Alfisols, Ultisols, Inceptisols) and slickensides (Vertisols), and it gained for Andisols, whose rule reads the well-ranked andic properties. It also gained for Andisols with regions left out, however, where the Brier skill score of andic properties was slightly negative.

*Exact probabilities* (added after the results). Replacing the 25 draws by the exact sum over the diagnostic states raised the accuracy of the hybrid under every validation and narrowed its gap to the direct model. With whole MLRAs left out, the chain placed 54.0% of pedons, 1.46 points below the direct model (−3.29 to +0.15), an interval that includes zero, but its log loss was still worse (+0.081, +0.034 to +0.139). The independent hybrid gave −1.23 points (−3.30 to +0.51) and +0.105 (0.060 to 0.163), and without the smoothing the chain gave −1.51 points (−3.35 to +0.11). With ten regions left out the chain gave −1.87 points (−5.43 to +0.78) and log loss +0.138 (0.073 to 0.205), and with random folds −4.19 points (−5.62 to −2.91) and +0.166 (0.125 to 0.222). Under whole MLRAs, balanced accuracy was now slightly higher for the chain (+0.7 points, −1.5 to +2.5), and its recall of Andisols rose to 33% against 12% for the direct model. The draws had thus overstated the accuracy loss of the hybrid by about half. Under the win rule, the verdict stands: no accuracy interval excluded zero in favor of the hybrid, and its log loss was clearly worse under every validation.

*Current MLRA polygons* (added after the results). The recorded MLRA code matched the version 5.2 polygon that contains the pedon for 72% of pedons. Of the 214 polygons with pedons, 166 were split across the folds of the historical codes, and 2,219 pedons (17.5%) lay outside the main fold of their polygon. With folds and bootstrap units made from the polygons, the direct model placed 56.9% of pedons and the exact chain 54.8%: −2.05 points (−4.32 to −0.15), log loss +0.098 (0.059 to 0.147). The independent hybrid gave −2.20 points (−4.62 to +0.05).

*Sensitivity.* Neither the covariates nor the pedons at the default coordinate changed the verdict under the win rule. With the earlier, unofficial covariate stack (v2) on the same pedons and folds, the direct model reached 55.3% and the chain 52.4%; chain minus direct was −2.85 points (−4.67 to −1.08), log loss +0.194 (+0.143 to +0.253). No overall accuracy moved by more than 0.6 points, but two details did: the chain was more accurate in 60 MLRAs rather than 47, and with regions left out its accuracy interval excluded zero (−2.95, −6.60 to −0.01). Keeping the 821 pedons at the default coordinate (v1; 13,481 pedons, 248 MLRAs; the random folds were not completed), the direct model reached 56.4% and the chain 53.8%; chain minus direct was −2.57 points (−4.31 to −1.01), log loss +0.175 (+0.124 to +0.240).


Table: **Table 3.** Direct and hybrid prediction of the soil order on held-out pedons (12,660 pedons, 247 MLRAs). Differences: hybrid minus direct, with 95% cluster-bootstrap intervals. Exact: probabilities summed over all diagnostic states (Equation 27); otherwise from 25 draws (Equation 22).

| Model | Accuracy (%) | κ | Mean recall (%) | Log loss | Accuracy difference (points) | Log-loss difference |
|--------------------|------------:|--------:|----------:|--------:|------------------:|------------------:|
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

![**Figure 11.** Hybrid minus direct prediction of the soil order (12,660 pedons). (a) Accuracy difference by major land resource area under whole-area validation (clipped at ±40 points). (b) Overall differences in accuracy and log loss, with 95% intervals, by validation scheme and probability estimate.](figures/direct_vs_hybrid.png)

![**Figure 12.** (a) Area under the curve of the forests that predict each diagnostic, by validation scheme, with 95% intervals. (b) Recall of the classifier-chain hybrid minus that of the direct model, by order.](figures/diagnostic_skill.png)

# 4 Discussion

## 4.1 What limits the key: morphology and base saturation

Run by soilKey on each pedon's own measurements, the Keys to Soil Taxonomy placed six in ten pedons in their recorded order, and one in four in its great group (scenario H). Earlier checks against expert classes worked at much smaller scale: an expert-weighted approximation of the Keys placed 64% of 36 NCSS pedons [@mallah2022], and a rule set for two orders reached 94% on 309 Iraqi pedons [@sabti2026]. Our test applies the key, down to great group, to 26,726 pedons across the conterminous United States, and it records why each pedon was misclassified.

What stops the key most often is the absence of an attribute rather than a wrong decision. Undecided recorded orders were the most frequent category of the trace, 48% of the disagreements in H, though not a majority. Two kinds of attribute matter most. The first is morphology as recorded in the field: structure, color and the horizon designations. Morphology raised accuracy by about 20 points over the laboratory data alone, which were not clearly better than the majority class. The second is base saturation, a laboratory measurement but one that national products do not map, and the attribute most often missing (Figure 6).

The ablation measures each group against everything else in Z12 (Figure 8). Munsell color cost the most, because without it Mollisols and Spodosols could no longer be recognized. The NH4OAc base saturation alone cost little, probably because the base saturation by sum of cations, which Z12 also reads, could stand in for it; we did not remove both. The designations came next, and without them Aridisols and Spodosols disappeared; structure followed, and without it Inceptisols collapsed. Slickensides and the oxalate and andic laboratory group matter for few pedons, but without that group Vertisols and Andisols could not be reached at all.

The comparison with Láng et al. needs care, because they worked in WRB with GlobalSoilMap properties and no designations [@lang2016]. They traced the confusions among African reference soil groups to missing base saturation, structure and clay-illuviation data, and named CaCO3, coatings and mottles as further gaps. Our ablation agrees on base saturation and structure, and calcium carbonate was the second attribute most often missing in H. In a setting like theirs, without designations, clay films were worth 17 points in our ladder, which also agrees. Only once the designations were present did removing the films cost almost nothing (0.3 points); without the designations they were worth 16.5 points, and removing both cost 28.4. The key reads the argillic horizon from either. The value of an attribute thus depends on what else is recorded, which a list of desirable properties cannot show.

The reference classes are expert judgements made over decades and under several editions of Soil Taxonomy, not an independent truth. In pedons classified since 2014, the key matched 64% of orders and 30% of great groups. Among pedons classified since 1999, recall rose for some orders (Spodosols, Mollisols, Andisols, Histosols) and fell for others (Ultisols, Alfisols). These are point estimates on subsets that differ in order mix and region, and the key was not rerun under each period's edition. Two expert classifications of the same pedon show how much the reference itself varies. The classification as correlated and that of the laboratory agreed with the classification as sampled for only 86 to 87% of orders, and where they disagreed, the key gave the order of the later classification more than twice as often as that of the reference. The agreement of the key therefore depends on which recorded classification is taken as the reference, and full agreement with any one of them would not be the right target. Learners trained on recorded classes, such as the great-group models of Ramcharan et al. [-@ramcharan2018], can absorb those labels' conventions. That may favor them over a key, and it applies to our direct model in section 4.3 as well.

## 4.2 What a map would need to hold for the key to run

Thirteen properties of the kind SOLUS maps [@nauman2024], measured in each pedon, did not let the key decide: accuracy was below the majority class and kappa near zero. This is a statement about these attributes, not an evaluation of the SOLUS product, whose predictions at fixed depths have their own error and support. Nearly every pedon the key could not decide lacked at least one attribute that SOLUS does not map at all, so completing the mapped properties alone would not have supplied what these pedons lacked; what it would do to agreement was not tested. The direction of other changes cannot be assumed: scored against historical labels, a rule of thresholds can gain or lose agreement when missing data, depth or support change, because each change can open or close a different branch of the key. This is not a weakness of SOLUS. It follows the GlobalSoilMap specification of properties at fixed depths [@arrouays2014; @chen2022], as do POLARIS [@chaney2019] and SoilGrids 2.0 [@poggio2021], and that specification holds neither morphology nor base saturation. Lagacherie notes that many properties users need are still not mapped [@lagacherie2025]. For a taxonomic key, these are, in order of their cost when removed, Munsell color together with base saturation by the method each criterion of the Keys names (by sum of cations for the Ultisols, for example), a record of the horizon sequence, which the key reads through the designations, and structure.

Some gaps are cheap to fill. Estimating the dry Munsell value from the moist one by a fixed rule gave as much accuracy as the whole group of slickensides, oxalate extracts and pH 8.2 chemistry (2.4 against 2.3 points). The designations are harder: they stand for the sequence of genetic horizons, which no property map holds. SSURGO records designations and depths for the horizons of each soil component, but per component of a map unit, not per grid cell, and those components already carry a recorded class. Bottom-up mapping of soil layers [@odgers2011a; @odgers2011b] is one route to mapping a sequence. Horizons can also be recognized from spectra [@viscarrarossel2011; @weerasekara2024] or images [@jiang2021], but only where a profile is observed. Diagnostic horizons have been mapped locally or regionally [@liess2012; @zhi2018; @ryland2020; @dobos2019]. Structure has been mapped from covariates only as a class of surface structure, with random forests over large catchments of northern Australia in agency products [@thomas2018structure], and within fields from ranked observations by indicator kriging [@kerry2007]. A targeted search found no study that maps clay films from covariates (section 2.10).

Climate approximates the recorded regimes at order level, but not below it. With fixed PRISM rules the key came 1.3 points short of the recorded regimes for orders, a small but clear gap. The rules recovered a smaller share of the regime gain at suborder and great-group level, where regimes name the classes. They also assigned Aridisols too often, and made most recorded frigid pedons cryic (Figure 9). A soil water balance such as the Newhall model [@winzeler2013] may do better, but two limits remain: its national regime map agreed with the earlier map over 75.6% of the area, and the aquic regime cannot come from climate at all. Regime maps need the same scrutiny as property maps before they feed a key.

## 4.3 Predicting the diagnostics did not beat predicting the class

Applied to the recorded diagnostics, the simplified order rule placed 82% of pedons. Applied to diagnostics predicted from 1 km covariates, it placed 52.4% with whole MLRAs left out, against 55.5% for a random forest that predicted the order directly. With exact rather than simulated probabilities the gap halved, to 1.5 points, and its interval included zero, so the verdict rests on log loss, which favored the direct model in every run, and on the absence of any gain in accuracy, not on a clear loss; only with the version 5.2 polygons did the interval of the accuracy loss exclude zero, and only just (−2.05 points, −4.32 to −0.15). The hybrid did not win in any run (Figure 11): not with or without a classifier chain, not with simulated or exact probabilities, not with historical MLRA codes or the version 5.2 polygons, not with the earlier or the official covariates, and not under any of the three validations in v2 and v3 or under whole-MLRA and regional validation in v1, which kept the pedons at the default coordinate.

This agrees with the earlier comparisons we found, all smaller and without spatial validation. For great groups, the direct route had the higher purity on 126 Iranian profiles [@jafari2012]. For texture classes, where predicted fractions are only a loose analogue of predicted diagnostics, it was as accurate or better [@saurette2022; @liu2025; @mirzaei2024], the one exception being a distance-weighted accuracy that favored the indirect route [@saurette2022]. Our test adds national scale, whole-MLRA and regional validation, and a measured reference for the rule on recorded diagnostics. The closest regional precedent, e-SOTER, mapped WRB diagnostics and applied a simplified tree, but reported no accuracy for the resulting groups [@dobos2019].

The skill of the predicted diagnostics, analyzed after the results, is consistent with where the hybrid lost. The common argillic-type and Inceptisol-type horizons had little skill beyond their prevalence, and slickensides and organic materials none (Figure 12). The chain lost recall in the orders that the rule assigns through these diagnostics. In each joint draw the rule keys the predicted diagnostics in sequence, so an error in an early diagnostic changes every later decision. Threshold-based indices computed from separately predicted properties amplify their errors in the same way [@angelini2023]. Modelling the dependence between diagnostics with a classifier chain [@read2011] changed accuracy by less than a point. The gap left by the rule itself, 82% on recorded diagnostics, shows that the rule could be improved too. Our results suggest that larger gains would come from better prediction of the common diagnostics, but we did not test this.

We expected the rule to extrapolate better, because it does not depend on where a pedon lies. Pedologically grounded models have transferred between continents in this spirit [@angelini2020]. The test supported the expectation only in part. From random to whole-MLRA validation the gap between hybrid and direct narrowed in both accuracy and log loss. From whole MLRAs to regions it did not narrow in accuracy, and the log-loss gap widened. Balanced accuracy was higher for the chain with regions left out, but not clearly, and these intervals rest on ten units. The direct model lost 13 points of accuracy from random to whole-MLRA validation. This is a smaller version of the loss of skill under spatial validation reported for other mapping models [@ploton2020]. With regions left out, several diagnostics had no skill over their prevalence. That is consistent with predicting outside the area of applicability of the models [@meyer2021], which we did not compute.

The comparison has a narrow scope. It used a simplified order rule with eight targets, not the key; one random-forest learner, not tuned; and about twenty covariates at 1 km, coarser than the 100 m of SOLUS [@nauman2024], without the SOLUS properties, which were fitted to these pedons. Finer covariates, property maps as inputs, joint prediction of several soil variables [@angelini2017; @nauman2026] or another learner might change the size of the gap. The result therefore does not show that the hybrid route cannot work. It shows that with this rule, learner and covariates the common diagnostics were not predicted well enough for the rule to beat a learner trained on the classes. The hybrid keeps an advantage the direct route lacks: its errors can be traced to a diagnostic [@jafari2012].

## 4.4 Limitations

*Measured attributes, not map accuracy.* Every scenario of the key uses each pedon's own measurements. Its accuracies show what the key does when these attributes are known without map error. They are not upper bounds for a key fed by maps: map error, other depths or another support could move agreement with the historical labels either way. The KSSL is not a probability sample. Neither the key accuracies nor the cross-validated accuracies of the hybrid test estimate the accuracy of a map [@wadoux2021; @debruin2022]. The whole-MLRA and regional folds test transfer to unsampled areas, not map quality. The MLRA bootstrap widens the intervals to account for clustering, but cannot correct for where pedons were sampled. The results concern the conterminous United States, the KSSL and Soil Taxonomy; other sampling programs, data densities and classification systems may behave differently.

*Circularity with the labels.* The key does not read the labels it is scored against: with the recorded classification removed from 450 random pedons before keying, scenario H gave the same order and great group for all of them. The inputs are another matter. Horizon designations and NASIS diagnostic features are the describer's interpretations, made with a classification in mind. The morphology that the key reads and the class it is scored against were often recorded at the same visit. Scenario H reads the NASIS diagnostic features. The targets of the hybrid and its 81.8% reference come from them, and its low-base-saturation target from the key run in H. Switching their lookup off lowered H by 3.7 points, to 56.3%, and removed all its Andisols; switching it on raised Z12 by 1.4 points. Up to 3.7 points of H, and its Andisols, therefore rest on the describer's diagnostic features; Z12 matched H overall only because two differences cancel. The designations, which Z12 also reads, remain interpretive.

*Missing data.* A pedologist records what the classification at hand needs, so attributes are not missing at random. Part of what the error anatomy and scenario S attribute to missing data therefore reflects recording practice as well as the needs of the key. Laboratory methods also changed over the decades the KSSL spans.

*The implementation.* soilKey [@soilkey] has not been validated independently on classified pedons beyond its own documentation and this work. Any error in its code counts as an error of the key. Its documentation reports development on 865 KSSL pedons and a check on 2,638, taken from the start of the database; their identifiers were not stored. Removing the first 2,638, 5,276 or 10,000 pedons of the panel in database order raised the accuracy of H to 60.5, 61.6 and 63.1%, so the pedons the package was developed on do not inflate it. One error of the implementation, in the glossic criteria, was found and corrected during this work; it changed great groups but no order.

*Attributes treated as absent or not read.* The Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, which is the case in 26,014 pedons. Read as undecided instead, it would change the order of 4 pedons in H, all to their recorded Vertisols, and would move up to 505 pedons of S from failed to undecided, so the share stopped by missing data in S is a lower bound. Other criteria may be handled the same way; we did not check them all. The loader does not read consistence or effervescence in B to H, so H does not hold every NASIS attribute.

*Unexplained assignments.* Some assignments in H are unexplained: 76 Oxisols with none in the reference set, 1,613 Mollisols keyed as Alfisols, and 737 Ultisols that failed their own criteria. Each may be an implementation error, a label error or a gap in the data. For the Mollisols keyed as Alfisols, the record is coherent: where NASIS diagnostic features exist, 89% record a mollic epipedon. The Mollisol test was undecided for 421 of these 681 pedons, 385 of them for want of base saturation alone, and failed for the other 260. Most of these assignments therefore follow from missing base saturation; the failures may lie in the thresholds of the key as read on the measured data, in the implementation or in the record, and the trace does not say which criterion failed. The categories of error in Figure 4 come from the trace of the key, not from a pedological audit, and the comparison with a second expert classification (section 3.6) shows how much recorded classes vary, without assigning the disagreement of each pedon to the key or to the label.

*Scenario S.* It holds 13 of the 20 properties SOLUS maps. It omits the five sand fractions, which the key does not read, and the depths to bedrock and to a restriction. Cutting the pedons at 150 cm, the deepest SOLUS depth, adding the R and Cr contacts that stand for those two depths, or giving the values at the SOLUS point depths changed accuracy by at most 0.03 points (section 3.3).

*Climate regimes.* The PRISM normals are for 1991–2020, while many pedons were classified decades earlier. The thresholds of the rules were fixed, not calibrated. Neither the rules nor the Newhall model give the aquic regime.

*The hybrid test.* It uses the 12,660 pedons with recorded NASIS diagnostic features and reliable coordinates, a subset of those in the key analysis on which the key did better (65.7% in H, against 54.8% for the other pedons; 66.3 against 53.3% with both weighted to the same order shares). It used one learner without tuning or class weighting, and three orders have fewer than 310 pedons. The number of trees and draws was reduced after one smoke-test fold had been seen. The design was fixed before the full run, but its two amendments were not blind, so all three runs are reported. The skill of the predicted diagnostics was analyzed after the results.

*Coordinates.* 1,190 KSSL pedons share two points in Columbia, Missouri, although they carry many different MLRAs. The points lie at the street address of the USDA office building that houses the NRCS Missouri State Office [@nrcs_mo_office], so they probably stand for unknown locations. The data standard of the database warns only that some older records carry the coordinates of a county or survey-section centroid [@ncss_scd_standard2025]; we found this office coordinate described neither there nor in the literature. Location error in legacy profiles is common and costly [@grimm2010; @samuelrosa2020; @lagacherie2024; @shi2024]. Leaving out these and 13 other pedons with impossible coordinates changed the key results by at most 1.4 points. The hybrid test excluded them, because their covariates would have been those of Columbia. Users of KSSL coordinates should screen for them.

*Inference.* The intervals are not adjusted for multiplicity. The main conclusions rest on intervals well away from zero. Several secondary statements rest on intervals close to zero: the widening of the log-loss gap from whole MLRAs to regions and the narrowing of the accuracy gap from random folds to regions, the regional loss of the independent hybrid and that of the chain with the unofficial covariates, the accuracy loss of the hybrid with the version 5.2 polygons, and the loss from clay films. The age subsets have no intervals at all.

## 4.5 Implications

The attributes that national property products lack are mostly those the key reads first: morphology, the horizon sequence and base saturation. Producing more of the same properties, or the same properties with less error, would not supply what the key reads first. The next generation of maps would need to hold those attributes, or to predict the diagnostics with far more skill than the covariates of this study gave.

For producers of property maps, the ablation sets an order of priority. Munsell color cost most when removed, then the horizon designations, then structure. Removing the NH4OAc base saturation cost 1.2 points while the base saturation by sum of cations remained available; we did not test a map that holds only one of them. The Keys name the method for each criterion, the sum of cations for the Ultisols among them, so a map would need base saturation by the methods those criteria name. Color is a value at a depth, like the properties already mapped, so it fits the GlobalSoilMap specification more easily than the other two. The horizon sequence and structure describe the profile rather than a value at a fixed depth, and would need another kind of product.

For the hybrid route, the skill of the predicted diagnostics, analyzed after the results, points to the common diagnostics, the argillic-type and Inceptisol-type horizons, rather than to the rule. A hybrid map seems worth building only where these can be predicted with clearly more skill than their prevalence gives.

Until then, two uses of a computable key are realistic: on profiles, as a check of recorded classes, and as a guide to what field and laboratory programs should record, so that their data can be classified again as the Keys change. The trace of each decision supports both. For an undecided order it names the attributes that were missing, and for a failed or pre-empted one it names the test that went wrong.

# 5 Conclusions

We ran the Keys to Soil Taxonomy, through soilKey, on 26,726 KSSL pedons of the conterminous United States under nested scenarios of what the key may read. Three conclusions follow.

On measured data, the key is limited by missing attributes. With the laboratory data, the NASIS data that soilKey reads and soil climate regimes from PRISM, it placed 60.0% of pedons in their recorded order and 23.7% of those with a recorded great group in it. Two expert classifications of the same pedon agreed on the order for 86 to 87% of pedons, and the agreement of the key varied with the classification used as the reference. The attribute most often missing was base saturation. The groups whose removal cost most were Munsell color (15.5 points; the NH4OAc base saturation alone cost 1.2, probably because the base saturation by sum of cations could stand in for it), the horizon designations (11.9) and structure (9.9). Clay films cost 0.3 points once the designations were present, and 16.5 without them. Of the 60.0%, 3.7 points came from the diagnostic features recorded by the describer.

Thirteen properties of the kind national maps hold do not let the key run, even without prediction error. With only these properties, measured in the pedon, accuracy was 9.9%, below the 27.6% of the majority class. For 82% of pedons the recorded order could not be decided, and 99.6% of those lacked an attribute that SOLUS does not map at all. For a key to run, maps would need to hold base saturation, color, structure and some record of the horizon sequence. Climate can supply the regimes at order level at a small cost (1.3 points), but less well below it.

Predicting the diagnostics and applying a rule did not beat predicting the order directly. With ten folds of whole MLRAs, the hybrid placed 52.4% of pedons against 55.5% for the direct model (−3.1 points, −5.0 to −1.5). With exact probabilities the accuracy gap fell to 1.5 points and was no longer clear, but log loss favored the direct model under every validation, and the hybrid did not win under any. The gap narrowed from random to whole-MLRA validation but not further. The most frequent diagnostics were predicted with little skill from 1 km covariates. This was one simplified rule, one learner and one set of covariates, so the route remains open, but it needs better predicted diagnostics before a key can add value to class maps.

The decision trace of a computable key turns each misclassification into a missing attribute or a failed test. That makes the key useful now as a check of recorded classes, and as a guide to what soil surveys should record so that their data can be classified again as the Keys change.

# Data availability statement

The data that support the findings of this study are openly available. The KSSL characterization database was used in its GeoPackage release of 13 January 2023 [@kssl_database] and the NASIS morphology in its snapshot of 14 September 2021 [@nasis_morph]. The soil climate regimes were derived from the PRISM 1991–2020 normals [@prism_normals]. The MLRA boundaries [@usdanrcs2022mlra] and the covariate layers of section 2.8 are the published versions cited there. soilKey is on CRAN [@soilkey]. The scripts, the source of soilKey 0.9.450 as used (with and without the glossic correction), the design document of the direct-against-hybrid test with its amendments, the derived tables and covariates, the PRISM normals, the per-pedon results and key traces of every scenario, and the tables and figures of this article are archived in a public Zenodo record, with the code under the MIT license and the data and results under CC BY 4.0. A companion Zenodo record holds unchanged copies of the two source databases under CC0, because their online versions change. The identifiers of both records and the address of the code repository are withheld from this anonymized version for double-anonymous review and are given on the title page.

# Generative AI declaration

During the preparation of this work the author used Claude Opus 5.5 (Anthropic) to support writing and checking the analysis code, running the analyses under the author's direction, drawing the figures, searching and screening the literature, and drafting and editing the text. After using this tool, the author reviewed, validated and edited the content as needed and takes full responsibility for the content of the publication.

# References

::: {#refs}
:::
