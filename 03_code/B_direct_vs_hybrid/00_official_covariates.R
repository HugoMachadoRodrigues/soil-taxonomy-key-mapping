# Official 1 km covariates for the direct-vs-hybrid test (amendment v3: replaces covariates_1km.tif,
# which was not an official product). Usage: Rscript 00_official_covariates.R   (from this folder)
# Grid: EPSG:5070, 1000 m, the same extent as before, so terrain derivatives are comparable.
# Sources (02_data/raw/official/, see 02_data/README.md):
#   elevation  USGS GMTED2010, 30 arc-second mean (mn30_grd)            -> average
#   landcover  Annual NLCD 2021, CONUS, Collection 1 v1 (30 m)           -> mode (majority class)
#   geology    USGS SGMC v1.1, GENERALIZED_LITH (33 classes)             -> class at the cell centre
#   evi        MODIS MOD13A3.061 monthly 1 km EVI, 2016-2020 (AppEEARS)  -> mean of all months
suppressMessages({library(terra); library(data.table)}); terraOptions(progress = 0)
O <- "../../02_data/raw/official"; D <- "../../02_data/derived"; tmp <- tempfile("cov"); dir.create(tmp)
te <- c(-2355752.215, 269672.920, 2258247.785, 3172672.920)
warp <- function(src, dst, r, extra = "") {
  cmd <- sprintf("gdalwarp -q -overwrite -t_srs EPSG:5070 -te %s -tr 1000 1000 -r %s -multi -wo NUM_THREADS=4 %s '%s' '%s'",
                 paste(te, collapse = " "), r, extra, src, dst)
  stopifnot(system(cmd) == 0); rast(dst)
}
elev <- warp(file.path(O, "mn30_grd/mn30_grd"), file.path(tmp, "elev.tif"), "average")
lc <- warp(list.files(file.path(O, "Annual_NLCD_LndCov_2021_CU_C1V1"), "\\.tif$", full.names = TRUE)[1],
           file.path(tmp, "lc.tif"), "mode", "-srcnodata 250 -dstnodata 0")

# geology: integer code per generalized lithology, recorded in a lookup table
G <- file.path(O, "USGS_SGMC_Geodatabase/USGS_SGMC_Geodatabase/USGS_StateGeologicMapCompilation_ver1.1.gdb")
cls <- fread(cmd = sprintf("ogrinfo -ro -q '%s' -dialect sqlite -sql \"SELECT DISTINCT GENERALIZED_LITH g FROM SGMC_Geology\" | grep ' g (String) = ' | sed 's/.* = //'", G),
             header = FALSE, sep = "\t", col.names = "lith")[order(lith)]
cls[, code := .I]; fwrite(cls, file.path(D, "covariates_official_geology_codes.csv"))
case <- paste(sprintf("WHEN GENERALIZED_LITH = '%s' THEN %d", gsub("'", "''", cls$lith), cls$code), collapse = " ")
geo <- file.path(tmp, "geo.tif")
stopifnot(system(sprintf("gdal_rasterize -q -a_srs EPSG:5070 -te %s -tr 1000 1000 -ot Int16 -a_nodata 0 -init 0 -a code -dialect sqlite -sql \"SELECT Shape, CASE %s END AS code FROM SGMC_Geology\" '%s' '%s'",
                         paste(te, collapse = " "), case, G, geo)) == 0)
geo <- rast(geo)

# EVI: MODIS scale factor 0.0001, fill -3000; mean over 2016-2020
ev <- list.files(file.path(O, "evi"), "EVI.*\\.tif$", full.names = TRUE, recursive = TRUE)
stopifnot(length(ev) >= 60)
e <- mean(rast(ev), na.rm = TRUE)   # fill value -3000 is the declared nodata
if (global(e, "max", na.rm = TRUE)[1, 1] > 10) e <- e * 1e-4    # apply the scale factor only if terra did not
writeRaster(e, file.path(tmp, "evi_ll.tif"), overwrite = TRUE)
evi <- warp(file.path(tmp, "evi_ll.tif"), file.path(tmp, "evi.tif"), "average")

S <- c(elev, evi, geo, lc); names(S) <- c("Elevation", "EVI", "Geology", "Land_Cover")
writeRaster(S, file.path(D, "covariates_official_1km.tif"), overwrite = TRUE, gdal = "COMPRESS=DEFLATE")
cat("EVI files:", length(ev), "\n"); print(global(S, c("min", "max", "notNA")))
