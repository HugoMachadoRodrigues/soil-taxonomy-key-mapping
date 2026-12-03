# Ablation of section 3.3: what Z12 loses when one group of attributes is taken out.
# Usage: Rscript 15_ablation_summary.R   (from this folder; after run_ablation_chunks.sh)
#
# The ladder (table 2) adds groups in one order, so a group's gain depends on what came
# before it. Here every group is removed from the full set (Z12) on its own. Intervals:
# the MLRA cluster bootstrap of 11_cluster_bootstrap.R (B = 2000, same seed and clusters),
# paired, so loss = Z12 - (Z12 without the group) on the same resamples. Also given:
# the result without the pedons in coordinate_flags.csv.
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; B <- 2000L; norm <- function(x) tolower(trimws(x))
rd <- function(f) { d <- fread(cmd = sprintf("gunzip -c '%s'", f), colClasses = list(character = "pedon_key"))
  for (v in c("ref_order", "pred_order")) set(d, j = v, value = norm(d[[v]])); setkey(d, pedon_key); d }
G <- c(bscol = "NH4OAc base saturation and Munsell colour (with their estimates)",
       struct = "structure (type, grade, size)", films = "clay films", na = "exchangeable Na and ESP",
       desg = "lab horizon designations", zlab = "slickensides, COLE, oxalate Al/Fe/Si, bases and CEC at pH 8.2",
       dryest = "dry colour estimated from moist (Z8-Z10)")
Z <- rd(file.path(res, "per_pedon/kssl_scenarios_part_Z12.csv.gz"))
X <- lapply(setNames(names(G), names(G)), function(g) rd(file.path(res, sprintf("ablation/kssl_scenarios_part_Z12_no_%s.csv.gz", g))))
k <- Z$pedon_key; stopifnot(all(vapply(X, function(d) identical(d$pedon_key, k), NA)))
# (a rerun of Z12 with this code and package matched the published Z12 in 200 of 200 pedons)

# MLRA clusters exactly as in 11
n <- length(k); m <- Z$mlra; miss <- is.na(m)
rad <- pi / 180; xyz <- with(Z, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) nn[g] <- lab[max.col(tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]), ties.method = "first")]
filled <- m; filled[mm] <- m[nn]
fl <- fread("../../02_data/derived/coordinate_flags.csv", colClasses = list(character = "pedon_key"))

q <- function(b) quantile(b, c(.025, .975), names = FALSE)
run <- function(keep) {
  i <- which(keep); f <- factor(filled[i]); NG <- nlevels(f)
  set.seed(20261201); W <- rmultinom(B, NG, rep(1 / NG, NG))
  acc <- function(d) { ok <- (d$ref_order == d$pred_order)[i]; a <- rowsum(as.numeric(!is.na(ok)), f)[, 1]; b <- rowsum(as.numeric(ok %in% TRUE), f)[, 1]
    list(est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a)) }
  full <- acc(Z)
  rbindlist(lapply(names(G), function(g) { a <- acc(X[[g]]); l <- full$est - a$est; lb <- q(full$b - a$b)
    data.table(group = g, removed = G[[g]], acc_without = round(a$est, 2), loss_pts = round(l, 2), lo = round(lb[1], 2), hi = round(lb[2], 2),
      pedons_changed = sum(X[[g]]$pred_order[i] != Z$pred_order[i], na.rm = TRUE)) }))[, z12 := round(full$est, 2)][]
}
out <- run(rep(TRUE, n)); cl <- run(!k %in% fl$pedon_key)
setnames(cl, c("acc_without", "loss_pts", "lo", "hi", "pedons_changed", "z12"), paste0(c("acc_without", "loss_pts", "lo", "hi", "pedons_changed", "z12"), "_clean"))
out <- merge(out, cl[, -"removed"], by = "group", sort = FALSE)
# ladder gain of the same group (table 2), for comparison
lad <- c(bscol = "V - S", struct = "W - V", films = "X - W", zlab = "Z - Y", dryest = "Z8 - Z7")
gn <- fread(file.path(res, "summaries/summary_cluster_bootstrap_gains.csv"))
out[, ladder_gain := gn$gain_pts[match(lad[group], gn$contrast)]]
fwrite(out, file.path(res, "summaries/summary_ablation.csv"))
options(width = 220); print(out)
