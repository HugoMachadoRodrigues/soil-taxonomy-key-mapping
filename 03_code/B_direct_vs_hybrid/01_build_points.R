# Points, covariates and recorded diagnostics for the direct-vs-hybrid test.
# No SOLUS, no SSURGO/STATSGO layers: they were fitted to (or drawn with) these pedons.
suppressMessages({library(terra); library(data.table); library(sf)})
setDTthreads(1); terraOptions(progress = 0)
# run from this folder
W <- normalizePath("../.."); H <- path.expand("~")
K <- normalizePath("../../02_data/raw")
COV <- "../../02_data/derived/covariates_official_1km.tif"   # official layers (v3), from 00_official_covariates.R
q <- function(db, sql, nm) fread(cmd = sprintf("sqlite3 -noheader -csv 'file:%s?mode=ro&immutable=1' \"%s\"", file.path(K, db), sql), header = FALSE, col.names = nm)

h <- fread(cmd = sprintf("gunzip -c '%s'", file.path(W, "04_results/A_key_ceiling/per_pedon/kssl_scenarios_part_H.csv.gz")),
           select = c("pedon_key","ref_order","pred_order","mlra","lat","lon"))
cl <- fread(file.path(W, "02_data/derived/kssl_climate_regimes.csv"),
            select = c("pedon_key","smr_clim_hg","ai_hg"))
lk <- unique(q("ncss_labdata.gpkg", "select pedon_key, peiid from lab_combine_nasis_ncss where peiid is not null", c("pedon_key","peiid")))
h[, n := .N, by = pedon_key]; stopifnot(all(h$n == 1)); h[, n := NULL]
d <- merge(h, cl, by = "pedon_key")
d <- merge(d, lk[!duplicated(pedon_key)], by = "pedon_key", all.x = TRUE)

f <- q("NASIS_Morphological_09142021.sqlite", "select peiidref as peiid, featkind, featdept, featdepb from pediagfeatures where featkind is not null and featkind <> ''", c("peiid","featkind","featdept","featdepb"))
has <- function(k) f[featkind %in% k, unique(peiid)]
f[, th := featdepb - featdept]
flag <- list(
  mollic = "Mollic epipedon", umbric = "Umbric epipedon", argillic = c("Argillic horizon"),
  kandic = "Kandic horizon", natric = "Natric horizon", spodic = c("Spodic horizon","Spodic materials"),
  andic = "Andic soil properties", slick = "Slickensides", cambic = "Cambic horizon",
  calcic = c("Calcic horizon","Petrocalcic horizon"), gypsic = c("Gypsic horizon","Petrogypsic horizon"),
  duripan = "Duripan", fragipan = "Fragipan", salic = "Salic horizon", oxic = "Oxic horizon",
  histic = c("Histic epipedon","Folistic epipedon"))
for (n in names(flag)) d[, (n) := as.integer(peiid %in% has(flag[[n]]))]
org <- f[featkind %in% c("Sapric soil materials","Hemic soil materials","Fibric soil materials"), .(th = sum(th, na.rm = TRUE)), by = peiid]
d[, organic := as.integer(peiid %in% org[th >= 40, peiid])]
d[, has_diag := peiid %in% f$peiid]

# terrain from the 1 km DEM, plus the other non-soil layers
r <- rast(COV); dem <- r[["Elevation"]]
slp <- terrain(dem, "slope", unit = "degrees"); rgh <- terrain(dem, "TRI")
foc <- function(w) focal(dem, w = w, fun = "mean", na.rm = TRUE)
m5 <- foc(5); m21 <- foc(21)
sd11 <- focal(dem, w = 11, fun = "sd", na.rm = TRUE)
S <- c(dem, slp, rgh, dem - m5, dem - m21, sd11, r[["EVI"]], r[["Geology"]], r[["Land_Cover"]])
names(S) <- c("elev","slope","tri","tpi5","tpi21","relief11","evi","geology","landcover")
v <- vect(as.data.frame(d[, .(lon, lat)]), geom = c("lon","lat"), crs = "EPSG:4326")
d <- cbind(d, as.data.table(extract(S, project(v, crs(S)), ID = FALSE)))
xy <- crds(project(v, "EPSG:5070")); d[, `:=`(x = xy[,1], y = xy[,2])]

PR <- list.files(file.path(W, "02_data/prism"), "avg_30y.tif$", recursive = TRUE, full.names = TRUE)
for (vv in c("tmean","ppt","tmin","tmax")) {
  p <- rast(sort(grep(sprintf("prism_%s_us_25m_2020(0[1-9]|1[0-2])_", vv), PR, value = TRUE)))
  stopifnot(nlyr(p) == 12); m <- as.data.table(extract(p, project(v, crs(p)), ID = FALSE))
  setnames(m, sprintf("%s_%02d", vv, 1:12))
  if (vv %in% c("tmean","ppt")) d <- cbind(d, m) else
    d[, (paste0(vv, c("_jan","_jul"))) := list(m[[1]], m[[7]])]
}
saveRDS(d, file.path(W, "02_data/derived/points.rds"))
cat("rows", nrow(d), " with diagnostics", sum(d$has_diag), " peiid", sum(!is.na(d$peiid)), "\n")
cat("diag & mlra & climate & cov:", nrow(d[has_diag & !is.na(mlra) & smr_clim_hg != "" & !is.na(elev)]), "\n")
print(d[has_diag == TRUE, .N, by = ref_order][order(-N)])
print(colSums(d[has_diag == TRUE, names(flag), with = FALSE])); print(sum(d[has_diag==TRUE]$organic))
print(sapply(d, function(z) sum(is.na(z)))[sapply(d, function(z) any(is.na(z)))])
