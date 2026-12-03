# Sensitivity of tables 1 and 2 to pedons with unreliable coordinates.
# Usage: Rscript 14_coordinate_sensitivity.R   (from this folder; after 11 and 12b)
#
# Drops the pedons in 02_data/derived/coordinate_flags.csv (1,190 at a default point in
# Columbia, Missouri, and 13 outside CONUS) and repeats the MLRA cluster bootstrap of
# 11_cluster_bootstrap.R (same B, seed and clusters). The key does not use coordinates, but
# scenarios D-H take climate from PRISM at the pedon's point, and the MLRA clusters depend
# on them. The published tables are not changed; output goes to summaries/.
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
fl <- fread("../../02_data/derived/coordinate_flags.csv", colClasses = list(character = "pedon_key"))
bad <- k %in% fl$pedon_key; cat("flagged pedons in the key panel:", sum(bad), "of", n, "\n")

# MLRA clusters exactly as in 11: a pedon without MLRA takes that of the nearest labelled pedon
rad <- pi / 180; xyz <- with(X$A, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) {
  D <- tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]); nn[g] <- lab[max.col(D, ties.method = "first")]
}
filled <- m; filled[mm] <- m[nn]

ORD <- sort(unique(unlist(lapply(X, function(d) c(d$ref_order, d$pred_order)))))
kap <- function(T) { N <- sum(T); po <- sum(diag(T)) / N; pe <- sum(rowSums(T) * colSums(T)) / N^2; (po - pe) / (1 - pe) }
boot <- function(keep) {
  i <- which(keep); f <- factor(filled[i]); G <- nlevels(f)
  set.seed(20261201); W <- rmultinom(B, G, rep(1 / G, G))
  maj <- names(which.max(table(X$A$ref_order[i])))
  ratio <- function(ok) { ok <- ok[i]; a <- rowsum(as.numeric(!is.na(ok)), f)[, 1]; b <- rowsum(as.numeric(ok %in% TRUE), f)[, 1]
    list(est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a), n = sum(a)) }
  o <- list(G = G, majority = ratio(X$A$ref_order == maj))
  o$s <- lapply(X, function(d) {
    L <- length(ORD); cell <- factor((match(d$pred_order[i], ORD) - 1L) * L + match(d$ref_order[i], ORD), levels = seq_len(L^2))
    list(order = ratio(d$ref_order == d$pred_order), sub = ratio(d$ref_suborder == d$pred_suborder),
         gg = ratio(d$ref_gg == d$pred_gg), kappa = kap(matrix(tabulate(cell, L^2), L))) })
  o
}
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
A <- boot(rep(TRUE, n)); C <- boot(!bad)
cat("MLRA clusters: all", A$G, "; without flagged", C$G, "\n")
stopifnot(abs(A$s$A$order$est - t1$order_acc[t1$scenario == "A"]) < .0501)   # reproduces table 1

r1 <- function(o, e) round(c(e$est, q(e$b)), 1)
sens <- rbindlist(c(list(data.table(scenario = "majority", label = "majority class")), lapply(seq_along(sc), function(j)
  data.table(scenario = sc[j], label = c(t1$label, t2$label)[j]))))
sens <- unique(sens, by = "scenario")
sens[, c("n_all", "acc_all", "lo_all", "hi_all", "n_clean", "acc_clean", "lo_clean", "hi_clean",
         "kappa_all", "kappa_clean", "sub_all", "sub_clean", "gg_all", "gg_clean") := rbindlist(lapply(scenario, function(s) {
  ea <- if (s == "majority") A$majority else A$s[[s]]$order; ec <- if (s == "majority") C$majority else C$s[[s]]$order
  x <- function(o, kk) if (s == "majority") NA_real_ else if (kk == "kappa") round(o$s[[s]]$kappa, 3) else round(o$s[[s]][[kk]]$est, 1)
  as.list(c(ea$n, r1(A, ea), ec$n, r1(C, ec), x(A, "kappa"), x(C, "kappa"), x(A, "sub"), x(C, "sub"), x(A, "gg"), x(C, "gg"))) }))]
sens[, change_pts := round(acc_clean - acc_all, 1)]
fwrite(sens, file.path(res, "summaries/summary_coordinate_sensitivity.csv"))

dif <- function(o, a, b) { u <- if (a == "majority") o$majority else o$s[[a]]$order; v <- if (b == "majority") o$majority else o$s[[b]]$order
  list(est = u$est - v$est, b = u$b - v$b) }
L <- t2$scenario
prs <- rbind(data.table(a = L[-1], b = L[-length(L)], kind = "ladder step"),
  data.table(a = c("Z7","Z12","Z12","Y","Z12","A","C","H","G","H","S","H"), b = c("Z","Z8","S","V","H","majority","A","C","C","F","majority","G"), kind = "contrast"))
gain <- rbindlist(lapply(seq_len(nrow(prs)), function(j) { a <- dif(A, prs$a[j], prs$b[j]); c0 <- dif(C, prs$a[j], prs$b[j])
  data.table(kind = prs$kind[j], contrast = paste(prs$a[j], "-", prs$b[j]),
    gain_all = round(a$est, 2), lo_all = round(q(a$b)[1], 2), hi_all = round(q(a$b)[2], 2),
    gain_clean = round(c0$est, 2), lo_clean = round(q(c0$b)[1], 2), hi_clean = round(q(c0$b)[2], 2)) }))
fwrite(gain, file.path(res, "summaries/summary_coordinate_sensitivity_gains.csv"))
options(width = 200); print(sens); print(gain)
cat("largest change in order accuracy:", max(abs(sens$change_pts)), "points\n")
