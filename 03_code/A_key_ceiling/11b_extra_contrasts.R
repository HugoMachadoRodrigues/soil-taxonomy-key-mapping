# Paired contrasts cited in the Results that 11_cluster_bootstrap.R does not report.
# Usage: Rscript 11b_extra_contrasts.R   (from this folder)
# Same clusters (recorded MLRA, else that of the nearest pedon with one), same B = 2000 and seed
# 20261201 as 11_cluster_bootstrap.R, so the resamples are identical and the intervals comparable.
# Writes 04_results/A_key_ceiling/summaries/summary_extra_contrasts.csv.
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; B <- 2000L; norm <- function(x) tolower(trimws(x))
rd <- function(s) {
  d <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", res, s),
             colClasses = list(character = "pedon_key"))
  for (v in c("ref_order", "pred_order", "ref_suborder", "pred_suborder", "ref_gg", "pred_gg")) set(d, j = v, value = norm(d[[v]]))
  setkey(d, pedon_key); d
}
sc <- c("A","B","C","D","E","F","G","H","S","T","U"); X <- lapply(setNames(sc, sc), rd)
k <- X$A$pedon_key; stopifnot(all(vapply(X, function(d) identical(d$pedon_key, k), NA)))
n <- length(k); m <- X$A$mlra; miss <- is.na(m)
rad <- pi / 180; xyz <- with(X$A, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) {
  D <- tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]); nn[g] <- lab[max.col(D, ties.method = "first")] }
filled <- m; filled[mm] <- m[nn]
f <- factor(filled); G <- nlevels(f); stopifnot(G == 260)
set.seed(20261201); W <- rmultinom(B, G, rep(1 / G, G))
ratio <- function(ok) { a <- rowsum(as.numeric(!is.na(ok)), f)[, 1]; b <- rowsum(as.numeric(ok %in% TRUE), f)[, 1]
  list(est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a)) }
# a pedon counts at a level if it has a recorded class there; a missing prediction is wrong (3 Dec 2026)
lv <- function(r, p) { v <- !is.na(r) & r != ""; ifelse(v, !is.na(p) & p != "" & r == p, NA) }
acc <- function(s, lev) { d <- X[[s]]; switch(lev, order = ratio(d$ref_order == d$pred_order),
  suborder = ratio(lv(d$ref_suborder, d$pred_suborder)), gg = ratio(lv(d$ref_gg, d$pred_gg))) }
# recall of one order: accuracy among the pedons of that reference order
rec <- function(s, o) { d <- X[[s]]; ok <- ifelse(d$ref_order == o, d$pred_order == o, NA); ratio(ok) }
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
one <- function(lab, u, v) { e <- u$est - v$est; c0 <- q(u$b - v$b); data.table(contrast = lab, est = round(e, 2), lo = round(c0[1], 2), hi = round(c0[2], 2)) }
P <- list(
  one("order: B - A", acc("B","order"), acc("A","order")),
  one("order: C - B", acc("C","order"), acc("B","order")),
  one("order: D - C", acc("D","order"), acc("C","order")),
  one("order: E - C", acc("E","order"), acc("C","order")),
  one("order: F - E", acc("F","order"), acc("E","order")),
  one("order: T - S", acc("T","order"), acc("S","order")),
  one("order: U - S", acc("U","order"), acc("S","order")),
  one("suborder: H - F", acc("H","suborder"), acc("F","suborder")),
  one("great group: H - F", acc("H","gg"), acc("F","gg")),
  one("suborder: H - C", acc("H","suborder"), acc("C","suborder")),
  one("great group: H - C", acc("H","gg"), acc("C","gg")),
  one("recall aridisols: H - F", rec("H","aridisols"), rec("F","aridisols")),
  one("recall aridisols: H - G", rec("H","aridisols"), rec("G","aridisols")),
  one("order: F - C", acc("F","order"), acc("C","order")),
  one("suborder: F - C", acc("F","suborder"), acc("C","suborder")),
  one("great group: F - C", acc("F","gg"), acc("C","gg")))
# is the clay-film step larger than the structure step? paired: (X - W) - (W - V)
L2 <- lapply(setNames(c("V","W","X"), c("V","W","X")), function(s) { d <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", res, s),
  colClasses = list(character = "pedon_key")); setkey(d, pedon_key); stopifnot(identical(d$pedon_key, k)); ratio(norm(d$ref_order) == norm(d$pred_order)) })
dd <- list(est = (L2$X$est - L2$W$est) - (L2$W$est - L2$V$est), b = (L2$X$b - L2$W$b) - (L2$W$b - L2$V$b))
P[[length(P) + 1]] <- one("order: (X - W) - (W - V)", dd, list(est = 0, b = 0))
for (s in c("U","T")) { u <- acc(s, "order"); c0 <- q(u$b); P[[length(P) + 1]] <- data.table(contrast = paste("order accuracy:", s), est = round(u$est, 2), lo = round(c0[1], 2), hi = round(c0[2], 2)) }
P <- rbindlist(P); fwrite(P, file.path(res, "summaries/summary_extra_contrasts.csv")); print(P)
