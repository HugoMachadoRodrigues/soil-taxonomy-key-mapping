# Pre-submission review (December 2026): KSSL records MLRAs of earlier editions, and 46 of
# the 247 codes of test B are not in the v5.2 polygons. Overlay every test pedon on the v5.2
# polygons and check whether a contemporary MLRA is split between training and test folds
# of the whole-MLRA validation. Writes 04_results/B_direct_vs_hybrid/mlra_v52_overlay.csv
# (pedon, historical MLRA key and symbol, v5.2 symbol, fold) and prints the summary.
# Run from this folder.
suppressMessages({library(data.table); library(sf)}); sf_use_s2(FALSE)
d <- readRDS("../../04_results/B_direct_vs_hybrid/test_data.rds")
con <- DBI::dbConnect(RSQLite::SQLite(), file.path(Sys.getenv("KSSL_RAW", "../../02_data/raw"), "ncss_labdata.gpkg"))
ar <- as.data.table(DBI::dbGetQuery(con, "SELECT area_key, area_type, area_code AS area_symbol FROM lab_area")); DBI::dbDisconnect(con)
d[, mlra_sym := ar$area_symbol[match(mlra, ar$area_key)]]
m <- st_make_valid(st_read("../../02_data/raw/official/MLRA_52_2022/MLRA_52.shp", quiet = TRUE))
p <- st_as_sf(d[, .(pedon_key, lon, lat)], coords = c("lon", "lat"), crs = 4326)
p <- st_transform(p, st_crs(m))
j <- st_join(p, m[, "MLRARSYM"], join = st_within)
j <- as.data.table(st_drop_geometry(j))[!duplicated(pedon_key)]
d[, v52 := j$MLRARSYM[match(pedon_key, j$pedon_key)]]
o <- d[, .(pedon_key, mlra, mlra_sym, v52, f_mlra)]
fwrite(o, "../../04_results/B_direct_vs_hybrid/mlra_v52_overlay.csv")
cat("pedons", nrow(o), "; outside every v5.2 polygon", sum(is.na(o$v52)), "\n")
cat("historical codes", uniqueN(o$mlra), "; not a v5.2 symbol", uniqueN(o[!mlra_sym %in% m$MLRARSYM]$mlra), "\n")
cat("historical symbol equals the v5.2 polygon the pedon lies in:", round(100 * mean(o$mlra_sym == o$v52, na.rm = TRUE), 1), "% of pedons\n")
s <- o[!is.na(v52), .(n = .N, folds = uniqueN(f_mlra), top = max(table(f_mlra)) / .N), by = v52]
cat("v5.2 MLRAs with test pedons", nrow(s), "; split over 2+ folds", sum(s$folds > 1),
    "; pedons in split MLRAs", sum(s[folds > 1]$n), "(", round(100 * sum(s[folds > 1]$n) / sum(s$n), 1), "% )\n")
o[, minority := !is.na(v52) & f_mlra != as.integer(names(which.max(table(f_mlra)))), by = v52]
cat("pedons whose fold differs from the main fold of their v5.2 MLRA:", sum(o$minority), "(",
    round(100 * mean(o$minority), 1), "% )\n")
