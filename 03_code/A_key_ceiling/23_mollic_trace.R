# Trace of the key for the recorded Mollisols that scenario H keyed as Alfisols and whose NASIS
# record holds a mollic epipedon (the 681 pedons of expert_labels_mollic.csv): was the Mollisol
# test undecided, and for want of which attributes, or did it fail?
# Usage: Rscript 23_mollic_trace.R   (from this folder; after 21_expert_labels.R, which caches the labels)
# Writes 04_results/A_key_ceiling/summaries/expert_labels_mollic_trace.csv.
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; RAW <- Sys.getenv("KSSL_RAW", "../../02_data/raw")
h <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_H.csv.gz'", res), colClasses = list(character = "pedon_key"))
m <- fread("../../02_data/derived/kssl_reference_labels.csv.gz", colClasses = list(character = "pedon_key"))
x <- merge(h[ref_order == "Mollisols" & pred_order == "Alfisols"], m[, .(pedon_key, peiid)], by = "pedon_key")
nas <- DBI::dbConnect(RSQLite::SQLite(), file.path(RAW, "NASIS_Morphological_09142021.sqlite"))
mol <- unique(DBI::dbGetQuery(nas, "SELECT DISTINCT peiidref AS peiid FROM pediagfeatures WHERE featkind = 'Mollic epipedon'")$peiid)
DBI::dbDisconnect(nas)
x <- x[peiid %in% mol]; stopifnot(nrow(x) == 681)
x[, missing := fifelse(err_type == "ref_undecided_missing", fifelse(is.na(err_detail) | err_detail == "", "none listed", err_detail), NA_character_)]
out <- x[, .N, by = .(err_type, missing)][order(err_type, -N)]
fwrite(out, file.path(res, "summaries/expert_labels_mollic_trace.csv")); print(out)
