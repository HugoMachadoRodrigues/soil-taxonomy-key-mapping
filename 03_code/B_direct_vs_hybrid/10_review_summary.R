# Summary of the checks of test B asked for by the pre-submission review (December 2026).
# Compares, for each validation, the direct model with the two hybrids:
#   draws   the published hybrids (25 simulated draws, prior smoothing) from folds/
#   exact   the exact sum over diagnostic states from folds_exact/ (07_exact_chain.R), with the
#           same prior smoothing as the draws (weight 1/26) and without smoothing
#   v52     whole-MLRA validation with the v5.2 polygons from folds_v52/ (09_mlra52_test.R; exact
#           hybrids with the same prior smoothing)
# Metrics as in 03_summary.R (log loss with a floor of 0.001); paired differences with a bootstrap
# of whole MLRAs (historical codes, or v5.2 polygons for v52) or of the 10 clusters, B = 2000,
# seed 7. Also balanced accuracy and per-order recall. Run from 04_results/B_direct_vs_hybrid.
# Writes review_testB_summary.csv and review_testB_recall.csv.
suppressMessages(library(data.table)); setDTthreads(1)
d <- readRDS("test_data.rds"); ORD <- levels(d$y)
kap <- function(p, r) { po <- mean(p == r); t <- table(factor(p, ORD), factor(r, ORD)); pe <- sum(rowSums(t) * colSums(t)) / sum(t)^2; (po - pe) / (1 - pe) }
bal <- function(p, r) mean(sapply(unique(r), function(o) mean(p[r == o] == o)))
smooth <- function(q, pri, M = 25) sweep(q * M, 2, pri, "+") / (M + 1)
runs <- list(
  list(name = "draws", dir = "folds", schemes = c("random", "mlra", "cluster"), smooth = FALSE),
  list(name = "exact_smoothed", dir = "folds_exact", schemes = c("random", "mlra", "cluster"), smooth = TRUE),
  list(name = "exact_unsmoothed", dir = "folds_exact", schemes = c("random", "mlra", "cluster"), smooth = FALSE),
  list(name = "v52_exact_smoothed", dir = "folds_v52", schemes = "mlra52", smooth = TRUE))
out <- list(); rec <- list()
for (r in runs) for (s in r$schemes) {
  fs <- list.files(r$dir, paste0("^", s, "_"), full.names = TRUE)
  if (length(fs) < 10) { cat(r$name, s, "incomplete:", length(fs), "folds\n"); next }
  set.seed(7)
  R <- lapply(fs, readRDS)
  ref <- unlist(lapply(R, `[[`, "ref")); ml <- unlist(lapply(R, `[[`, "mlra"))
  fold <- rep(seq_along(R), lengths(lapply(R, `[[`, "ref")))
  P <- lapply(c(direct = "direct", chain = "chain", indep = "indep"), function(m)
    do.call(rbind, lapply(R, function(x) { p <- x[[m]]; if (r$smooth && m != "direct") smooth(p, x$prior) else p })))
  stopifnot(length(ref) == nrow(d))
  cl <- lapply(P, function(p) ORD[max.col(p, ties.method = "first")])
  ll <- lapply(P, function(p) { p <- pmax(p, 1e-3); p <- p / rowSums(p); -log(p[cbind(seq_along(ref), match(ref, ORD))]) })
  unit <- if (s == "cluster") fold else ml
  okr <- lapply(cl, function(p) p == ref)
  for (m in c("chain", "indep")) {
    dt <- data.table(u = unit, a = okr[[m]] - okr$direct, l = ll[[m]] - ll$direct, ref = ref, pm = cl[[m]], pd = cl$direct)
    U <- split(seq_along(ref), dt$u)
    B <- replicate(2000, {
      i <- unlist(U[sample(length(U), replace = TRUE)], use.names = FALSE)
      c(mean(dt$a[i]), mean(dt$l[i]), bal(dt$pm[i], dt$ref[i]) - bal(dt$pd[i], dt$ref[i]))
    })
    out[[length(out) + 1]] <- data.table(run = r$name, scheme = s, model = m,
      acc_direct = 100 * mean(okr$direct), acc_hybrid = 100 * mean(okr[[m]]),
      acc_diff = 100 * mean(dt$a), acc_lo = 100 * quantile(B[1, ], .025), acc_hi = 100 * quantile(B[1, ], .975),
      bal_direct = 100 * bal(cl$direct, ref), bal_hybrid = 100 * bal(cl[[m]], ref),
      bal_diff = 100 * (bal(cl[[m]], ref) - bal(cl$direct, ref)), bal_lo = 100 * quantile(B[3, ], .025), bal_hi = 100 * quantile(B[3, ], .975),
      kappa_direct = kap(cl$direct, ref), kappa_hybrid = kap(cl[[m]], ref),
      ll_direct = mean(ll$direct), ll_hybrid = mean(ll[[m]]),
      ll_diff = mean(dt$l), ll_lo = quantile(B[2, ], .025), ll_hi = quantile(B[2, ], .975))
  }
  rec[[length(rec) + 1]] <- rbindlist(lapply(names(cl), function(m) data.table(run = r$name, scheme = s, model = m,
    t(sapply(ORD, function(o) round(100 * mean(cl[[m]][ref == o] == o), 1))))))
}
o <- rbindlist(out); num <- names(o)[sapply(o, is.numeric)]; o[, (num) := lapply(.SD, round, 3), .SDcols = num]
fwrite(o, "review_testB_summary.csv"); fwrite(rbindlist(rec), "review_testB_recall.csv")
print(o[, .(run, scheme, model, acc_direct, acc_hybrid, acc_diff, acc_lo, acc_hi, bal_diff, bal_lo, bal_hi, ll_diff, ll_lo, ll_hi)])
