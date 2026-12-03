# Pre-submission review (December 2026): the hybrid of 02_test.R estimates the order
# probabilities from 25 simulated draws of the diagnostics. Here the same models (same data,
# folds, settings and seeds as 02_test.R) are refitted and the draws are replaced by the exact
# sum over all diagnostic states: 7 diagnostics in the chain order plus low base saturation,
# at most 2^8 = 256 states per pedon, each with its probability from the chain (or the product
# of the marginals, "indep"). The direct model is not refitted; its stored predictions are used.
# Writes folds_exact/<scheme>_<k>.rds with the exact class probabilities (no prior smoothing).
# Run from this folder, next to test_data.rds (04_results/B_direct_vs_hybrid).
suppressMessages({library(data.table); library(ranger)}); setDTthreads(1)
NT <- as.integer(Sys.getenv("NT", "150")); TH <- as.integer(Sys.getenv("TH", "2"))
d <- readRDS("test_data.rds")
cv <- c("elev","slope","tri","tpi5","tpi21","relief11","evi","geology","landcover",
  grep("^(tmean|ppt|tmin|tmax)_", names(d), value = TRUE), "ai_hg")
ORD <- levels(d$y)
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

dir.create("folds_exact", showWarnings = FALSE)
SCH <- strsplit(Sys.getenv("SCHEMES", "mlra,cluster,random"), ",")[[1]]; KS <- eval(parse(text = Sys.getenv("FOLDS", "1:10")))
for (s in SCH) for (k in KS) {
  o <- sprintf("folds_exact/%s_%02d.rds", s, k); if (file.exists(o)) next
  t0 <- Sys.time()
  te <- d[[paste0("f_", s)]] == k; tr <- !te
  old <- readRDS(sprintf("folds/%s_%02d.rds", s, k)); stopifnot(identical(old$id, d$pedon_key[te]))
  res <- list(id = old$id, mlra = old$mlra, ref = old$ref, direct = old$direct,
              chain = exact(te, tr, TRUE), indep = exact(te, tr, FALSE),
              prior = as.numeric(table(d$y[tr]) / sum(tr)))
  saveRDS(res, o)
  cat(s, k, "n", sum(te), round(difftime(Sys.time(), t0, units = "secs")), "s",
      sprintf("acc exact chain %.3f (draws %.3f)\n", mean(ORD[max.col(res$chain, "first")] == res$ref),
              mean(ORD[max.col(old$chain, "first")] == res$ref)))
}
cat("DONE\n")
