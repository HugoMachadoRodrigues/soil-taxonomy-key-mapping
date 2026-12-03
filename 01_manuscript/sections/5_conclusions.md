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
