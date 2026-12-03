# Pre-submission review (December 2026): whole-MLRA validation repeated with the MLRAs of the
# v5.2 polygons (08_mlra_overlay.R) instead of the historical KSSL codes, which split 17.5 % of
# the pedons away from the main fold of their contemporary MLRA. Ten folds of whole v5.2 MLRAs
# (the 2 pedons outside every polygon form their own group), drawn as in 02_test.R; the direct
# model is fitted as in 02_test.R and the hybrids use the exact sum of 07_exact_chain.R.
# Writes folds_v52/mlra52_<k>.rds. Run from 04_results/B_direct_vs_hybrid.
suppressMessages({library(data.table); library(ranger)}); setDTthreads(1)
NT <- as.integer(Sys.getenv("NT", "150")); TH <- as.integer(Sys.getenv("TH", "2"))
d <- readRDS("test_data.rds")
cv <- c("elev","slope","tri","tpi5","tpi21","relief11","evi","geology","landcover",
  grep("^(tmean|ppt|tmin|tmax)_", names(d), value = TRUE), "ai_hg")
ORD <- levels(d$y)
ov <- fread("mlra_v52_overlay.csv"); d[, v52 := ov$v52[match(pedon_key, ov$pedon_key)]]
d[is.na(v52), v52 := "none"]
set.seed(42); gf <- function(g) { u <- unique(g); sample(rep_len(1:10, length(u)))[match(g, u)] }
d[, f_mlra52 := gf(v52)]
key <- function(z) with(z, fcase(organic == 1, "Histosols", spodic == 1, "Spodosols", andic == 1, "Andisols",
  slick == 1, "Vertisols", arid == 1 & mollic == 0 & (argi == 1 | incep == 1), "Aridisols",
  argi == 1 & low == 1, "Ultisols", mollic == 1, "Mollisols", argi == 1, "Alfisols",
  incep == 1, "Inceptisols", default = "Entisols"))
DG <- c("organic","spodic","andic","slick","argi","mollic","incep")
rf <- function(X, y) ranger(x = X, y = y, probability = TRUE, num.trees = NT, min.node.size = 5,
  respect.unordered.factors = "order", num.threads = TH, seed = 1)
bin <- function(X, y) if (uniqueN(y) < 2) mean(y) else rf(X, factor(y, 0:1))
pb <- function(m, X) if (is.numeric(m)) rep(m, nrow(X)) else predict(m, X, num.threads = TH)$predictions[, "1"]

exact <- function(te, tr, chain) {
  Xtr <- as.data.frame(d[tr, cv, with = FALSE]); Xte <- as.data.frame(d[te, cv, with = FALSE]); n <- nrow(Xte)
  S <- data.table(i = seq_len(n), w = 1)          # states: pedon, probability, diagnostics so far
  par <- character(0)
  for (g in DG) {
    if (chain && length(par)) {
      mm <- bin(cbind(Xtr, as.data.frame(d[tr, par, with = FALSE])), d[[g]][tr])
      p <- pb(mm, cbind(Xte[S$i, , drop = FALSE], as.data.frame(S[, par, with = FALSE])))
    } else p <- pb(bin(Xtr, d[[g]][tr]), Xte)[S$i]
    S <- rbind(copy(S)[, `:=`(w = w * p, v = 1L)], copy(S)[, `:=`(w = w * (1 - p), v = 0L)])
    setnames(S, "v", g); par <- c(par, g)
  }
  kx <- tr & !is.na(d$low)
  pl <- pb(bin(as.data.frame(d[kx, cv, with = FALSE]), d$low[kx]), Xte)[S$i]
  S <- rbind(copy(S)[, `:=`(w = w * pl, low = 1L)], copy(S)[, `:=`(w = w * (1 - pl), low = 0L)])
  S[, arid := d$arid[te][i]]
  S[, cls := factor(key(S), ORD)]
  q <- dcast(S[, .(w = sum(w)), by = .(i, cls)], i ~ cls, value.var = "w", fill = 0, drop = FALSE)
  q <- as.matrix(q[order(i), ORD, with = FALSE]); q[is.na(q)] <- 0
  stopifnot(nrow(q) == n, max(abs(rowSums(q) - 1)) < 1e-6)
  q
}

dir.create("folds_v52", showWarnings = FALSE)
for (k in 1:10) {
  o <- sprintf("folds_v52/mlra52_%02d.rds", k); if (file.exists(o)) next
  t0 <- Sys.time()
  te <- d$f_mlra52 == k; tr <- !te
  Xtr <- as.data.frame(d[tr, cv, with = FALSE]); Xte <- as.data.frame(d[te, cv, with = FALSE])
  P <- predict(rf(Xtr, d$y[tr]), Xte, num.threads = TH)$predictions
  full <- matrix(0, sum(te), length(ORD), dimnames = list(NULL, ORD)); full[, colnames(P)] <- P
  res <- list(id = d$pedon_key[te], mlra = d$v52[te], ref = d$ref_order[te], direct = full,
              chain = exact(te, tr, TRUE), indep = exact(te, tr, FALSE),
              prior = as.numeric(table(d$y[tr]) / sum(tr)))
  saveRDS(res, o)
  cat("mlra52", k, "n", sum(te), round(difftime(Sys.time(), t0, units = "secs")), "s",
      sprintf("acc direct %.3f chain %.3f indep %.3f\n", mean(ORD[max.col(full, "first")] == res$ref),
              mean(ORD[max.col(res$chain, "first")] == res$ref), mean(ORD[max.col(res$indep, "first")] == res$ref)))
}
cat("DONE\n")
