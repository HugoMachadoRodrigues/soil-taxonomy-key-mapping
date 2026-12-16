# Title and abstract

**Title:** Attributes needed to classify soils with Soil Taxonomy from soil property maps in the conterminous United States

## Core Ideas

- The Keys to Soil Taxonomy placed 60% of 26,726 US pedons in their recorded order when given full measured data.
- With only the properties that national soil maps hold, the key could not decide the order for 82% of pedons.
- Losing Munsell color, horizon designations or structure cost the key more accuracy than any other attribute group.
- Predicting diagnostic horizons and then applying a rule did not beat predicting the soil order directly.
- Property maps would need morphology and base saturation before a taxonomic key could run on them.

## Abstract

Soil class maps are usually learned from covariates rather than derived with a taxonomic key, because national maps hold soil properties while keys also read morphology. We keyed 26,726 pedons of the US soil characterization database with the R package soilKey under nested scenarios of the attributes the Keys to Soil Taxonomy may read. With laboratory data, field descriptions and soil climate regimes derived from climate normals, the key placed 60.0% of pedons in their recorded order (95% interval, 56.8–63.2%), but only by moving past tests it could not decide for lack of data; stopping at the first undecided test gave a conclusive order for 7.1% of pedons. Two expert classifications of the same pedon agreed on the order for 86 to 87% of pedons. With only 13 properties of the kind national property maps hold, measured in each pedon, accuracy fell to 9.9%, below the 27.6% of the majority class, because the key could not decide the recorded order in 82% of pedons. Removing Munsell color cost 15.5 percentage points of accuracy, horizon designations 11.9 and structure 9.9. Predicting diagnostic features from covariates and then keying them placed 52.4% of pedons with whole major land resource areas left out, against 55.5% for a random forest that predicted the order directly. Property maps lack what the key reads first: morphology, the horizon sequence and base saturation.

## Plain Language Summary

Soil maps of the United States now show properties such as texture and carbon, but soil classes are defined by a key of rules that also reads features seen in the field, such as color, structure and the sequence of horizons. We ran this key on nearly 27,000 described and sampled soil profiles to see how often it reproduces the class recorded by soil scientists, and what happens when it can read only the properties that national maps contain. With all the data, the key matched the recorded order for six profiles in ten. With map-type properties alone, it could rarely reach a decision, because the attributes it needs first are not mapped. Predicting the inputs of the key and then applying it did not give better class maps than predicting the class directly. Soil color, horizon sequence, structure and base saturation would have to be mapped before soil classes could be derived from property maps.

## Abbreviations

AI, aridity index; AUC, area under the receiver operating characteristic curve; BA, balanced accuracy; BS, base saturation; BSS, Brier skill score; CEC, cation exchange capacity; COLE, coefficient of linear extensibility; KSSL, Kellogg Soil Survey Laboratory; LL, log loss; MAAT, mean annual air temperature; MAST, mean annual soil temperature; MLRA, major land resource area; MSST, mean summer soil temperature; NASIS, National Soil Information System; NCSS, National Cooperative Soil Survey; NH4OAc, ammonium acetate; PET, potential evapotranspiration; PRISM, Parameter-elevation Regressions on Independent Slopes Model; SMR, soil moisture regime; SOLUS, Soil Landscapes of the United States; SSURGO, Soil Survey Geographic Database; WRB, World Reference Base for Soil Resources.
