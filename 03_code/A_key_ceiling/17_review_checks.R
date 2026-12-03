# Checks asked for by the pre-submission review (December 2026), from stored outputs only.
# Run from this folder. Writes 04_results/A_key_ceiling/summaries/review_*.csv and prints them.
#  1. abstention: keying stops when an order before the first one that passes is undecided;
#     share of pedons with a conclusive decision and accuracy among them (all scenarios with traces)
#  2. denominators of the suborder and great-group accuracies, with a missing prediction
#     counted as wrong, and the reference names that are not taxa of the 13th edition
#  3. soil climate regimes from PRISM against the regimes of the recorded classification
#  4. scenario H on the 12,660 pedons of test B, and the order shares of both panels
suppressMessages(library(data.table)); setDTthreads(2)
RA <- "../../04_results/A_key_ceiling"; SUM <- file.path(RA, "summaries")
pp <- function(s) fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", RA, s),
                        colClasses = list(character = "pedon_key"))
KEY <- c(GE = "Gelisols", HI = "Histosols", SP = "Spodosols", AD = "Andisols", OX = "Oxisols", VE = "Vertisols",
         AS = "Aridisols", UT = "Ultisols", MO = "Mollisols", AF = "Alfisols", IN = "Inceptisols", EN = "Entisols")

## 1. abstention, from the key traces (chunk order = order of the per-pedon files)
# skip: orders whose undecided test does not stop the walk (relaxed rule: Gelisols and Oxisols, with 3 and no
# reference pedons in the panel)
walk <- function(tr, skip = character(0)) {   # first order that passes; was an earlier one undecided?
  for (k in names(KEY)) { t <- tr[[k]]; if (is.null(t)) next
    if (isTRUE(t$passed)) return(c(KEY[[k]], "conclusive"))
    if (is.na(t$passed) && !k %in% skip) return(c(NA, "abstain")) }
  c(NA, "abstain")
}
# pedon keys of each chunk in panel order (= trace order): the ablation chunk files keep it
ids <- unlist(lapply(sprintf("%s/ablation/chunks/c%02d/kssl_scenarios_part_Z12_no_bscol.csv", RA, 1:9),
                     function(f) fread(f, select = "pedon_key", colClasses = "character")$pedon_key))
# the trace of a scenario in a chunk: the first trace file of that chunk that holds it
# (S of chunk c03 was lost and rerun: traces/c03/kssl_traces_S.rds)
TRN <- list()
get_tr <- function(c, s) {
  for (f in list.files(sprintf("%s/traces/%s", RA, c), "^kssl_traces.*[.]rds$", full.names = TRUE)) {
    if (is.null(TRN[[f]])) TRN[[f]] <<- names(readRDS(f))
    if (s %in% TRN[[f]]) return(readRDS(f)[[s]])
  }
  stop("no trace of ", s, " in ", c)
}
tf <- c("A", "B", "C", "G", "H", "S", "U", "T", "Z12")
has_all <- vapply(tf, function(s) all(vapply(sprintf("c%02d", 1:9), function(c) !inherits(try(get_tr(c, s), silent = TRUE), "try-error"), NA)), NA)
if (any(!has_all)) cat("no traces in every chunk, skipped:", tf[!has_all], "\n")
tf <- tf[has_all]
ab <- rbindlist(lapply(tf, function(s) {
  tr <- unlist(lapply(sprintf("c%02d", 1:9), get_tr, s = s), recursive = FALSE)
  d <- pp(s); stopifnot(length(tr) == nrow(d), length(ids) == nrow(d)); d <- d[match(ids, pedon_key)]
  first <- vapply(tr, function(t) walk(t, names(KEY))[1], "")   # first order that passes
  stopifnot(mean(first == d$pred_order, na.rm = TRUE) > 0.99)  # alignment check
  rbindlist(lapply(list(strict = character(0), relaxed = c("GE", "OX")), function(sk) {
    w <- t(vapply(tr, walk, character(2), skip = sk)); ok <- w[, 2] == "conclusive"
    data.table(scenario = s, rule = if (length(sk)) "relaxed" else "strict", pedons = nrow(d),
               acc_all = round(100 * mean(d$pred_order == d$ref_order), 1),
               conclusive_pct = round(100 * mean(ok), 1),
               acc_conclusive = round(100 * mean(d$pred_order[ok] == d$ref_order[ok]), 1),
               majority_conclusive = round(100 * max(table(d$ref_order[ok])) / sum(ok), 1),
               undecided_first_stop = paste(names(sort(-table(vapply(tr[!ok], function(t) {
                 for (k in names(KEY)) { z <- t[[k]]; if (!is.null(z) && is.na(z$passed) && !k %in% sk) return(k) }; NA_character_ }, "")))[1:3]), collapse = ","))
  }))
}))
fwrite(ab, file.path(SUM, "review_abstention.csv")); cat("\n== abstention\n"); print(ab)

## 2. suborder and great-group denominators
norm <- function(x) { x <- tolower(trimws(x)); x[x %in% c("", "na")] <- NA; x }
gg13 <- if (requireNamespace("SoilTaxonomy", quietly = TRUE)) {
  e <- new.env(); utils::data("ST_unique_list", package = "SoilTaxonomy", envir = e); tolower(e$ST_unique_list$greatgroup)
} else NULL
den <- rbindlist(lapply(c("A", "B", "H", "S", "Z12"), function(s) {
  d <- pp(s)[, lapply(.SD, norm), .SDcols = c("ref_suborder", "pred_suborder", "ref_gg", "pred_gg")]
  data.table(scenario = s,
    ref_suborder_n = sum(!is.na(d$ref_suborder)), pred_suborder_missing = sum(!is.na(d$ref_suborder) & is.na(d$pred_suborder)),
    suborder_acc_published = round(100 * mean(d$ref_suborder == d$pred_suborder, na.rm = TRUE), 1),
    suborder_acc_missing_wrong = round(100 * sum(d$ref_suborder == d$pred_suborder, na.rm = TRUE) / sum(!is.na(d$ref_suborder)), 1),
    ref_gg_n = sum(!is.na(d$ref_gg)), pred_gg_missing = sum(!is.na(d$ref_gg) & is.na(d$pred_gg)),
    gg_acc_published = round(100 * mean(d$ref_gg == d$pred_gg, na.rm = TRUE), 1),
    gg_acc_missing_wrong = round(100 * sum(d$ref_gg == d$pred_gg, na.rm = TRUE) / sum(!is.na(d$ref_gg)), 1),
    ref_gg_not_in_13th = if (is.null(gg13)) NA_integer_ else sum(!is.na(d$ref_gg) & !d$ref_gg %in% gg13))
}))
fwrite(den, file.path(SUM, "review_denominators.csv")); cat("\n== denominators\n"); print(den)

## 3. regimes from PRISM against the recorded classification
h <- pp("H"); cl <- fread("../../02_data/derived/kssl_climate_regimes.csv", colClasses = list(character = "pedon_key"))
h <- merge(h[, .(pedon_key, smr_oracle, str_oracle)], cl[, .(pedon_key, smr_clim_hg, str_clim)], by = "pedon_key", all.x = TRUE)
for (v in names(h)[-1]) h[get(v) == "", (v) := NA]
smr <- h[!is.na(smr_oracle), .N, by = .(recorded = smr_oracle, prism = fifelse(is.na(smr_clim_hg), "none", smr_clim_hg))]
str <- h[!is.na(str_oracle), .N, by = .(recorded = str_oracle, prism = fifelse(is.na(str_clim), "none", str_clim))]
fwrite(smr, file.path(SUM, "review_regimes_smr.csv")); fwrite(str, file.path(SUM, "review_regimes_str.csv"))
cat("\n== moisture regime: recorded in", sum(!is.na(h$smr_oracle)), "of", nrow(h), "pedons\n")
print(dcast(smr, recorded ~ prism, value.var = "N", fill = 0))
nq <- smr[recorded != "aquic"]
cat("agreement where the recorded regime is not aquic:", round(100 * nq[recorded == prism, sum(N)] / sum(nq$N), 1), "%\n")
cat("\n== temperature regime: recorded in", sum(!is.na(h$str_oracle)), "pedons\n")
print(dcast(str, recorded ~ prism, value.var = "N", fill = 0))
cat("agreement:", round(100 * str[recorded == prism, sum(N)] / sum(str$N), 1), "%\n")

## 4. H on the pedons of test B
tb <- readRDS("../../04_results/B_direct_vs_hybrid/test_data.rds")
hh <- pp("H"); hh[, inB := pedon_key %in% as.character(tb$pedon_key)]
sh <- dcast(hh[, .N, by = .(ref_order, panel = fifelse(inB, "testB", "rest"))], ref_order ~ panel, value.var = "N", fill = 0)
sh[, `:=`(all = testB + rest)][, `:=`(all_pct = round(100 * all / sum(all), 1), testB_pct = round(100 * testB / sum(testB), 1))]
b1 <- data.table(set = c("all pedons", "test B pedons (12,660)", "other pedons"),
                 n = c(nrow(hh), sum(hh$inB), sum(!hh$inB)),
                 H_acc = round(100 * c(mean(hh$pred_order == hh$ref_order), hh[inB == TRUE, mean(pred_order == ref_order)],
                                       hh[inB == FALSE, mean(pred_order == ref_order)]), 1),
                 rule_on_recorded_diagnostics = c(NA, round(100 * mean(tb$ceiling == tb$ref_order), 1), NA))
fwrite(b1, file.path(SUM, "review_H_on_testB.csv")); fwrite(sh, file.path(SUM, "review_order_shares_testB.csv"))
cat("\n== H on test B pedons\n"); print(b1); print(sh[, .(ref_order, all_pct, testB_pct)])

## 5. overlap with the KSSL-NASIS benchmark of the soilKey documentation (vignette
# v08_kssl_nasis_multilevel: development sample of 865 pedons, validation sample of 2,638).
# The package does not store their identifiers: load_kssl_pedons_gpkg(head = N) took the first
# N classified rows of lab_combine_nasis_ncss in table order, then filtered them. Any pedon of
# those samples therefore lies early in that order. Sensitivity: H accuracy after removing the
# first 2,638, 5,276 and 10,000 pedons of the panel in that order.
con <- DBI::dbConnect(RSQLite::SQLite(), file.path(Sys.getenv("KSSL_RAW", "../../02_data/raw"), "ncss_labdata.gpkg"))
cmb <- as.data.table(DBI::dbGetQuery(con, "SELECT rowid AS r, pedon_key, samp_taxorder FROM lab_combine_nasis_ncss ORDER BY rowid"))
DBI::dbDisconnect(con)
cmb <- cmb[!is.na(samp_taxorder) & nzchar(samp_taxorder)][, rk := .I][, pedon_key := as.character(pedon_key)]
hh[, rk := cmb$rk[match(pedon_key, cmb$pedon_key)]]
setorder(hh, rk, na.last = TRUE); hh[, pos := .I]
b5 <- rbindlist(lapply(c(0, 2638, 5276, 10000), function(k) {
  x <- hh[pos > k]
  data.table(removed_first = k, pedons = nrow(x), H_acc = round(100 * mean(x$pred_order == x$ref_order), 1),
             last_removed_rank_in_gpkg = if (k) hh$rk[k] else NA_integer_)
}))
fwrite(b5, file.path(SUM, "review_benchmark_overlap.csv")); cat("\n== soilKey benchmark overlap (first pedons in GeoPackage order removed)\n"); print(b5)
