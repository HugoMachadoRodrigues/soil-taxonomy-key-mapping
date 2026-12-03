# How well are the diagnostics themselves predicted? Usage: Rscript 05_diagnostic_skill.R   (from this folder)
# Refits, for every fold of the three validation schemes, the independent binary forests of 02_test.R
# (same rows, covariates, settings and seed, so the probabilities are those the independent hybrid used)
# and scores them on the held-out pedons: prevalence, AUC, Brier score and the Brier skill score
# against the training prevalence. Writes 04_results/B_direct_vs_hybrid/diagnostic_skill.csv.
suppressMessages({library(data.table); library(ranger)}); setDTthreads(1)
R <- "../../04_results/B_direct_vs_hybrid"
d <- readRDS(file.path(R, "test_data.rds"))
cv <- c("elev","slope","tri","tpi5","tpi21","relief11","evi","geology","landcover",
  grep("^(tmean|ppt|tmin|tmax)_", names(d), value = TRUE), "ai_hg")
stopifnot(nrow(d) == 12660, all(cv %in% names(d)))
DG <- c("organic","spodic","andic","slick","argi","mollic","incep","low")
auc <- function(p, y) { if (length(unique(y)) < 2) return(NA_real_); r <- rank(p); n1 <- sum(y == 1); n0 <- sum(y == 0)
  (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0) }
out <- list()
for (s in c("mlra", "cluster", "random")) for (k in 1:10) {
  te <- d[[paste0("f_", s)]] == k; tr <- !te
  for (g in DG) {
    a <- if (g == "low") tr & !is.na(d$low) else tr
    b <- if (g == "low") te & !is.na(d$low) else te
    y <- d[[g]][a]
    p <- if (uniqueN(y) < 2) rep(mean(y), sum(b)) else
      predict(ranger(x = as.data.frame(d[a, cv, with = FALSE]), y = factor(y, 0:1), probability = TRUE, num.trees = 150,
        min.node.size = 5, respect.unordered.factors = "order", num.threads = 2, seed = 1),
        as.data.frame(d[b, cv, with = FALSE]), num.threads = 2)$predictions[, "1"]
    out[[length(out) + 1]] <- data.table(scheme = s, fold = k, diagnostic = g, mlra = d$mlra[b], y = d[[g]][b], p = p, p0 = mean(y))
  }
  cat(s, k, "\n")
}
P <- rbindlist(out); saveRDS(P, file.path(R, "diagnostic_predictions.rds"))
S <- P[, .(n = .N, prevalence = round(100 * mean(y), 1), auc = round(auc(p, y), 3),
           brier = round(mean((p - y)^2), 4), bss = round(1 - mean((p - y)^2) / mean((p0 - y)^2), 3)), by = .(scheme, diagnostic)]
# 95 % interval of the AUC from a bootstrap of whole MLRAs (folds for the cluster scheme), as in 03_summary.R
set.seed(7)
S[, c("auc_lo", "auc_hi") := {
  z <- P[scheme == .BY$scheme & diagnostic == .BY$diagnostic]; u <- if (.BY$scheme == "cluster") z$fold else z$mlra
  idx <- split(seq_len(nrow(z)), u)
  B <- replicate(1000, { i <- unlist(idx[sample(length(idx), replace = TRUE)], use.names = FALSE); auc(z$p[i], z$y[i]) })
  as.list(round(quantile(B, c(.025, .975), na.rm = TRUE), 3)) }, by = .(scheme, diagnostic)]
fwrite(S, file.path(R, "diagnostic_skill.csv")); print(S)
