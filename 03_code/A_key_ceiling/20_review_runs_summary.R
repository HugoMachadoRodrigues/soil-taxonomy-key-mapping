# Summary of the key runs added after the pre-submission review (December 2026), from
# run_review_chunks.sh. Paired contrasts with the MLRA cluster bootstrap of
# 11_cluster_bootstrap.R and 15_ablation_summary.R (B = 2000, same seed and clusters).
#   C1  S150, S150c and T150p against S (S as the SOLUS product holds it)
#   C2  H against H_nodiag, and Z12_diag against Z12 (the NASIS diagnostic features alone):
#       pedons that have them, pedons whose order changed, gains and losses, by recorded order
#   C3  2 x 2 factorials on Z12: designations x clay films, Munsell colour x NH4OAc base
#       saturation; interaction = acc(both in) - acc(first out) - acc(second out) + acc(both out)
# Usage: Rscript 20_review_runs_summary.R   (from this folder)
# Writes 04_results/A_key_ceiling/summaries/review_runs_*.csv
suppressMessages(library(data.table)); setDTthreads(2)
res <- "../../04_results/A_key_ceiling"; B <- 2000L; norm <- function(x) tolower(trimws(x))
rd <- function(f) { d <- fread(cmd = sprintf("gunzip -c '%s'", f), colClasses = list(character = "pedon_key"))
  for (v in c("ref_order", "pred_order")) set(d, j = v, value = norm(d[[v]])); setkey(d, pedon_key); d }
P <- function(s) file.path(res, "per_pedon", sprintf("kssl_scenarios_part_%s.csv.gz", s))
A <- function(s) file.path(res, "ablation", sprintf("kssl_scenarios_part_%s.csv.gz", s))
R <- function(s) file.path(res, "review_runs", sprintf("kssl_scenarios_part_%s.csv.gz", s))
src <- c(S = P("S"), H = P("H"), Z12 = P("Z12"), Z12_no_bscol = A("Z12_no_bscol"), Z12_no_desg = A("Z12_no_desg"),
         Z12_no_films = A("Z12_no_films"), S150 = R("S150"), S150c = R("S150c"), T150p = R("T150p"),
         H_nodiag = R("H_nodiag"), Z12_diag = R("Z12_diag"), Z12_no_col = R("Z12_no_col"), Z12_no_bs = R("Z12_no_bs"),
         Z12_no_desgfilms = R("Z12_no_desgfilms"))
ok <- file.exists(src); if (!all(ok)) cat("missing, skipped:", names(src)[!ok], "\n")
X <- lapply(src[ok], rd); k <- X$Z12$pedon_key
stopifnot(all(vapply(X, function(d) identical(d$pedon_key, k), NA)))

# MLRA clusters exactly as in 11 and 15
Z <- X$Z12; n <- length(k); m <- Z$mlra; miss <- is.na(m)
rad <- pi / 180; xyz <- with(Z, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) nn[g] <- lab[max.col(tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]), ties.method = "first")]
filled <- m; filled[mm] <- m[nn]; f <- factor(filled); NG <- nlevels(f)
set.seed(20261201); W <- rmultinom(B, NG, rep(1 / NG, NG))
acc <- function(d) { okk <- d$ref_order == d$pred_order; a <- rowsum(as.numeric(!is.na(okk)), f)[, 1]; b <- rowsum(as.numeric(okk %in% TRUE), f)[, 1]
  list(est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a)) }
AC <- lapply(X, acc)
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
lin <- function(w) {   # a linear combination of scenario accuracies, e.g. c(S150 = 1, S = -1)
  if (!all(names(w) %in% names(AC))) return(NULL)
  e <- sum(mapply(function(s, c) c * AC[[s]]$est, names(w), w)); b <- Reduce(`+`, Map(function(s, c) c * AC[[s]]$b, names(w), w))
  data.table(estimate = round(e, 2), lo = round(q(b)[1], 2), hi = round(q(b)[2], 2)) }
CT <- list(
  "C1 S150 - S" = c(S150 = 1, S = -1), "C1 S150c - S" = c(S150c = 1, S = -1), "C1 S150c - S150" = c(S150c = 1, S150 = -1),
  "C1 T150p - S" = c(T150p = 1, S = -1),
  "C2 H - H_nodiag" = c(H = 1, H_nodiag = -1), "C2 Z12_diag - Z12" = c(Z12_diag = 1, Z12 = -1),
  "C2 H_nodiag - Z12" = c(H_nodiag = 1, Z12 = -1), "C2 H - Z12_diag" = c(H = 1, Z12_diag = -1), "C2 H - Z12" = c(H = 1, Z12 = -1),
  "C3 loss designations" = c(Z12 = 1, Z12_no_desg = -1), "C3 loss clay films" = c(Z12 = 1, Z12_no_films = -1),
  "C3 loss designations and films" = c(Z12 = 1, Z12_no_desgfilms = -1),
  "C3 loss films without designations" = c(Z12_no_desg = 1, Z12_no_desgfilms = -1),
  "C3 interaction designations x films" = c(Z12 = 1, Z12_no_desg = -1, Z12_no_films = -1, Z12_no_desgfilms = 1),
  "C3 loss colour" = c(Z12 = 1, Z12_no_col = -1), "C3 loss base saturation" = c(Z12 = 1, Z12_no_bs = -1),
  "C3 loss colour and base saturation" = c(Z12 = 1, Z12_no_bscol = -1),
  "C3 loss colour without base saturation" = c(Z12_no_bs = 1, Z12_no_bscol = -1),
  "C3 interaction colour x base saturation" = c(Z12 = 1, Z12_no_col = -1, Z12_no_bs = -1, Z12_no_bscol = 1))
ct <- rbindlist(lapply(names(CT), function(nm) { r <- lin(CT[[nm]]); if (!is.null(r)) cbind(contrast = nm, r) }))
accs <- data.table(scenario = names(AC), acc = vapply(AC, function(a) round(a$est, 2), 0),
                   lo = vapply(AC, function(a) round(q(a$b)[1], 2), 0), hi = vapply(AC, function(a) round(q(a$b)[2], 2), 0))
fwrite(accs, file.path(res, "summaries/review_runs_accuracy.csv")); fwrite(ct, file.path(res, "summaries/review_runs_contrasts.csv"))
options(width = 200); cat("\n== accuracy\n"); print(accs); cat("\n== paired contrasts (points)\n"); print(ct)

# error anatomy of the S variants
et <- rbindlist(lapply(intersect(c("S", "S150", "S150c", "T150p"), names(X)), function(s)
  X[[s]][, .(scenario = s, correct = sum(err_type == "correct"), undecided = sum(err_type == "ref_undecided_missing"),
             failed = sum(err_type == "ref_failed_criteria"), preempted = sum(startsWith(err_type, "preempted")),
             entisols = sum(pred_order == "entisols"))]))
fwrite(et, file.path(res, "summaries/review_runs_s_variants.csv")); cat("\n== S variants\n"); print(et)

# C2: pedons that changed when the NASIS diagnostic features were switched, by recorded order
sw <- function(on, off) {
  if (!all(c(on, off) %in% names(X))) return(NULL)
  a <- X[[on]]; b <- X[[off]]; ch <- a$pred_order != b$pred_order
  d <- data.table(ref = a$ref_order, ch, gain = ch & a$pred_order == a$ref_order, loss = ch & b$pred_order == b$ref_order)
  rbind(d[, .(order = "all", pedons = .N, changed = sum(ch), gained = sum(gain), lost = sum(loss))],
        d[, .(pedons = .N, changed = sum(ch), gained = sum(gain), lost = sum(loss)), by = .(order = ref)][order(-changed)])[, run := paste(on, "vs", off)][]
}
c2 <- rbind(sw("H", "H_nodiag"), sw("Z12_diag", "Z12"))
if (!is.null(c2) && nrow(c2)) { fwrite(c2, file.path(res, "summaries/review_runs_diag_switch.csv")); cat("\n== NASIS diagnostic features switched on vs off\n"); print(c2) }
pan <- unlist(lapply(sprintf("../../02_data/panels/chunks/c%02d/kssl_panel.rds", 1:9), function(f)
  vapply(readRDS(f)$nasis, function(p) length(p$site$nasis_diagnostic_features) > 0, NA)))
cat("pedons with NASIS diagnostic features in the panel:", sum(pan), "of", length(pan), "\n")
