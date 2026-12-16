# 2 Materials and methods

Citations are keys of `../references/references.bib`.

The study has two parts (Figure 1). In the first, the key was run on measured pedon data under scenarios that withhold groups of attributes or give them back (sections 2.1 to 2.7). In the second, maps of the order predicted directly were compared with maps made by predicting diagnostics and keying them (section 2.8).

## 2.1 Pedons and reference classes

We used the National Cooperative Soil Survey (NCSS) soil characterization database of the Kellogg Soil Survey Laboratory (KSSL) in its GeoPackage release of 13 January 2023 [kssl_database], linked by pedon identifier to a snapshot of the National Soil Information System (NASIS) morphology of 14 September 2021 [nasis_morph]. Both were frozen copies, because the online versions change. We kept every pedon in the conterminous United States that had coordinates, a link to a NASIS pedon and a recorded soil order: $N = 26{,}726$ pedons (Figure 2).

The reference class $y_i$ of pedon $i$ is the classification of the sampled pedon recorded in the KSSL (order, suborder and great group), with its date. These classes were assigned by soil scientists over several decades and under several editions of Soil Taxonomy; they are the expert judgement against which the key is scored, not a truth independent of it. We return to their age, and to how far two experts agree, in section 2.7.

## 2.2 The key

The pedons were classified with the R package soilKey [soilkey], which implements the Keys to Soil Taxonomy, 13th edition [soilsurveystaff2022keys; soiltaxonomy], down to the great group. We used a fixed copy of version 0.9.450 with one correction from version 0.9.465 to the glossic horizon test, which acts only at the great group and below.

The key is a first-match procedure. Let $o_1, \dots, o_K$ be the $K = 12$ orders in the sequence of the Keys (Gelisols, Histosols, Spodosols, Andisols, Oxisols, Vertisols, Aridisols, Ultisols, Mollisols, Alfisols, Inceptisols and Entisols) and $\mathbf{x}_i$ the attributes of pedon $i$. For every order tested, soilKey records the outcome of its criteria, $\tau_k(\mathbf{x}_i) \in \{\textrm{P}, \textrm{F}, \textrm{U}\}$: passed, failed, or undecided because an attribute the criteria read was missing. The key assigns the first order that passes,

$$\hat{y}_i = o_{k^*_i}, \textrm{   } k^*_i = \textrm{min}\{k : \tau_k(\mathbf{x}_i) = \textrm{P}\}, \textrm{        (1)}$$

and the Entisols, the last order, take every pedon that reaches them, so $k^*_i$ always exists. An undecided test is thus treated like a failed one, and the key moves on. We kept the two outcomes apart, because they have different remedies: a failed test points to the data or to the key, an undecided one to a missing attribute. The package mostly returns U when data are missing, but not always. The Vertisol test reads its criterion of cracks that open and close as absent when neither crack width nor slickensides is recorded, so a pedon without these records fails the test instead (sections 3.3 and 4.4).

## 2.3 Information scenarios

Let $\mathcal{A}$ be the set of attributes the key reads. A scenario $s$ is a subset $\mathcal{A}_s \subseteq \mathcal{A}$, and each pedon is keyed with the attributes outside it withheld:

$$x^{(s)}_{ia} = \begin{cases} x_{ia} & \text{if } a \in \mathcal{A}_s,\\ \text{missing} & \text{otherwise.} \end{cases} \textrm{        (2)}$$

Scenarios differ only in $\mathcal{A}_s$; the pedons, the key and its order of tests are the same (Figure 1a; Tables 1 and 2).

*What the key can do on measured data.* Scenario A gives the key the KSSL laboratory data only. Scenario B adds the NASIS morphology as the soilKey loader reads it: Munsell colors, structure, clay films, slickensides and the other horizon descriptions. The loader does not read consistence or effervescence, which enter only later, in the ladder (Z5 and Z6). Scenario C adds what the key infers from horizon designations, such as an illuvial horizon from a Bt. Scenarios D, E and F add the soil temperature regime, the moisture regime, or both, as read from the recorded classification; because they take the regime from the answer, they are optimistic (oracle scenarios). Scenarios G and H instead derive both regimes from climate (section 2.4), with potential evapotranspiration by Thornthwaite in G and by Hargreaves–Samani in H.

H is our best attainable scenario: the laboratory data, the NASIS data that the loader reads, and regimes from climate only. Like B to G, it keys each pedon as the soilKey loader builds it from the KSSL and NASIS tables. Where a criterion cannot be decided from the attributes, soilKey also lets a diagnostic feature recorded by the describer in NASIS, for example slickensides or an argillic horizon, pass it; it never turns a failed criterion into a passed one.

*What a selection of mapped properties allows.* Scenario S gives the key only properties of the kind that the national SOLUS maps provide [nauman2024]: clay, silt, sand, organic carbon, pH in water, cation exchange capacity (CEC) at pH 7, effective CEC, calcium carbonate, gypsum, electrical conductivity, sodium adsorption ratio, bulk density and coarse fragments. These are 13 of the 20 SOLUS properties; the other seven are the five sand fractions, depth to bedrock and depth to a restriction. The key reads total sand only, not its fractions, so the five fractions would add nothing. S also has the climate regimes of H. The values are the pedon's own measurements in its observed horizons, including those below 150 cm, not map predictions. S therefore asks whether these attributes, known without prediction error, let the key decide. It is not a test of the SOLUS product, whose values are predictions at fixed depths, with their own error and support. Where a pedon lacked a measurement, S lacked it too.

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

## 2.4 Soil climate regimes from climate

Scenarios G and H, and every scenario from S onward, take the soil temperature and moisture regimes from the PRISM 1991–2020 monthly normals at 4 km [prism_normals], with fixed rules that were not fitted to the recorded regimes. For each pedon, let $T_m$, $T^{\textrm{min}}_m$, $T^{\textrm{max}}_m$ and $P_m$ be the mean, minimum and maximum air temperature (°C) and the precipitation (mm) of month $m = 1, \dots, 12$, with $n_m$ days and mid-month day of year $J_m$, at latitude $\varphi$.

*Temperature regime.* The mean annual soil temperature is taken as the mean annual air temperature plus 1 °C, and the mean summer soil temperature is damped from the air temperature:

$$\textrm{MAAT} = \frac{1}{12} \sum_{m=1}^{12} T_m, \textrm{   } \textrm{MAST} = \textrm{MAAT} + 1, \textrm{   } \textrm{MSST} = \textrm{MAST} + 0.6 \, (\bar{T}_\textrm{JJA} - \textrm{MAAT}), \textrm{        (6)}$$

where $\bar{T}_\textrm{JJA}$ and $\bar{T}_\textrm{DJF}$ are the means of June to August and of December to February. The regime is gelic where $\textrm{MAST} < 0$ °C; cryic where $0 \le \textrm{MAST} < 8$ °C and $\textrm{MSST} < 15$ °C; frigid where $0 \le \textrm{MAST} < 8$ °C otherwise; mesic, thermic and hyperthermic where MAST lies in [8, 15), [15, 22) and [22, ∞) °C. The prefix iso- is added to frigid to hyperthermic where the damped seasonal amplitude $0.6 \, (\bar{T}_\textrm{JJA} - \bar{T}_\textrm{DJF})$ is below 6 °C.

*Potential evapotranspiration.* Both formulas need the solar declination $\delta_m$, the sunset hour angle $\omega_m$ and the day length $L_m$ (h) at mid-month [allen1998]:

$$\delta_m = 0.409 \sin\!\left(\frac{2\pi J_m}{365} - 1.39\right), \textrm{   } \omega_m = \textrm{arccos}(-\tan\varphi \tan\delta_m), \textrm{   } L_m = \frac{24}{\pi}\,\omega_m. \textrm{        (7)}$$

The Thornthwaite estimate [thornthwaite1948] is, with $T^+_m = \textrm{max}(T_m, 0)$,

$$\textrm{PET}^\textrm{Th}_m = 16 \left(\frac{10\,T^+_m}{I}\right)^{a} \frac{L_m}{12} \, \frac{n_m}{30}, \textrm{   } I = \sum_{m=1}^{12} \left(\frac{T^+_m}{5}\right)^{1.514}, \textrm{        (8)}$$

$$a = 6.75 \times 10^{-7} I^3 - 7.71 \times 10^{-5} I^2 + 1.792 \times 10^{-2} I + 0.49239, \textrm{        (9)}$$

in mm per month. The Hargreaves–Samani estimate [hargreaves1985] uses the extraterrestrial radiation $R_{a,m}$ (MJ m⁻² d⁻¹) [allen1998],

$$\textrm{PET}^\textrm{HS}_m = 0.0023 \times 0.408 \, R_{a,m} \, (T_m + 17.8) \sqrt{T^{\textrm{max}}_m - T^{\textrm{min}}_m} \; n_m, \textrm{        (10)}$$

$$R_{a,m} = \frac{24 \times 60}{\pi} \, G_{sc} \, d_{r,m} \left[\omega_m \sin\varphi \sin\delta_m + \cos\varphi \cos\delta_m \sin\omega_m\right], \textrm{   } d_{r,m} = 1 + 0.033 \cos\frac{2\pi J_m}{365}, \textrm{        (11)}$$

with the solar constant $G_{sc} = 0.0820$ MJ m⁻² min⁻¹ and the factor 0.408 converting MJ m⁻² to mm of evaporated water.

*Moisture regime.* The aridity index is the ratio of annual precipitation to potential evapotranspiration,

$$\textrm{AI} = \frac{\sum_m P_m}{\textrm{max}\left(\sum_m \textrm{PET}_m, 1\right)}, \textrm{        (12)}$$

with PET from Equation 8 in G and from Equation 10 in H and later. With $\bar{P}_\textrm{w}$ the mean monthly precipitation of November to March and $\bar{P}_\textrm{s}$ that of June to August, the regime is assigned by the first rule that holds:

$$\textrm{SMR} = \begin{cases} \text{aridic} & \text{if } \textrm{AI} < 0.35,\\ \text{xeric} & \text{if } \bar{P}_\textrm{w} \ge 3 \textrm{max}(\bar{P}_\textrm{s}, 1) \text{ and } \textrm{AI} < 1.2,\\ \text{ustic} & \text{if } \textrm{AI} < 0.85,\\ \text{perudic} & \text{if } P_m > \textrm{PET}_m \text{ for every } m,\\ \text{udic} & \text{otherwise.} \end{cases} \textrm{        (13)}$$

The aquic regime depends on saturation, cannot be derived from climate and was left blank. These rules simplify the soil water balance simulated by the Newhall model, which has been used for national regime maps [winzeler2013; wang2015]. We judge their cost by comparing H with F, which uses the recorded regimes (section 3.5).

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

the balanced accuracy, the mean recall over the $J$ orders present in the reference [brodersen2010], and Cohen's kappa [cohen1960],

$$\textrm{BA} = \frac{1}{J} \sum_{j : n_{j\cdot} > 0} R_j, \textrm{   } \kappa = \frac{p_o - p_e}{1 - p_e}, \textrm{   } p_o = \textrm{Acc}, \textrm{   } p_e = \frac{1}{N^2} \sum_j n_{j\cdot} \, n_{\cdot j}. \textrm{        (19)}$$

The no-information rate, $\textrm{max}_j n_{j\cdot}/N$, is the accuracy of always predicting the most frequent order (Mollisols, 27.6%). Suborder and great-group accuracies are computed over the pedons with a recorded class at that level, counting a pedon that the key did not place at that level as wrong. Recorded classes were not translated between editions of the Keys, and a pedon entered the panel if it had a recorded order.

*Cluster bootstrap.* The pedons are clustered in space, so binomial intervals, which treat the $N$ pedons as independent, are too narrow. Confidence intervals come from a percentile bootstrap that resamples whole major land resource areas (MLRAs) [usdanrcs2022mlra] with replacement [davison1997; field2007]. Let MLRA $g = 1, \dots, G$ hold $n_g$ pedons, of which $a_g$ are correctly keyed. In resample $b$, the MLRAs are drawn $G$ times with replacement, so that MLRA $g$ enters $w_{gb}$ times, $(w_{1b}, \dots, w_{Gb}) \sim \textrm{Multinomial}(G; 1/G, \dots, 1/G)$, and

$$\textrm{Acc}^*_b = \frac{\sum_g w_{gb} \, a_g}{\sum_g w_{gb} \, n_g}, \textrm{   } b = 1, \dots, B. \textrm{        (20)}$$

Kappa and balanced accuracy are recomputed from the resampled confusion matrix $\mathbf{N}^*_b = \sum_g w_{gb} \mathbf{N}_g$, where $\mathbf{N}_g$ is the confusion matrix of MLRA $g$. The 95% interval is $[q_{0.025}, q_{0.975}]$ of the $B = 2{,}000$ replicates, with $G = 260$. Every scenario uses the same weights $w_{gb}$, so a difference between scenarios $s$ and $s'$ is paired, with replicates $\textrm{Acc}^*_b(s) - \textrm{Acc}^*_b(s')$; this holds for the ladder gains, the ablation losses (Equation 16) and the interactions (Equation 17). The 2,207 pedons with no recorded MLRA take that of the nearest pedon with one, by great-circle distance (median 9.9 km). Differences are computed from unrounded accuracies, so they can differ by 0.1 point from the difference of the rounded values. We call a difference clear when its interval excludes zero; the intervals are not adjusted for multiplicity.

*Robustness.* We checked the conclusions in four ways. For the spatial clustering, we dropped the 2,207 pedons without a recorded MLRA, and replaced the MLRAs by blocks of a 2° grid ($G = 253$). For the coordinates, we dropped 1,203 pedons whose coordinates cannot be right: 1,190 share two points 15 m apart in Columbia, Missouri, although they carry many different MLRAs, and 13 fall in Canada or offshore. For the agreement between experts, we used the two further classifications that the KSSL holds, the classification of the pedon as correlated and that by the Soil Survey Laboratory, available for 15,181 and 8,341 pedons of the panel. For these pedons we measured how often each agrees with the classification as sampled at order level, and scored the key of scenario H against each, with the same MLRA bootstrap; for the pedons recorded as Mollisols that H keyed as Alfisols, we checked whether NASIS records a mollic epipedon. Finally, for the age of the reference class, we scored the key again on the pedons classified since 1990, 1999 and 2014, the years in which the Andisol order, the second edition of Soil Taxonomy and the 12th edition of the Keys appeared; the key itself was not rerun.

## 2.8 Direct against hybrid prediction

The key cannot be mapped unless its inputs are, so we asked whether predicting the diagnostics and then applying a rule gives better order maps than predicting the order directly (Figure 1b). We expected the hybrid route to extrapolate better, because the rule holds everywhere while the relation between covariates and class does not [angelini2020]. The design, including the primary metric and the rule for a win (Equation 26), was fixed in writing before the full run.

*Data.* We used the pedons with at least one NASIS diagnostic feature, a recorded MLRA, climate covariates and reliable coordinates: 12,660 pedons in 247 MLRAs. Gelisols were excluded (2 pedons). Seven binary diagnostics $d_1, \dots, d_7$ were derived from the NASIS diagnostic features: organic soil materials at least 40 cm thick, a spodic horizon, andic soil properties, slickensides, an argillic, kandic or natric horizon (argillic-type), a mollic epipedon, and any other diagnostic horizon or epipedon of the Inceptisol kind (Inceptisol-type). A diagnostic is coded 1 where the describer recorded it in NASIS and 0 otherwise. NASIS records the diagnostic features that are present, not those that are absent, so a 0 means that the feature was not recorded in a pedon with at least one recorded feature; this is why the panel is limited to such pedons. Organic soil materials count as present where the recorded sapric, hemic and fibric layers add up to at least 40 cm.

For the 6,777 pedons with an argillic-type horizon, an eighth target, low base saturation $d_8$, was taken from the key run in scenario H: 1 where H keyed the pedon as an Ultisol, whose test reads base saturation by sum of cations below 35% at the depth the Keys state, and 0 where H keyed it as an Alfisol or Mollisol. In the other 1,027 the key had stopped at another order and had not decided this test. They were left out of the training of this target, and count as 0 when the rule is applied to the recorded diagnostics. The target is thus an indicator derived from the key, and a 0 can also follow from how H treated undecided tests of earlier orders. Counting the 1,027 as 1 instead changes the order of 456 pedons under the rule and lowers its agreement with the recorded orders from 81.8 to 80.5%; the models are unaffected, because these pedons were not used to train this target.

*Covariates.* All covariates $\mathbf{z}$ are on a 1 km grid (EPSG:5070). Climate is described by the PRISM monthly normals of mean temperature and precipitation, the January and July minimum and maximum temperatures and the aridity index [prism_normals]. Relief is described by elevation from GMTED2010 [danielson2011] and by slope, terrain ruggedness, topographic position at 5 and 21 cells and local relief (the standard deviation of elevation in 11 cells) derived from it. Vegetation is the mean enhanced vegetation index of MODIS MOD13A3 for 2016–2020 [didan2021mod13a3]; geology, the generalized lithology of the USGS State Geologic Map Compilation in 33 classes [horton2017sgmc]; and land cover, the majority class of Annual NLCD 2021 in each cell [usgs2024nlcd]. The SOLUS, SSURGO and STATSGO layers were not used, because they were fitted to, or drawn with, these pedons.

*The rule.* With $\alpha = 1$ where the climate rules of H give an aridic regime, the rule $\rho(\mathbf{d}, \alpha)$ assigns the first order whose condition holds, in this sequence: $d_1 = 1$, Histosols; $d_2 = 1$, Spodosols; $d_3 = 1$, Andisols; $d_4 = 1$, Vertisols; $\alpha = 1$, $d_6 = 0$ and $\textrm{max}(d_5, d_7) = 1$, Aridisols; $d_5 = d_8 = 1$, Ultisols; $d_6 = 1$, Mollisols; $d_5 = 1$, Alfisols; $d_7 = 1$, Inceptisols; and otherwise Entisols. Applied to the recorded diagnostics, the rule reproduces 81.8% of the recorded orders. This is an empirical reference for this rule with these targets, not a ceiling of the hybrid route: another rule, or other targets, could do better.

*Models.* All models are probability random forests [breiman2001; malley2012], fitted with ranger [wright2017ranger] (150 trees, minimum node size 5). The direct model estimates the order probabilities $\hat{p}_D(c \mid \mathbf{z})$ from the covariates. The classifier-chain hybrid [read2011] factorizes the joint distribution of the diagnostics as

$$p_C(\mathbf{d} \mid \mathbf{z}) = \left[\prod_{j=1}^{7} p(d_j \mid \mathbf{z}, d_1, \dots, d_{j-1})\right] p(d_8 \mid \mathbf{z}), \textrm{        (21)}$$

each factor a binary forest, while the independent hybrid uses $p_I(\mathbf{d} \mid \mathbf{z}) = \prod_{j=1}^{8} p(d_j \mid \mathbf{z})$. As planned, the order probabilities of a hybrid were estimated from $M = 25$ joint draws $\mathbf{d}^{(1)}, \dots, \mathbf{d}^{(M)}$ from $p(\mathbf{d} \mid \mathbf{z})$, keyed with the rule and smoothed with one pseudo-draw distributed as the training class frequencies $\pi_c$:

$$\hat{p}_H(c \mid \mathbf{z}) = \frac{\sum_{m=1}^{M} \mathbf{1}\left[\rho(\mathbf{d}^{(m)}, \alpha) = c\right] + \pi_c}{M + 1}. \textrm{        (22)}$$

*Scores.* Every model assigns the order of highest probability, $\hat{y}_i = \textrm{arg max}_c \hat{p}(c \mid \mathbf{z}_i)$, scored by accuracy (Equation 18), kappa and balanced accuracy (Equation 19). Its probabilities are scored by the log loss, a strictly proper scoring rule [gneiting2007],

$$\textrm{LL} = -\frac{1}{N} \sum_{i=1}^{N} \log \tilde{p}(y_i \mid \mathbf{z}_i), \textrm{   } \tilde{p}(c \mid \mathbf{z}) = \frac{\textrm{max}\{\hat{p}(c \mid \mathbf{z}), 10^{-3}\}}{\sum_{c'} \textrm{max}\{\hat{p}(c' \mid \mathbf{z}), 10^{-3}\}}, \textrm{        (23)}$$

where the floor at $10^{-3}$ keeps a single confident error from dominating the mean.

*Validation.* Each model was validated with ten folds under three schemes [roberts2017]: random folds, formed by assigning each distinct location (coordinates rounded to 0.001°) at random to one of ten folds, so that pedons at the same location stay together; folds formed by assigning whole MLRAs at random; and ten regions, the clusters of a $k$-means partition of the projected coordinates (Hartigan–Wong algorithm, 20 starts) [hartigan1979], each left out in turn. Every pedon is predicted once under each scheme, by models that did not see its fold. The primary comparison is the chain hybrid minus the direct model under whole-MLRA validation,

$$\Delta_\textrm{Acc} = \textrm{Acc}_H - \textrm{Acc}_D, \textrm{   } \Delta_\textrm{LL} = \textrm{LL}_H - \textrm{LL}_D, \textrm{        (24)}$$

paired by pedon. Their 95% intervals come from the cluster bootstrap of Equation 20 applied to the per-MLRA sums of the paired differences,

$$\Delta^*_b = \frac{\sum_g w_{gb} \sum_{i \in g} \delta_i}{\sum_g w_{gb} \, n_g}, \textrm{        (25)}$$

with $\delta_i$ the hybrid-minus-direct difference in correctness or in log loss of pedon $i$ and $B = 2{,}000$, resampling the ten regions instead of the MLRAs for the regional scheme. With $[\ell, u]$ denoting an interval, the hybrid was to be declared better only if

$$\left(\ell_{\Delta \textrm{Acc}} > 0 \text{ and } \ell_{\Delta \textrm{LL}} \le 0\right) \quad \text{or} \quad \left(u_{\Delta \textrm{LL}} < 0 \text{ and } u_{\Delta \textrm{Acc}} \ge 0\right), \textrm{        (26)}$$

that is, if one metric was clearly in its favor and the other not clearly against it.

The design also fixed secondary outcomes: the regional scheme, kappa and balanced accuracy, and the hypothesis that the hybrid-minus-direct difference improves from random to whole-MLRA to regional validation. For kappa and balanced accuracy the intervals use the same units, with 1,000 resamples. The extrapolation hypothesis was tested as the difference between two schemes $s$ and $s'$ of the paired difference, $\Delta^{(s')} - \Delta^{(s)}$, with a bootstrap of whole MLRAs (2,000 resamples); a positive accuracy value, or a negative log-loss value, means that the gap narrowed. With only ten regions, the percentile intervals of the regional scheme are less reliable than those over 247 MLRAs. Before the full run, one smoke-test fold had been inspected, and the number of trees and draws was reduced for computing time.

*Checks of the design made after the results.* Two parts of the design were tested after the results were known. First, the 25 draws add simulation noise to the class probabilities of the hybrid, and with it to the log loss. We therefore refitted the same models on the same folds, with the same settings and seeds, and replaced the draws by the exact sum over the $2^8 = 256$ joint states of the eight targets,

$$p_H(c \mid \mathbf{z}) = \sum_{\mathbf{d} \in \{0,1\}^8} \mathbf{1}\left[\rho(\mathbf{d}, \alpha) = c\right] p(\mathbf{d} \mid \mathbf{z}), \textrm{        (27)}$$

with $p(\mathbf{d} \mid \mathbf{z})$ from the chain or under independence, and kept the smoothing toward the training class frequencies at the weight of one draw in 26, $\tilde{p}_H = (M p_H + \pi_c)/(M + 1)$ with $M = 25$. Second, the KSSL records MLRAs of earlier editions, and 46 of the 247 codes in the panel are not symbols of version 5.2. We overlaid the pedons on the version 5.2 polygons [usdanrcs2022mlra] and repeated the whole-MLRA test, with the exact probabilities, using folds and bootstrap units made from the polygons.

*Skill of the predicted diagnostics.* To see where the hybrid route loses, we scored the binary forests of the independent hybrid on the held-out pedons of every fold, an analysis added after the results. For each diagnostic and fold, with predicted probabilities $\hat{p}_i$ and outcomes $d_i$, we computed the area under the receiver operating characteristic curve from the ranks $r_i$ of the $\hat{p}_i$ [hanley1982],

$$\textrm{AUC} = \frac{\sum_{i : d_i = 1} r_i - n_1 (n_1 + 1)/2}{n_1 \, n_0}, \textrm{        (28)}$$

where $n_1$ and $n_0$ are the numbers of pedons with and without the diagnostic, with a 95% interval from the same cluster bootstrap (1,000 resamples), and the Brier skill score against the prevalence $\bar{d}$ in the training folds [brier1950; murphy1988],

$$\textrm{BSS} = 1 - \frac{\sum_i (\hat{p}_i - d_i)^2}{\sum_i (\bar{d} - d_i)^2}, \textrm{        (29)}$$

which is positive when the forest predicts better than the prevalence alone. The forests were refitted with the same rows, covariates, settings and seed as in the hybrid.

*Amendments.* Two amendments changed the data, but not the models, settings, seeds, metrics or win rule. They were not blind: the second run (v2) was made after the whole-MLRA result of the first (v1) was known, and the third (v3) after the results of v2. We therefore report all three runs. In v2 we removed 821 pedons at the shared Columbia coordinate, because their covariates belonged to Columbia and not to their sites; the folds kept their v1 assignment. In v3 the covariates of the earlier runs, which came from an unofficial 1 km stack, were replaced by the official layers listed above. The pedons and folds of v2 were kept, so that v3 and v2 are paired; the official layers leave 210 more pedons with complete covariates, and these were not added. v3 is the primary analysis, and v1 and v2 are sensitivity analyses.

## 2.9 Software

The analyses ran in R with soilKey 0.9.450 (the fixed copy with the glossic correction released in 0.9.465) [soilkey], data.table, terra and sf for the data, ranger [wright2017ranger] for the random forests and ggplot2 for the figures. The pedons were keyed in nine chunks of about 3,000. Before the glossic correction and before scenarios Z2 to Z12 were added, the panel was rebuilt and scenarios A to H and S to Z were keyed again with version 0.9.450. The order assigned to each pedon was the same in A and in S to Z, and differed for one pedon in B to H; the glossic correction later changed great groups but no order (section 3.6). MLRA boundaries in the figures are those of version 5.2 [usdanrcs2022mlra]; the KSSL records MLRAs of earlier editions, which the bootstrap uses as recorded.

A large language model, Claude (Anthropic), was used in the research process to write and check the analysis code, to run the analyses under the author's direction, and to help search and screen the literature. Every analysis is scripted, and the author checked the code, the outputs and every cited source.

## 2.10 Literature search

To check the gap stated in the Introduction, we searched Scopus (TITLE-ABS-KEY) and the Web of Science Core Collection (TS) on 2 December 2026, with no limit on date or document type. Four queries were run. The first, ("soil taxonomy" OR "World Reference Base" OR "WRB" OR "soil classification" OR "taxonomic key") AND ("digital soil mapping" OR "soil property map\*" OR "SoilGrids" OR "SOLUS" OR "POLARIS" OR "GlobalSoilMap") AND ("diagnostic horizon\*" OR "diagnostic feature\*" OR "classification algorithm" OR "automated classification" OR "expert system" OR "key"), returned 44 records in Scopus and 27 in the Web of Science. The second, "diagnostic horizon\*" AND ("digital soil mapping" OR "machine learning" OR "random forest" OR "spatial prediction"), returned 12 in Scopus. The third, ("soil class\*" OR "great group\*" OR "reference soil group\*" OR "soil type\*" OR "soil order\*" OR "taxonomic class\*") AND (direct W/5 indirect) AND (predict\* OR map\*), returned 54 in Scopus. The fourth, ("soil taxonomy" OR "World Reference Base" OR "WRB") AND ("automat\* classif\*" OR "classification algorithm" OR "expert system" OR "computer program\*" OR "algorithm\*" OR "software") AND ("soil profile\*" OR pedon\*), returned 34 in Scopus and 22 in the Web of Science. Every Web of Science record was also in Scopus, so the second and third queries were run in Scopus only. A fifth search, for maps of structure or clay films, was run in the titles and abstracts of OpenAlex on the same day, because Scopus was then unavailable to us. It combined terms for spatial prediction ("digital soil mapping", "spatial prediction", "predictive mapping", "random forest", "machine learning", kriging, "remote sensing") with terms for clay films ("clay film", argillan, cutan, "clay coating", "clay skins", "clay illuviation"; 18 records) or for structure ("soil structure type", "structure grade", "structure type", "structural grade", pedality, "ped type", "ped size", "soil structure class"; 13 records), and "soil structure" with terms for digital soil mapping and environmental covariates (49 records).

We screened every record by title, and by abstract where the title could be relevant, for four kinds of study: a taxonomic key run on data, diagnostic horizons mapped from covariates, classes derived from mapped properties, and a comparison of direct and indirect prediction of classes. The relevant studies are those cited in the Introduction. None ran a full taxonomic key on measured pedons at national scale, measured what missing morphology costs a key, or compared direct and indirect prediction of classes under spatial validation at national scale.
