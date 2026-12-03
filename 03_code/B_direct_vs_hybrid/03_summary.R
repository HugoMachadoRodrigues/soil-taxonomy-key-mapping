suppressMessages(library(data.table)); setDTthreads(1)
d <- readRDS("test_data.rds"); ORD <- levels(d$y)
kap <- function(p, r) { po <- mean(p == r); t <- table(factor(p, ORD), factor(r, ORD)); pe <- sum(rowSums(t) * colSums(t)) / sum(t)^2; (po - pe) / (1 - pe) }
bal <- function(p, r) mean(sapply(unique(r), function(o) mean(p[r == o] == o)))
cat("n", nrow(d), "; majority", round(100 * max(table(d$ref_order)) / nrow(d), 1),
    "; ceiling (rule on recorded diagnostics)", round(100 * mean(d$ceiling == d$ref_order), 1), "\n")
set.seed(7)
for (s in c("random", "mlra", "cluster")) {
  fs <- list.files("folds", paste0("^", s, "_"), full.names = TRUE)
  if (length(fs) < 10) { cat(s, "incomplete:", length(fs), "folds\n"); next }
  R <- lapply(fs, readRDS)
  ref <- unlist(lapply(R, `[[`, "ref")); ml <- unlist(lapply(R, `[[`, "mlra"))
  fold <- rep(seq_along(R), lengths(lapply(R, `[[`, "ref")))
  P <- lapply(c(direct = "direct", chain = "chain", indep = "indep"), function(m) do.call(rbind, lapply(R, `[[`, m)))
  stopifnot(length(ref) == nrow(d), !anyDuplicated(unlist(lapply(R, `[[`, "id"))))
  cl <- lapply(P, function(p) ORD[max.col(p, ties.method = "first")])
  ll <- lapply(P, function(p) { p <- pmax(p, 1e-3); p <- p / rowSums(p); -log(p[cbind(seq_along(ref), match(ref, ORD))]) })
  cat("\n==", s, "\n")
  print(rbindlist(lapply(names(P), function(m) data.table(model = m, acc = round(100 * mean(cl[[m]] == ref), 1),
    kappa = round(kap(cl[[m]], ref), 3), bal = round(100 * bal(cl[[m]], ref), 1), logloss = round(mean(ll[[m]]), 3)))))
  unit <- if (s == "cluster") fold else ml
  for (m in c("chain", "indep")) {
    dt <- data.table(u = unit, a = (cl[[m]] == ref) - (cl$direct == ref), l = ll[[m]] - ll$direct)[, .(n = .N, a = sum(a), l = sum(l)), by = u]
    B <- replicate(2000, { z <- dt[sample(.N, replace = TRUE)]; c(sum(z$a), sum(z$l)) / sum(z$n) })
    cat(sprintf("%s - direct: acc %+.2f pts [%+.2f, %+.2f]; logloss %+.3f [%+.3f, %+.3f]; units better in acc %d of %d\n", m,
      100 * sum(dt$a) / sum(dt$n), 100 * quantile(B[1, ], .025), 100 * quantile(B[1, ], .975),
      sum(dt$l) / sum(dt$n), quantile(B[2, ], .025), quantile(B[2, ], .975), sum(dt$a > 0), nrow(dt)))
  }
  rc <- sapply(ORD, function(o) sapply(cl, function(p) round(100 * mean(p[ref == o] == o)))); print(rc)
}
