# Direct vs hybrid: design fixed before any result (2026-12-01)

Question: does a taxonomic rule help a model extrapolate to regions without data?

Points: KSSL/NASIS pedons (CONUS) with recorded diagnostic features, MLRA, climate and
1 km covariates. Label: order of the sampled pedon. SOLUS, SSURGO and STATSGO are not
covariates (fitted to, or drawn with, these pedons). Same rows and covariates for all models.

- direct: probability random forest, covariates -> order
- hybrid_chain: covariates -> recorded diagnostics (organic, spodic, andic, slickensides,
  argillic/kandic/natric, mollic, other subsurface/epipedon, low base saturation given argillic),
  classifier chain, 25 joint draws, each keyed by a fixed first-match order rule; aridic regime
  from PRISM (fixed rule, not fitted)
- hybrid_indep: the same without the chain (independent diagnostics)
- ceiling: the rule applied to the recorded diagnostics (no spatial prediction)

Simplified: an order rule with diagnostics, not the full soilKey key; no SOLUS property layers.
Low base saturation comes from the soilKey key run on measured data (scenario H).

Validation, 10 folds each: random (grouped by location), whole MLRAs left out, and 10
geographic clusters left out.

Primary: whole MLRAs left out, hybrid_chain - direct, accuracy and log loss, 95 % CI by
bootstrap of MLRAs. The hybrid "wins" if the CI of either excludes 0 in its favour and the
other is not significantly worse. Secondary: geographic clusters, balanced accuracy, kappa.
Extrapolation hypothesis: the (hybrid - direct) difference improves from random to MLRA to cluster.

Amended before the full run, for time (machine load > 500): 150 trees and 25 draws. One smoke
fold (MLRA fold 1, 50 trees, 10 draws) had been seen: direct 0.492, chain 0.425, indep 0.427.

## Amendment v2 (2026-12-01): pedons with unreliable coordinates removed

Figure 1 showed 1,190 pedons at two points 15 m apart in Columbia, Missouri, with many
different recorded MLRAs (a default coordinate), plus 13 points outside CONUS. 821 of them
were in this test, in MLRA folds 2, 3, 4, 7 and 10 and cluster fold 7. Their covariates and
climate are those of Columbia, not of the site.

v1 was stopped after all MLRA and cluster folds and 1 random fold. Its result (MLRA,
chain - direct: -2.57 pts [-4.31, -1.01]; log loss +0.175 [+0.124, +0.240]) is kept in
`04_results/B_direct_vs_hybrid/v1_with_coordinate_stacks/` as a sensitivity analysis. v2 drops the pedons in
`coordinate_flags.csv` from training and testing; folds are assigned on the full set exactly
as in v1 and the flagged rows are dropped afterwards, so every other pedon keeps its fold.
Models, settings, seeds and the win rule are unchanged. v2 is the primary analysis:
12,660 pedons, 247 MLRAs.

## Amendment v3 (2026-12-02): official covariates

`covariates_1km.tif` (from the autoRA_US project) is not an official product, so it is replaced
by official layers on the same 1 km grid (EPSG:5070), built by `00_official_covariates.R`:
USGS GMTED2010 30 arc-second mean elevation (terrain derived from it as before), Annual NLCD 2021
land cover (majority class), USGS SGMC v1.1 generalized lithology (33 classes), and MODIS MOD13A3
monthly EVI averaged over 2016-2020. PRISM climate is unchanged. Rows, folds, models, settings,
seeds and the win rule are unchanged; only the covariate values change. The official layers leave
210 more pedons with complete covariates; they are not added, and the rows and fold columns are
taken from v2 (`02_test.R`), because adding them would change the random fold draw for every pedon. v3 becomes the primary
analysis; v2 (same pedons, unofficial covariates) is kept as a sensitivity analysis.


Result of v3 (2026-12-02, `04_results/B_direct_vs_hybrid/summary_v3.txt`): chain - direct under whole
MLRAs, accuracy -3.10 points [-4.99, -1.46], log loss +0.194 [+0.140, +0.256]; the hybrid does not win.
v2 gave -2.85 [-4.67, -1.08] and +0.194 [+0.143, +0.253]. The console log of v3 kept only the first five
folds; the per-fold accuracies were recomputed from `folds/*.rds` and appended to `run_v3.log`.
