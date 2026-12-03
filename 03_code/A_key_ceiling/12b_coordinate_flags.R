# Pedons whose coordinates cannot be right. Usage: Rscript 12b_coordinate_flags.R   (from this folder)
# shared: two points 15 m apart at 38.967 N, 92.345 W (Columbia, Missouri) hold pedons of many recorded MLRAs.
# outside: in Canada or 39 km or more offshore in the Gulf (found on the map; islands were kept).
suppressMessages(library(data.table)); setDTthreads(1)
a <- fread(cmd = "gunzip -c ../../02_data/derived/sites.csv.gz", select = c("pedon_key", "lon", "lat"))
a[, n := .N, by = .(lat, lon)]
out <- c(9814, 9816, 70559, 14263, 75132, 75133, 75134, 75135, 75137, 75139, 75140, 75142, 75164)
f <- rbind(a[n >= 20 & lat > 38.96 & lat < 38.975 & lon > -92.35 & lon < -92.34, .(pedon_key, reason = "shared")], a[pedon_key %in% out, .(pedon_key, reason = "outside")])
stopifnot(!anyDuplicated(f$pedon_key), all(out %in% f$pedon_key))
fwrite(f, "../../02_data/derived/coordinate_flags.csv"); print(f[, .N, by = reason])
b <- readRDS("../../02_data/derived/test_data.rds"); cat("of these in test B:", sum(f$pedon_key %in% b$pedon_key), "\n"); print(f[pedon_key %in% b$pedon_key, .N, by = reason])
