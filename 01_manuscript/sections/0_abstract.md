# Title and abstract

**Title:** Can a taxonomic key be mapped? What soil maps lack to run Soil Taxonomy across the conterminous United States

## Abstract

Soil class maps are usually made by learning classes from covariates. They are not derived by a taxonomic key, because national maps hold soil properties and keys also read morphology. We asked how far the Keys to Soil Taxonomy go on measured data, and how far they would go with only what a national property map holds.

We keyed 26,726 pedons of the US soil characterization database with the R package soilKey, under nested scenarios of the attributes the key may read. Intervals come from a bootstrap of whole major land resource areas (MLRAs).

With the laboratory data, the NASIS field descriptions as soilKey reads them and soil climate regimes from PRISM, the key placed 60.0 % of pedons in their recorded order (95 % interval 56.8 to 63.2) and 23.7 % of those with a recorded great group in it. Where the test of an order could not be decided for want of data, the key moved on to the next order; had it stopped there, it would have decided only 7.1 % of pedons. In the trace of the key, an undecided recorded order was the most frequent kind of disagreement. Two expert classifications of the same pedon agreed on the order in only 86 to 87 % of cases, and where they differed the key more often matched the later one.

With only 13 properties of the kind the SOLUS maps provide, taken as each pedon's own measurements, accuracy fell to 9.9 %. This is below the 27.6 % of the majority class: the key could not decide the recorded order in 82 % of pedons, and nearly all of these lacked attributes that SOLUS does not map. Giving back the missing groups one at a time raised accuracy by 50 points. Removing them one at a time from the full set showed what costs most:
- Munsell colour, 15.5 points (16.0 with NH4OAc base saturation, which alone cost 1.2);
- horizon designations, 11.9;
- structure, 9.9.

Clay films cost 0.3 points once designations were present, and 16.5 without them.

We also predicted the diagnostic features from 1 km covariates and applied an order rule. In ten folds of whole MLRAs this hybrid placed 52.4 % of pedons, against 55.5 % for a random forest that predicted the order directly (difference −3.1 points, −5.0 to −1.5); with exact instead of simulated probabilities the difference was −1.5 points (−3.3 to 0.2). The hybrid recalled more Andisols and had a similar balanced accuracy, but its log loss was worse under every validation, and it did not win under the rule fixed before the run.

Property maps lack what a key reads first: morphology, the horizon sequence and base saturation.

## Short summary (Copernicus, at most 500 characters)

Can soil maps be classified by the rules of Soil Taxonomy? We ran the key on 26,726 US soil profiles. On measured data it placed 60 % of profiles in the right order. With only the properties national maps hold, it placed 10 %, worse than guessing the most common order, because those maps lack soil structure, colour, horizon descriptions and base saturation. Predicting these features from environmental data and then applying a rule did not beat predicting the class directly.
