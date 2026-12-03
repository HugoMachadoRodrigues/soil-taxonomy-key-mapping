# Blind check of keyed pedons (pre-submission review, December 2026). Draws a stratified
# sample of scenario H and writes, to 04_results/A_key_ceiling/blind_check/:
#   dossier_blind.md   the data the key read for each pedon (site, PRISM regimes, NASIS
#                      diagnostic features, horizons), without the recorded class or soilKey's
#                      result, for keying by hand with the Keys to Soil Taxonomy, 13th edition
#   form.csv           one row per pedon to fill in: order, deciding clause, depth, data state
#   answer_key.csv     recorded class, soilKey's order and great group, error type, and the
#                      order trace (passed / failed / undecided, with the missing attributes);
#                      open it only after the hand keying
# Run from this folder.
suppressMessages(library(data.table)); setDTthreads(2); set.seed(2026)
RA <- "../../04_results/A_key_ceiling"; OUT <- file.path(RA, "blind_check"); dir.create(OUT, showWarnings = FALSE)
RAW <- Sys.getenv("KSSL_RAW", "../../02_data/raw")
h <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_H.csv.gz'", RA), colClasses = list(character = "pedon_key"))
s <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_S.csv.gz'", RA), colClasses = list(character = "pedon_key"))
pick <- function(x, n) x[sample(.N, min(n, .N))]
strata <- list(
  mollisols_keyed_alfisols = pick(h[ref_order == "Mollisols" & pred_order == "Alfisols"], 10),
  preempted_by_oxisols     = pick(h[err_type == "preempted_by_Oxisols"], 6),
  ultisols_discordant      = pick(h[(ref_order == "Ultisols") != (pred_order == "Ultisols")], 8),
  vertisols_not_reached_in_S = pick(h[pedon_key %in% s[ref_order == "Vertisols" & err_type != "correct", pedon_key]], 6),
  undecided_in_H           = pick(h[err_type == "ref_undecided_missing"], 6),
  concordant               = pick(h[err_type == "correct"], 12))
smp <- rbindlist(lapply(names(strata), function(n) strata[[n]][, stratum := n]))
smp <- smp[sample(.N)][, case := sprintf("P%02d", .I)]   # shuffled; the case number hides the stratum
keys <- smp$pedon_key

hz <- fread(cmd = "gunzip -c ../../02_data/derived/horizons.csv.gz", colClasses = list(character = "pedon_key"))[pedon_key %in% keys]
con <- DBI::dbConnect(RSQLite::SQLite(), file.path(RAW, "ncss_labdata.gpkg"))
q <- sprintf("SELECT l.pedon_key, l.hzn_top AS top_cm, l.hzn_bot AS bottom_cm, c.base_sat_sum_of_cations_ph_8_2 AS bs_sum_pct,
                     c.sum_of_cations_cec_pH_8_2 AS cec82_cmol FROM lab_layer l LEFT JOIN lab_chemical_properties c USING (layer_key)
              WHERE l.pedon_key IN (%s)", paste(keys, collapse = ","))
bs <- unique(as.data.table(DBI::dbGetQuery(con, q))[, pedon_key := as.character(pedon_key)], by = c("pedon_key", "top_cm", "bottom_cm"))
pe <- as.data.table(DBI::dbGetQuery(con, sprintf("SELECT pedon_key, peiid FROM lab_combine_nasis_ncss WHERE pedon_key IN (%s)", paste(keys, collapse = ","))))
DBI::dbDisconnect(con); pe[, pedon_key := as.character(pedon_key)]
hz <- merge(hz, bs, by = c("pedon_key", "top_cm", "bottom_cm"), all.x = TRUE)
cn <- DBI::dbConnect(RSQLite::SQLite(), file.path(RAW, "NASIS_Morphological_09142021.sqlite"))
df <- as.data.table(DBI::dbGetQuery(cn, sprintf("SELECT peiidref AS peiid, featkind, featdept, featdepb FROM pediagfeatures WHERE peiidref IN (%s)",
                                                paste(na.omit(pe$peiid), collapse = ","))))
DBI::dbDisconnect(cn)
cl <- fread("../../02_data/derived/kssl_climate_regimes.csv", colClasses = list(character = "pedon_key"))

cols <- c("designation", "top_cm", "bottom_cm", "munsell_hue_moist", "munsell_value_moist", "munsell_chroma_moist",
          "munsell_value_dry", "munsell_chroma_dry", "structure_grade", "structure_size", "structure_type",
          "clay_films_amount", "clay_films_strength", "slickensides", "clay_pct", "sand_pct", "oc_pct", "ph_h2o",
          "cec_cmol", "bs_pct", "bs_sum_pct", "cec82_cmol", "caco3_pct", "bulk_density_g_cm3", "al_ox_pct", "fe_ox_pct")
md <- c("# Blind check: pedon data", "",
        "Key each pedon by hand with the Keys to Soil Taxonomy, 13th edition, to the order (and great group if possible), from these data only. Record in `form.csv` the order, the clause that decided it, its depth, and whether a needed datum was missing. Do not open `answer_key.csv` before finishing.", "",
        "Columns: Munsell hue/value/chroma moist and value/chroma dry; structure grade, size, type; clay films amount and distinctness; clay, sand and organic carbon in %; pH in water; CEC at pH 7 (NH4OAc, cmol/kg); `bs_pct` base saturation by NH4OAc; `bs_sum_pct` base saturation by sum of cations (pH 8.2); `cec82_cmol` CEC by sum of cations; CaCO3 %; bulk density g/cm3; oxalate Al and Fe %. Soil moisture and temperature regimes are those estimated from PRISM (scenario H).", "")
for (i in seq_len(nrow(smp))) {
  k <- smp$pedon_key[i]; c1 <- cl[pedon_key == k]; pid <- pe[pedon_key == k, peiid][1]
  f <- df[peiid == pid][order(featdept)]
  x <- hz[pedon_key == k][order(top_cm)][, intersect(cols, names(hz)), with = FALSE]
  md <- c(md, sprintf("## %s", smp$case[i]), "",
          sprintf("Location %.3f, %.3f (MLRA key %s). Moisture regime %s, temperature regime %s (PRISM).",
                  smp$lat[i], smp$lon[i], smp$mlra[i], c1$smr_clim_hg[1], c1$str_clim[1]), "",
          if (nrow(f)) paste0("NASIS diagnostic features: ", paste(sprintf("%s (%s-%s cm)", f$featkind, f$featdept, f$featdepb), collapse = "; "), ".")
          else "NASIS diagnostic features: none recorded.", "",
          paste0("| ", paste(names(x), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(x))),
          apply(x, 1, function(r) paste0("| ", paste(ifelse(is.na(r) | r == "NA", "", trimws(r)), collapse = " | "), " |")), "")
}
writeLines(md, file.path(OUT, "dossier_blind.md"))
fwrite(data.table(case = smp$case, hand_order = "", hand_great_group = "", deciding_clause = "", depth_cm = "",
                  missing_datum = "", notes = ""), file.path(OUT, "form.csv"))

# answer key with the order trace of H
KEY <- c(GE = "Gelisols", HI = "Histosols", SP = "Spodosols", AD = "Andisols", OX = "Oxisols", VE = "Vertisols",
         AS = "Aridisols", UT = "Ultisols", MO = "Mollisols", AF = "Alfisols", IN = "Inceptisols", EN = "Entisols")
ids <- unlist(lapply(sprintf("%s/ablation/chunks/c%02d/kssl_scenarios_part_Z12_no_bscol.csv", RA, 1:9),
                     function(f) fread(f, select = "pedon_key", colClasses = "character")$pedon_key))
tr <- unlist(lapply(sprintf("%s/traces/c%02d/kssl_traces.rds", RA, 1:9), function(f) readRDS(f)$H), recursive = FALSE)
stopifnot(length(tr) == length(ids))
tr_txt <- vapply(match(keys, ids), function(j) paste(vapply(names(tr[[j]]), function(k) {
  t <- tr[[j]][[k]]; st <- if (isTRUE(t$passed)) "passed" else if (isFALSE(t$passed)) "failed" else "undecided"
  paste0(KEY[[k]], ": ", st, if (length(t$missing)) paste0(" (missing ", paste(t$missing, collapse = ", "), ")") else "")
}, ""), collapse = "; "), "")
fwrite(smp[, .(case, pedon_key, stratum, ref_order, ref_suborder, ref_gg, pred_order, pred_suborder, pred_gg, err_type,
               err_detail, trace_H = tr_txt)], file.path(OUT, "answer_key.csv"))
cat("pedons", nrow(smp), "\n"); print(smp[, .N, by = stratum])
