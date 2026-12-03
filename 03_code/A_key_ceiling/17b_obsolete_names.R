# Pre-submission review (December 2026), A10: recorded suborders and great groups that are
# not taxa of the 13th edition of the Keys (SoilTaxonomy::ST_unique_list), which the key can
# never assign, and great-group accuracy of H among the pedons whose recorded name is valid.
# Run from this folder. Writes 04_results/A_key_ceiling/summaries/review_obsolete_names.csv.
suppressMessages(library(data.table))
d <- fread(cmd = "gunzip -c ../../04_results/A_key_ceiling/per_pedon/kssl_scenarios_part_H.csv.gz")
e <- new.env(); utils::data("ST_unique_list", package = "SoilTaxonomy", envir = e)
gg <- tolower(e$ST_unique_list$greatgroup); so <- tolower(e$ST_unique_list$suborder)
d[, g := tolower(trimws(ref_gg))][, s := tolower(trimws(ref_suborder))]
vg <- !is.na(d$g) & d$g != ""; vs <- !is.na(d$s) & d$s != ""
out <- data.table(
  ref_suborder_n = sum(vs), suborder_not_13th = sum(vs & !d$s %in% so),
  ref_gg_n = sum(vg), gg_not_13th = sum(vg & !d$g %in% gg),
  H_suborder_acc_valid_names = round(100 * d[vs & s %in% so, mean(s == tolower(pred_suborder))], 1),
  H_gg_acc_valid_names = round(100 * d[vg & g %in% gg, mean(g == tolower(pred_gg))], 1),
  top_obsolete_gg = paste(head(d[vg & !g %in% gg, .N, by = g][order(-N)]$g, 6), collapse = ", "))
fwrite(out, "../../04_results/A_key_ceiling/summaries/review_obsolete_names.csv"); print(t(out))
