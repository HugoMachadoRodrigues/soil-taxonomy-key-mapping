# Spatially clustered confidence intervals for tables 1 and 2.
# Usage: Rscript 11_cluster_bootstrap.R   (from this folder)
#
# Percentile bootstrap (B = 2000, seed 20261201): whole MLRAs are resampled with
# replacement and every scenario uses the same resamples, so gains are paired.
# Primary clusters: recorded MLRA; a pedon without one takes the MLRA of the nearest
# pedon that has one. Sensitivity: drop those pedons; 2-degree grid blocks.
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; tab <- "../../01_manuscript/tables"
B <- 2000L; norm <- function(x) tolower(trimws(x))

rd <- function(s) {
  d <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", res, s),
             colClasses = list(character = "pedon_key"))
  for (v in c("ref_order", "pred_order", "ref_suborder", "pred_suborder", "ref_gg", "pred_gg"))
    set(d, j = v, value = norm(d[[v]]))
  setkey(d, pedon_key); stopifnot(!anyDuplicated(d$pedon_key)); d
}
t1 <- fread(file.path(tab, "table1_key_ceiling.csv")); t2 <- fread(file.path(tab, "table2_attribute_ladder.csv"))
sc <- c(t1$scenario, t2$scenario); X <- lapply(setNames(sc, sc), rd)
k <- X$A$pedon_key; stopifnot(all(vapply(X, function(d) identical(d$pedon_key, k), NA)))
n <- length(k); m <- X$A$mlra; miss <- is.na(m)

# nearest labelled pedon on the sphere
rad <- pi / 180; xyz <- with(X$A, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm)); km <- numeric(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) {
  D <- tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]); j <- max.col(D, ties.method = "first")
  nn[g] <- lab[j]; km[g] <- 6371 * acos(pmin(1, D[cbind(seq_along(g), j)]))
}
filled <- m; filled[mm] <- m[nn]
cat("n", n, "; MLRA missing", length(mm), "; distance to the pedon used, km: median", round(median(km), 1),
    ", 95th pct", round(quantile(km, .95), 1), ", max", round(max(km), 1), "\n")

ORD <- sort(unique(unlist(lapply(X, function(d) c(d$ref_order, d$pred_order)))))
maj <- names(which.max(table(X$A$ref_order)))
kap <- function(T) { N <- sum(T); po <- sum(diag(T)) / N; pe <- sum(rowSums(T) * colSums(T)) / N^2; (po - pe) / (1 - pe) }
bal <- function(T) { r <- rowSums(T); mean((diag(T) / r)[r > 0]) }
# suborder and great group: a pedon counts if it has a recorded class at that level; a missing
# prediction for it counts as wrong (3 Dec 2026; before, the denominator was all 26,726 pedons)
lv <- function(r, p) { v <- !is.na(r) & r != ""; ifelse(v, !is.na(p) & p != "" & r == p, NA) }

boot <- function(cl, keep = rep(TRUE, n), full = TRUE) {
  i <- which(keep); f <- factor(cl[i]); G <- nlevels(f)
  set.seed(20261201); W <- rmultinom(B, G, rep(1 / G, G)); NG <- as.numeric(table(f))
  ratio <- function(ok) { ok <- ok[i]; a <- rowsum(as.numeric(!is.na(ok)), f)[, 1]; b <- rowsum(as.numeric(ok %in% TRUE), f)[, 1]
    list(est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a)) }
  o <- list(G = G, max = max(NG), majority = ratio(X$A$ref_order == maj))
  o$s <- lapply(X, function(d) {
    z <- list(order = ratio(d$ref_order == d$pred_order))
    if (full) {
      z$sub <- ratio(lv(d$ref_suborder, d$pred_suborder)); z$gg <- ratio(lv(d$ref_gg, d$pred_gg))
      L <- length(ORD); cell <- factor((match(d$pred_order[i], ORD) - 1L) * L + match(d$ref_order[i], ORD), levels = seq_len(L^2))
      C <- crossprod(matrix(as.numeric(table(f, cell)), G), W)              # cells x B
      z$T <- matrix(tabulate(cell, L^2), L)
      z$kappa <- list(est = kap(z$T), b = apply(C, 2, function(v) kap(matrix(v, L))))
      z$bal <- list(est = 100 * bal(z$T), b = 100 * apply(C, 2, function(v) bal(matrix(v, L))))
    }
    z })
  o
}
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
R <- list(mlra = boot(filled), dropped = boot(m, !miss, FALSE),
          grid = boot(paste(floor(X$A$lat / 2), floor(X$A$lon / 2)), full = FALSE))
P <- R$mlra
cat("clusters:", sapply(R, `[[`, "G"), "; largest:", sapply(R, `[[`, "max"), "\n")

# check: the estimates must reproduce the published tables
chk <- function(t) for (j in seq_len(nrow(t))) { z <- P$s[[t$scenario[j]]]
  stopifnot(abs(z$order$est - t$order_acc[j]) < .0501, abs(z$kappa$est - t$order_kappa[j]) < .000501, abs(z$bal$est - t$order_balacc[j]) < .0501)
}
chk(t1); chk(t2); cat("estimates reproduce tables 1 and 2\n")

row <- function(s, name, e, d) { c0 <- q(e$b); data.table(scenario = s, metric = name, estimate = round(e$est, d), lo = round(c0[1], d), hi = round(c0[2], d)) }
long <- rbindlist(c(list(row("majority", "order_acc", P$majority, 2)), lapply(sc, function(s) { z <- P$s[[s]]
  rbind(row(s, "order_acc", z$order, 2), row(s, "order_balacc", z$bal, 2), row(s, "order_kappa", z$kappa, 4),
        row(s, "suborder_acc", z$sub, 2), row(s, "gg_acc", z$gg, 2)) })))
fwrite(long, file.path(res, "summaries/summary_cluster_bootstrap.csv"))

dif <- function(o, a, b) { u <- if (a == "majority") o$majority else o$s[[a]]$order; v <- if (b == "majority") o$majority else o$s[[b]]$order
  list(est = u$est - v$est, b = u$b - v$b) }
L <- t2$scenario
prs <- rbind(data.table(a = L[-1], b = L[-length(L)], kind = "ladder step"),
  data.table(a = c("Z7","Z12","Z12","Y","Z12","A","C","H","G","H","S","H"), b = c("Z","Z8","S","V","H","majority","A","C","C","F","majority","G"), kind = "contrast"))
gain <- rbindlist(lapply(seq_len(nrow(prs)), function(j) { one <- function(o) { e <- dif(o, prs$a[j], prs$b[j]); c(e$est, q(e$b)) }
  x <- one(R$mlra); y <- one(R$dropped); w <- one(R$grid)
  data.table(kind = prs$kind[j], contrast = paste(prs$a[j], "-", prs$b[j]), gain_pts = x[1], lo = x[2], hi = x[3],
    gain_dropped = y[1], lo_dropped = y[2], hi_dropped = y[3], lo_grid = w[2], hi_grid = w[3]) }))
nm <- names(gain)[-(1:2)]; gain[, (nm) := lapply(.SD, round, 2), .SDcols = nm]
fwrite(gain, file.path(res, "summaries/summary_cluster_bootstrap_gains.csv"))

sens <- rbindlist(lapply(sc, function(s) { f <- function(o) { e <- o$s[[s]]$order; c(e$est, q(e$b)) }
  x <- f(R$mlra); y <- f(R$dropped); w <- f(R$grid)
  nb <- 100 * binom.test(round(x[1] / 100 * n), n)$conf.int
  data.table(scenario = s, acc = x[1], lo_naive = nb[1], hi_naive = nb[2], lo_mlra = x[2], hi_mlra = x[3],
    acc_dropped = y[1], lo_dropped = y[2], hi_dropped = y[3], lo_grid = w[2], hi_grid = w[3], width_ratio = (x[3] - x[2]) / (nb[2] - nb[1])) }))
nm <- names(sens)[-1]; sens[, (nm) := lapply(.SD, round, 2), .SDcols = nm]
fwrite(sens, file.path(res, "summaries/summary_cluster_bootstrap_sensitivity.csv"))

# manuscript tables: the MLRA interval replaces the interval that ignored clustering
fm <- function(e, d = 1) { c0 <- round(q(e$b), d) + 0; sprintf(paste0("%.", d, "f to %.", d, "f"), c0[1], c0[2]) }
g <- function(s, k) P$s[[s]][[k]]
t1[, `:=`(suborder_acc = sapply(scenario, function(s) round(g(s, "sub")$est, 1)), gg_acc = sapply(scenario, function(s) round(g(s, "gg")$est, 1)))]
t1[, `:=`(order_ci = sapply(scenario, function(s) fm(g(s, "order"))), kappa_ci = sapply(scenario, function(s) fm(g(s, "kappa"), 3)),
  suborder_ci = sapply(scenario, function(s) fm(g(s, "sub"))), gg_ci = sapply(scenario, function(s) fm(g(s, "gg"))))]
t2[, `:=`(order_ci = sapply(scenario, function(s) fm(g(s, "order"))), kappa_ci = sapply(scenario, function(s) fm(g(s, "kappa"), 3)),
  gain_pts = c(NA, sapply(2:.N, function(j) round(dif(P, scenario[j], scenario[j - 1])$est, 1))),   # from unrounded accuracies (2 Dec 2026: Y was 10.6, Z6 0.1)
  gain_ci = c(NA, sapply(2:.N, function(j) fm(dif(P, scenario[j], scenario[j - 1])))))]
setcolorder(t1, c("scenario","label","n","order_acc","order_ci","order_balacc","order_kappa","kappa_ci","suborder_acc","suborder_ci","gg_acc","gg_ci"))
setcolorder(t2, c("scenario","label","order_acc","order_ci","gain_pts","gain_ci","order_balacc","order_kappa","kappa_ci"))
fwrite(t1, file.path(tab, "table1_key_ceiling.csv")); fwrite(t2, file.path(tab, "table2_attribute_ladder.csv"))
cat("\nmajority", maj, round(P$majority$est, 1), "[", fm(P$majority), "]\n"); print(t1); print(t2); print(sens); print(gain)
