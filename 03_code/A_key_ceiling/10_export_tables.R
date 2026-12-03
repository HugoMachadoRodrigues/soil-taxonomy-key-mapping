# Flat copies of the panels (R6 objects in .rds): one site table and one horizon table.
# Usage: Rscript 10_export_tables.R   (from this folder)
suppressMessages(library(data.table)); setDTthreads(1)
out <- "../../02_data/derived"; ch <- Sys.glob("../../02_data/panels/chunks/c*/kssl_panel.rds")
H <- list(); S <- list()
for (f in ch) {
  p <- readRDS(f); n <- p$nasis
  flat <- function(s) as.data.table(lapply(s, function(v) if (length(v) == 1 && is.atomic(v)) v else NA))
  S[[f]] <- rbindlist(lapply(n, function(x) flat(x$site[c("id", "lon", "lat", "country")[c("id", "lon", "lat", "country") %in% names(x$site)]])), fill = TRUE)
  H[[f]] <- rbindlist(lapply(n, function(x) cbind(pedon_key = x$site$id, as.data.table(x$horizons))), fill = TRUE)
  rm(p, n); gc(verbose = FALSE); cat(f, nrow(S[[f]]), nrow(H[[f]]), "\n")
}
H <- rbindlist(H, fill = TRUE); S <- rbindlist(S, fill = TRUE); setnames(S, "id", "pedon_key")
H <- H[, names(H)[!vapply(H, function(z) all(is.na(z)), NA)], with = FALSE]
fwrite(H, file.path(out, "horizons.csv.gz")); fwrite(S, file.path(out, "sites.csv.gz"))
cat("horizons", dim(H), " sites", dim(S), "unique", uniqueN(S$pedon_key), "\n"); writeLines(names(H), file.path(out, "horizons_columns.txt"))
