# Secondary tests of DESIGN.md that 03_summary.R does not give intervals for. Usage: Rscript 06_secondary_tests.R (from this folder)
# 1. Kappa and balanced accuracy (mean recall), chain - direct and independent - direct, by scheme, with 95 % intervals from
#    the same bootstrap units as 03_summary.R (whole MLRAs; the 10 regions for the regional scheme).
# 2. Extrapolation hypothesis: does (hybrid - direct) improve from random to whole-MLRA to regional validation?
#    Every pedon is predicted once in each scheme, so the schemes are paired by pedon; intervals from a bootstrap of whole MLRAs.
# 3. Size of the MLRAs in which the chain is better, worse or tied (Fig. 5a counts are unweighted).
# Writes 04_results/B_direct_vs_hybrid/secondary_tests.csv and prints everything.
suppressMessages(library(data.table)); setDTthreads(1)
R0 <- "../../04_results/B_direct_vs_hybrid"
ORD <- c("Alfisols","Andisols","Aridisols","Entisols","Histosols","Inceptisols","Mollisols","Spodosols","Ultisols","Vertisols")
rd <- function(s) {
  R <- lapply(list.files(file.path(R0, "folds"), paste0("^", s, "_"), full.names = TRUE), readRDS); stopifnot(length(R) == 10)
  ref <- unlist(lapply(R, `[[`, "ref")); P <- lapply(c(direct = "direct", chain = "chain", indep = "indep"), function(m) do.call(rbind, lapply(R, `[[`, m)))
  d <- data.table(id = unlist(lapply(R, `[[`, "id")), mlra = unlist(lapply(R, `[[`, "mlra")), fold = rep(seq_along(R), lengths(lapply(R, `[[`, "ref"))), ref = ref)
  for (m in names(P)) { p <- pmax(P[[m]], 1e-3); p <- p / rowSums(p)
    set(d, j = paste0("c_", m), value = ORD[max.col(P[[m]], ties.method = "first")])
    set(d, j = paste0("l_", m), value = -log(p[cbind(seq_along(ref), match(ref, ORD))])) }
  setkey(d, id); d }
D <- lapply(c(random = "random", mlra = "mlra", cluster = "cluster"), rd)
stopifnot(identical(D$random$id, D$mlra$id), identical(D$random$id, D$cluster$id))
kap <- function(p, r) { t <- table(factor(p, ORD), factor(r, ORD)); po <- sum(diag(t)) / sum(t); pe <- sum(rowSums(t) * colSums(t)) / sum(t)^2; (po - pe) / (1 - pe) }
bal <- function(p, r) mean(sapply(ORD, function(o) if (any(r == o)) mean(p[r == o] == o) else NA), na.rm = TRUE)
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
idx <- function(u) split(seq_along(u), u)
out <- list()
# 1. kappa and balanced accuracy
set.seed(7)
for (s in names(D)) { d <- D[[s]]; I <- idx(if (s == "cluster") d$fold else d$mlra)
  for (m in c("chain", "indep")) {
    f <- function(i) c(kap(d[[paste0("c_", m)]][i], d$ref[i]) - kap(d$c_direct[i], d$ref[i]),
                       100 * (bal(d[[paste0("c_", m)]][i], d$ref[i]) - bal(d$c_direct[i], d$ref[i])))
    e <- f(seq_len(nrow(d))); B <- replicate(1000, f(unlist(I[sample(length(I), replace = TRUE)], use.names = FALSE)))
    out[[length(out) + 1]] <- data.table(test = "secondary metric", scheme = s, contrast = paste(m, "- direct"), metric = c("kappa", "balanced accuracy, points"),
      est = round(e, 3), lo = round(apply(B, 1, q)[1, ], 3), hi = round(apply(B, 1, q)[2, ], 3)) } }
# 2. extrapolation: (chain - direct) in scheme a minus the same in scheme b, paired by pedon, MLRA bootstrap
set.seed(7); I <- idx(D$mlra$mlra)
g <- function(s, m) list(a = 100 * ((D[[s]][[paste0("c_", m)]] == D[[s]]$ref) - (D[[s]]$c_direct == D[[s]]$ref)), l = D[[s]][[paste0("l_", m)]] - D[[s]]$l_direct)
W <- replicate(2000, unlist(I[sample(length(I), replace = TRUE)], use.names = FALSE), simplify = FALSE)
for (m in c("chain", "indep")) for (pr in list(c("mlra", "random"), c("cluster", "random"), c("cluster", "mlra"))) {
  x <- g(pr[1], m); y <- g(pr[2], m); da <- x$a - y$a; dl <- x$l - y$l
  Ba <- vapply(W, function(i) mean(da[i]), 0); Bl <- vapply(W, function(i) mean(dl[i]), 0)
  out[[length(out) + 1]] <- data.table(test = "extrapolation", scheme = paste(pr, collapse = " minus "), contrast = paste(m, "- direct"),
    metric = c("accuracy, points (> 0: gap narrows)", "log loss (< 0: gap narrows)"), est = round(c(mean(da), mean(dl)), 3),
    lo = round(c(q(Ba)[1], q(Bl)[1]), 3), hi = round(c(q(Ba)[2], q(Bl)[2]), 3)) }
S <- rbindlist(out); fwrite(S, file.path(R0, "secondary_tests.csv")); print(S)
# 3. MLRA sizes by outcome in Fig. 5a
M <- fread(file.path(R0, "fig5_by_mlra.csv"))[, out := fifelse(chain_minus_direct_pts > 0, "chain better", fifelse(chain_minus_direct_pts < 0, "direct better", "tied"))]
print(M[, .(MLRAs = .N, pedons = sum(n), median_n = median(n)), by = out])
