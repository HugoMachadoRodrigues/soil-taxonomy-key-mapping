suppressMessages({library(data.table); library(ranger)}); setDTthreads(1)
a <- commandArgs(TRUE); SMOKE <- length(a) && a[1] == "smoke"
NT <- if (SMOKE) 50 else 150; M <- if (SMOKE) 10 else 25; TH <- 2
d <- readRDS("points.rds"); setnames(d, "y", "north"); cv <- c("elev","slope","tri","tpi5","tpi21","relief11","evi","geology","landcover",
  grep("^(tmean|ppt|tmin|tmax)_", names(d), value = TRUE), "ai_hg")
d <- d[has_diag == TRUE & !is.na(mlra) & smr_clim_hg != "" & ref_order != "Gelisols"]
d <- d[complete.cases(d[, cv, with = FALSE])]
for (k in c("geology","landcover")) d[, (k) := factor(get(k))]
d[, argi := as.integer(argillic | kandic | natric)]
d[, incep := as.integer(cambic | umbric | calcic | gypsic | duripan | fragipan | histic | salic | oxic)]
d[, low := fifelse(argi == 1 & pred_order == "Ultisols", 1L, fifelse(argi == 1 & pred_order %in% c("Alfisols","Mollisols"), 0L, NA_integer_))]
d[, arid := as.integer(smr_clim_hg == "aridic")]
ORD <- sort(unique(d$ref_order)); d[, y := factor(ref_order, ORD)]
key <- function(z) with(z, fcase(organic == 1, "Histosols", spodic == 1, "Spodosols", andic == 1, "Andisols",
  slick == 1, "Vertisols", arid == 1 & mollic == 0 & (argi == 1 | incep == 1), "Aridisols",
  argi == 1 & low == 1, "Ultisols", mollic == 1, "Mollisols", argi == 1, "Alfisols",
  incep == 1, "Inceptisols", default = "Entisols"))
DG <- c("organic","spodic","andic","slick","argi","mollic","incep")
zz <- copy(d)[is.na(low), low := 0L]; d[, ceiling := key(zz)]
set.seed(42)
d[, loc := paste(round(lon, 3), round(lat, 3))]
gf <- function(g) { u <- unique(g); sample(rep_len(1:10, length(u)))[match(g, u)] }
d[, f_random := gf(loc)]; d[, f_mlra := gf(mlra)]
d[, f_cluster := kmeans(cbind(x, north), 10, nstart = 20, iter.max = 100)$cluster]
saveRDS(d, "test_data.rds")
cat("n", nrow(d), "MLRAs", uniqueN(d$mlra), " ceiling acc", mean(d$ceiling == d$ref_order), "\n")
m <- d[, .(x = mean(x), n = mean(north), sx = sd(x), sn = sd(north), N = .N), by = mlra]
cat("median within-MLRA sd (km)", median(sqrt(m$sx^2 + m$sn^2), na.rm = TRUE)/1e3, "\n")
rf <- function(X, y) ranger(x = X, y = y, probability = TRUE, num.trees = NT, min.node.size = 5,
  respect.unordered.factors = "order", num.threads = TH, seed = 1)
bin <- function(X, y) if (uniqueN(y) < 2) mean(y) else rf(X, factor(y, 0:1))
pb <- function(m, X) if (is.numeric(m)) rep(m, nrow(X)) else predict(m, X, num.threads = TH)$predictions[, "1"]
one <- function(sch, k) {
  o <- sprintf("folds/%s_%02d.rds", sch, k); if (file.exists(o) && !SMOKE) return(invisible())
  te <- d[[paste0("f_", sch)]] == k; tr <- !te; Xtr <- as.data.frame(d[tr, cv, with = FALSE]); Xte <- as.data.frame(d[te, cv, with = FALSE])
  n <- nrow(Xte); t0 <- Sys.time()
  P <- predict(rf(Xtr, d$y[tr]), Xte, num.threads = TH)$predictions
  full <- matrix(0, n, length(ORD), dimnames = list(NULL, ORD)); full[, colnames(P)] <- P; pd <- full
  sim <- function(chain) {
    set.seed(100 + k); i <- rep(seq_len(n), M); Z <- data.table(arid = d$arid[te][i]); par <- character(0)
    for (g in DG) {
      if (chain && length(par)) {
        mm <- bin(cbind(Xtr, as.data.frame(d[tr, par, with = FALSE])), d[[g]][tr])
        p <- pb(mm, cbind(Xte[i, , drop = FALSE], as.data.frame(Z[, par, with = FALSE])))
      } else p <- pb(bin(Xtr, d[[g]][tr]), Xte)[i]
      Z[, (g) := as.integer(runif(.N) < p)]; par <- c(par, g)
    }
    kx <- tr & !is.na(d$low) ; pl <- pb(bin(as.data.frame(d[kx, cv, with = FALSE]), d$low[kx]), Xte)[i]
    Z[, low := as.integer(runif(.N) < pl)]
    cls <- factor(key(Z), ORD); q <- matrix(table(factor(i, seq_len(n)), cls), n, dimnames = list(NULL, ORD))/M
    pri <- as.numeric(table(d$y[tr])/sum(tr)); sweep(q * M, 2, pri, "+")/(M + 1)
  }
  res <- list(id = d$pedon_key[te], mlra = d$mlra[te], ref = d$ref_order[te], direct = pd, chain = sim(TRUE), indep = sim(FALSE))
  saveRDS(res, o); cat(sch, k, "n", n, round(difftime(Sys.time(), t0, units = "secs")), "s",
    sprintf("acc d %.3f c %.3f i %.3f\n", mean(ORD[max.col(pd)] == res$ref), mean(ORD[max.col(res$chain)] == res$ref), mean(ORD[max.col(res$indep)] == res$ref)))
}
dir.create("folds", showWarnings = FALSE)
if (SMOKE) { one("mlra", 1); file.remove("folds/mlra_01.rds") } else for (s in c("mlra","cluster","random")) for (k in 1:10) one(s, k)
cat("DONE\n")
