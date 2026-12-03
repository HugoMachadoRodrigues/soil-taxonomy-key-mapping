# Structured search in Scopus and Web of Science

Run on 2 Dec 2026 through University of Florida access. Searches were in titles, abstracts and keywords (Scopus `TITLE-ABS-KEY`, Web of Science Core Collection `TS=`), with no date or document-type limits. Every hit was screened by title, and by abstract when the title could be relevant. "Relevant" means one of these:
- a taxonomic key run on data;
- diagnostic horizons mapped from covariates;
- classes derived from mapped properties;
- a direct-against-indirect comparison for classes.

## Queries and counts

| # | Query | Scopus | WoS | Relevant hits not already in the review |
|---|---|---|---|---|
| Q1 | Main query, given at the end of `literature_review.md` | 44 | 27 (all also in Scopus) | piccini2019, zhi2018 |
| Q2 | `"diagnostic horizon*" AND ("digital soil mapping" OR "machine learning" OR "random forest" OR "spatial prediction")` | 12 | not run | zhi2018 (again) |
| Q3 | `("soil class*" OR "great group*" OR "reference soil group*" OR "soil type*" OR "soil order*" OR "taxonomic class*") AND (direct W/5 indirect) AND (predict* OR map*)` | 54 | not run | none (only mirzaei2024 and jafari2014, already cited) |
| Q4 | `("soil taxonomy" OR "World Reference Base" OR "WRB") AND ("automat* classif*" OR "classification algorithm" OR "expert system" OR "computer program*" OR "algorithm*" OR "software") AND ("soil profile*" OR pedon*)` | 34 | 22 (all also in Scopus) | mallah2022, sabti2026, qiu2014 |

Q1 is noisy because the term "key" alone also matches papers on species keys and "key factors". Web of Science added no record that Scopus did not have, so Q2 and Q3 were run only in Scopus.

## Already cited and found again

These papers were already in the review and turned up again in the searches: hengl2017, heung2016, brungard2015, jafari2012, jafari2014, lang2016, mirzaei2024, odgers2011b, galbraith1998a, hughes2018.

## Effect on the gap statement

- **Point 5 is reworded.** Keys have been audited against expert classes, but only on small or regional samples:
  - mallah2022 (full text read 2 Dec): an expert-weighted scoring matrix, not the Keys; diagnostic horizons are entered by the user. Tested on 36 NCSS pedons (three per order) and about 19 Iranian pedons; 64 % correct at order level on the NCSS pedons.
  - sabti2026: a tool limited to Entisols and Aridisols, tested on 309 Iraqi pedons.

  No audit of the full key on tens of thousands of pedons, with the inputs traced, was found.
- **Points 1 to 4 stand:**
  - No study maps classes by running a key on mapped properties at national scale.
  - No study measures what missing morphology costs the key.
  - No direct-against-indirect comparison for classes is national or uses spatial validation.

## Excluded with reason (examples)

- **Classes learned directly from covariates** (direct route, already represented): Asgari 2020, Ramalingam 2025, Zhu 2024, Esfandiarpour-Boroujeni 2020, Taghizadeh-Mehrjardi 2015, Turgut 2026, Rodrigues 2025.
- **Classes predicted at the profile from sensors or lab data, without a key:** Andrade 2020, Dias 2019, Huang 2023.
- **Numerical classification systems or allocation:** Wadoux 2024, Shahbazi 2018, Hughes 2018 (already cited).
- **Legend conversion or harmonisation of maps:** Guerreiro 2026, Bouhon 2011.
- **Unrelated:** species keys, soil mechanics, microbiology.
