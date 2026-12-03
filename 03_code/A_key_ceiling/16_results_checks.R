# Checks cited in the Results (section 3) that no earlier script reports.
# Usage: Rscript 16_results_checks.R   (from this folder)
# 1. Recall by order in Z12 and in each ablation run (which orders a removed group serves).
# 2. Scenario S: undecided pedons whose missing attributes are all ones SOLUS maps (or the
#    climate regimes), i.e. that a gap-free property map could have decided, against those
#    missing at least one attribute SOLUS does not map.
# 3. Scenario H: precision (user's accuracy) by predicted order and the confusion matrix.
# Writes 04_results/A_key_ceiling/summaries/summary_results_checks_*.csv
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; out <- file.path(res, "summaries")
rd <- function(f) { d <- fread(cmd = sprintf("gunzip -c '%s'", f), colClasses = list(character = "pedon_key"))
  d[, `:=`(ref_order = tolower(trimws(ref_order)), pred_order = tolower(trimws(pred_order)))]; setkey(d, pedon_key); d }

# 1. ablation recall by order
ab <- c(Z12 = file.path(res, "per_pedon/kssl_scenarios_part_Z12.csv.gz"),
        setNames(list.files(file.path(res, "ablation"), "^kssl_scenarios_part_Z12_no_.*\\.csv\\.gz$", full.names = TRUE), NULL))
names(ab)[-1] <- sub("kssl_scenarios_part_Z12_(no_.*)\\.csv\\.gz", "\\1", basename(ab[-1]))
R <- rbindlist(lapply(names(ab), function(s) rd(ab[[s]])[, .(run = s, n = .N, recall = round(100 * mean(pred_order == ref_order), 1)), by = ref_order]))
rec <- dcast(R, ref_order + n ~ run, value.var = "recall"); setcolorder(rec, c("ref_order", "n", "Z12"))
fwrite(rec[order(-n)], file.path(out, "summary_results_checks_ablation_recall.csv")); print(rec[order(-n)])

# 2. what blocks the undecided pedons of S
solus <- c("clay_pct","silt_pct","sand_pct","oc_pct","ph_h2o","cec_cmol","caco3_pct","caso4_pct","ec_dS_m",
           "bulk_density_g_cm3","texture_class_usda","top_cm","bottom_cm","site$soil_temperature_regime","site$soil_moisture_regime")
S <- rd(file.path(res, "per_pedon/kssl_scenarios_part_S.csv.gz"))[err_type == "ref_undecided_missing"]
S[, a := strsplit(err_detail, ";")]
S[, kind := vapply(a, function(x) if (all(x %in% solus)) "only attributes SOLUS maps (or climate)" else "at least one attribute SOLUS does not map", "")]
k2 <- S[, .N, by = kind][, share := round(100 * N / sum(N), 1)]
fwrite(k2, file.path(out, "summary_results_checks_S_undecided.csv")); print(k2)

# 3. precision in H and confusion matrix
H <- rd(file.path(res, "per_pedon/kssl_scenarios_part_H.csv.gz"))
pr <- H[, .(assigned = .N, correct = sum(pred_order == ref_order)), by = pred_order][, precision := round(100 * correct / assigned, 1)][order(-assigned)]
fwrite(pr, file.path(out, "summary_results_checks_H_precision.csv")); print(pr)
cm <- dcast(H[, .N, by = .(ref_order, pred_order)], ref_order ~ pred_order, value.var = "N", fill = 0)
fwrite(cm, file.path(out, "summary_results_checks_H_confusion.csv")); print(cm)
