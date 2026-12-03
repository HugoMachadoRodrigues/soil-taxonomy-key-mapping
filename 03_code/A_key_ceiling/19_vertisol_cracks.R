# Vertisols, item 3 (cracks that open and close), found during the blind check of the
# pre-submission review (December 2026). In soilKey 0.9.450, vertisol_qualifying_usda() sets
# item 3 to FALSE when neither crack width nor slickensides is recorded, i.e. a missing record
# is read as absence; elsewhere the package returns NA for missing data. Where the order test
# is FALSE the key moves on, as it does for NA, so the keyed order changes only where the NASIS
# tie-breaker (recorded slickensides, vertic features or gilgai) would have turned an NA into
# TRUE. This script re-evaluates the test on every pedon of the panel as scenario H reads it
# (NASIS morphology and diagnostic features) and counts:
#   - pedons whose item 3 is FALSE only because nothing is recorded,
#   - of those, the ones whose test would become NA, and TRUE through the tie-breaker,
#   - among them, pedons whose recorded order is Vertisols.
# Writes 04_results/A_key_ceiling/summaries/review_vertisol_item3.csv. Run from this folder.
suppressMessages(library(data.table))
suppressMessages(pkgload::load_all(Sys.getenv("SOILKEY_PKG", "../package/soilKey-0.9.450"), quiet = TRUE))
RA <- "../../04_results/A_key_ceiling"
h <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_H.csv.gz'", RA), colClasses = list(character = "pedon_key"))
res <- rbindlist(lapply(sprintf("../../02_data/panels/chunks/c%02d/kssl_panel.rds", 1:9), function(f) {
  pan <- readRDS(f)
  rbindlist(lapply(pan$nasis, function(p) {
    v <- vertisol_qualifying_usda(p); e <- v$evidence
    for (nm in c("item1_slickensides_or_wedges", "item2_clay", "item3_cracks")) if (is.null(e[[nm]])) e[[nm]] <- NA
    H <- p$horizons; ms <- 0
    in100 <- which(!is.na(H$top_cm) & H$top_cm < 100)
    cw <- if ("cracks_width_cm" %in% names(H)) H$cracks_width_cm[in100] else NA
    nothing <- isFALSE(e$item3_cracks) && all(is.na(cw))   # FALSE only because nothing is recorded
    fixed <- if (nothing) soilKey:::.mo_and(e$item1_slickensides_or_wedges, e$item2_clay, NA) else v$passed
    tb <- if (is.na(fixed)) soilKey:::.apply_nasis_tiebreaker(
            DiagnosticResult$new(name = "x", passed = NA, layers = integer(0), evidence = list(), missing = character(0), reference = ""),
            p, pattern = "^Slickensides$|^Vertic|^Gilgai$", feature_label = "x")$passed else fixed
    data.table(pedon_key = p$site$id, item1 = e$item1_slickensides_or_wedges, item2 = e$item2_clay,
               item3 = e$item3_cracks, passed = v$passed, item3_unrecorded = nothing, passed_fixed = fixed, passed_fixed_tiebreak = tb)
  }))
}))
res <- merge(res, h[, .(pedon_key, ref_order, pred_order)], by = "pedon_key")
out <- data.table(
  pedons = nrow(res),
  item3_false_unrecorded = sum(res$item3_unrecorded),
  of_which_ref_vertisols = sum(res$item3_unrecorded & res$ref_order == "Vertisols"),
  test_false_now_na_if_fixed = sum(isFALSE_vec <- (res$passed %in% FALSE) & is.na(res$passed_fixed)),
  of_which_ref_vertisols_2 = sum(isFALSE_vec & res$ref_order == "Vertisols"),
  test_false_now_true_by_tiebreak = sum(tt <- (res$passed %in% FALSE) & res$passed_fixed_tiebreak %in% TRUE),
  of_which_ref_vertisols_3 = sum(tt & res$ref_order == "Vertisols"),
  # the order would change to Vertisols unless an earlier order already passed
  order_would_change = sum(ch <- tt & !res$pred_order %in% c("Gelisols", "Histosols", "Spodosols", "Andisols", "Oxisols", "Vertisols")),
  gain_correct = sum(ch & res$ref_order == "Vertisols"),
  loss_correct = sum(ch & res$pred_order == res$ref_order))
fwrite(out, file.path(RA, "summaries/review_vertisol_item3.csv"))
fwrite(res[(passed %in% FALSE) & passed_fixed_tiebreak %in% TRUE], file.path(RA, "summaries/review_vertisol_item3_pedons.csv"))
print(t(out))
cat("ref Vertisols in H:", sum(res$ref_order == "Vertisols"), "; keyed Vertisols:", sum(res$pred_order == "Vertisols"),
    "; ref Vertisols with item 2 (clay) TRUE or NA:", sum(res$ref_order == "Vertisols" & !res$item2 %in% FALSE), "\n")
