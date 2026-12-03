# Data

## raw: frozen copies of the sources

| File | Source | Note |
|---|---|---|
| `ncss_labdata.gpkg` | USDA-NRCS NCSS Lab Data Mart (KSSL), file dated 2023-01-13 | the online version changes over time, hence the copy |
| `NASIS_Morphological_09142021.sqlite` | USDA-NRCS NASIS morphological snapshot, 2021-09-14 | same |
| `covariates_1km.tif` | 1 km stack from the autoRA_US project | **not official**; used only in test B v1 and v2, kept for the sensitivity analysis. Replaced by the official layers below (v3) |

`../02_data/prism`: PRISM Climate Group, 1991-2020 monthly normals, 4 km (ppt, tmean, tmin, tmax), <https://ftp.prism.oregonstate.edu/normals/us/4km/>. Terms of use (<https://prism.oregonstate.edu/terms/>, checked 2 Dec 2026): the data may be freely reproduced and redistributed, so they can be deposited with the code. Any description must state the name, URL and access date, e.g. "PRISM Group, Oregon State University, https://prism.oregonstate.edu, accessed 1 Dec 2026". The group keeps ownership; the data are provided as is. Map graphics made by PRISM need their copyright notice, but our figures do not reproduce them.

## raw/official: official layers (downloaded 2 Dec 2026)

| Folder | Source | Use |
|---|---|---|
| `mn30_grd` | USGS GMTED2010, 30 arc-second mean elevation (edcintl.cr.usgs.gov) | elevation and terrain, test B |
| `Annual_NLCD_LndCov_2021_CU_C1V1` | Annual NLCD 2021 land cover, CONUS, Collection 1 v1 (MRLC / USGS) | land cover, test B |
| `USGS_SGMC_Geodatabase` | USGS State Geologic Map Compilation v1.1 (ScienceBase 5888bf4fe4b05ccb964bab9d) | generalized lithology, test B |
| `evi` | MODIS MOD13A3.061 monthly 1 km EVI, 2016-2020, from NASA AppEEARS (downloaded by the author) | EVI, test B |
| `MLRA_52_2022` | USDA-NRCS MLRA v5.2 (Agriculture Handbook 296, 2022) | boundaries drawn in figures 1 and 5 |

`../derived/covariates_official_1km.tif` is built from these by `03_code/B_direct_vs_hybrid/00_official_covariates.R`; geology codes in `covariates_official_geology_codes.csv`.

SOLUS, SSURGO and STATSGO are not covariates, to keep the validation clean.

## panels

`chunks/c01` to `c09`: the 26,726 pedons as `PedonRecord` objects (R, soilKey 0.9.450). `glossic_rerun`: the 3,239 pedons the glossic test can reach, with the pedon list of each scenario in `keys/`. The NASIS attributes added in scenarios Z2 to Z12 are read from `raw/` at run time.

## derived

| File | Contents |
|---|---|
| `sites.csv.gz`, `horizons.csv.gz` | the same pedons as flat tables; columns in `horizons_columns.txt` |
| `kssl_climate_regimes.csv` | soil moisture and temperature regimes from PRISM |
| `points.rds` | pedons with diagnostics and covariates (test B) |
| `test_data.rds` | the 13,481 pedons of test B with the validation folds |

### Columns of `points.rds` and `test_data.rds`

| Column | Meaning |
|---|---|
| `pedon_key`, `peiid` | KSSL and NASIS identifiers |
| `ref_order`, `pred_order` | order of the sampled pedon; order keyed by soilKey, scenario H |
| `mlra` | MLRA identifier in the KSSL database |
| `lon`, `lat`, `x`, `y` (or `north`) | coordinates, WGS 84 and EPSG:5070 |
| `smr_clim_hg`, `ai_hg` | moisture regime and aridity index, Hargreaves PET |
| `mollic` ... `histic`, `organic` | 1 if NASIS records the feature |
| `has_diag` | pedon has any recorded diagnostic feature |
| `elev`, `slope`, `tri`, `tpi5`, `tpi21`, `relief11`, `evi`, `geology`, `landcover` | 1 km covariates |
| `tmean_*`, `ppt_*`, `tmin_*`, `tmax_*` | PRISM normals |
| `argi`, `incep`, `low`, `arid`, `ceiling` | derived in `02_test.R` |
| `f_random`, `f_mlra`, `f_cluster` | validation folds |

### Per-pedon results (`04_results/A_key_ceiling/per_pedon`)

`scenario`, `pedon_key`, reference (`ref_*`) and keyed (`pred_*`) taxa, `provisional`, `err_type`, `err_detail` (missing attributes), `smr_oracle`, `str_oracle`, `mlra`, `state`, `lat`, `lon`.
