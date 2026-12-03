# Agreement between expert classifications, as a reference for the agreement of the key.
# Usage: Rscript 21_expert_labels.R   (from this folder)
#
# The KSSL holds up to three classifications of a pedon: as sampled (samp_, the reference of
# the article), as correlated (corr_) and by the Soil Survey Laboratory (SSL_). For the pedons
# that have a second classification, we compare the two experts at order level, and the order
# from the key (scenario H) with each of them. A record-coherence check follows: for the
# pedons recorded as Mollisols that H keyed as Alfisols, whether NASIS records a mollic epipedon.
# Same clusters, B and seed as 11_cluster_bootstrap.R.
# Inputs: per-pedon results of H; KSSL GeoPackage and NASIS snapshot (first run only: the labels
# of the panel are cached in 02_data/derived/kssl_reference_labels.csv.gz).
# Writes 04_results/A_key_ceiling/summaries/expert_labels.csv and expert_labels_mollic.csv.
suppressMessages(library(data.table)); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; RAW <- Sys.getenv("KSSL_RAW", "../../02_data/raw")
cache <- "../../02_data/derived/kssl_reference_labels.csv.gz"; B <- 2000L
nz <- function(x) { x <- tolower(trimws(x)); x[x == ""] <- NA; x }

h <- fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_H.csv.gz'", res), colClasses = list(character = "pedon_key"))
h[, `:=`(ref = nz(ref_order), pred = nz(pred_order))]

if (!file.exists(cache)) {
  con <- DBI::dbConnect(RSQLite::SQLite(), file.path(RAW, "ncss_labdata.gpkg"))
  m <- as.data.table(DBI::dbGetQuery(con, paste("SELECT pedon_key, peiid,",
    "samp_taxorder, samp_taxsuborder, samp_taxgrtgroup, samp_classdate,",
    "corr_taxorder, corr_taxsuborder, corr_taxgrtgroup, corr_classdate,",
    "SSL_taxorder, SSL_taxsuborder, SSL_taxgrtgroup, SSL_classdate FROM lab_combine_nasis_ncss")))
  DBI::dbDisconnect(con)
  m[, pedon_key := as.character(pedon_key)]
  m <- unique(m, by = "pedon_key")[pedon_key %in% h$pedon_key]
  fwrite(m, cache)
}
m <- fread(cache, colClasses = list(character = "pedon_key"))
d <- merge(h[, .(pedon_key, ref, pred, mlra, lat, lon)], m, by = "pedon_key")
d[, `:=`(s = nz(samp_taxorder), c = nz(corr_taxorder), l = nz(SSL_taxorder))]
stopifnot(nrow(d) == nrow(h), all(d$ref == d$s))

# clusters: recorded MLRA, else that of the nearest pedon with one (as in 11_cluster_bootstrap.R)
setkey(d, pedon_key); miss <- is.na(d$mlra)
rad <- pi / 180; xyz <- with(d, cbind(cos(lat*rad)*cos(lon*rad), cos(lat*rad)*sin(lon*rad), sin(lat*rad)))
lab <- which(!miss); mm <- which(miss); nn <- integer(length(mm))
for (g in split(seq_along(mm), ceiling(seq_along(mm) / 200))) {
  D <- tcrossprod(xyz[mm[g], , drop = FALSE], xyz[lab, ]); nn[g] <- lab[max.col(D, ties.method = "first")] }
filled <- d$mlra; filled[mm] <- d$mlra[nn]
f <- factor(filled); G <- nlevels(f); stopifnot(G == 260)
set.seed(20261201); W <- rmultinom(B, G, rep(1 / G, G))
ratio <- function(ok) { a <- rowsum(as.numeric(!is.na(ok)), f)[, 1]; b <- rowsum(as.numeric(ok %in% TRUE), f)[, 1]
  list(n = sum(!is.na(ok)), est = 100 * sum(b) / sum(a), b = 100 * colSums(W * b) / colSums(W * a)) }
q <- function(b) quantile(b, c(.025, .975), names = FALSE)
row <- function(lab, e) { c0 <- q(e$b); data.table(quantity = lab, n = e$n, est = round(e$est, 2), lo = round(c0[1], 2), hi = round(c0[2], 2)) }
dif <- function(lab, u, v) { c0 <- q(u$b - v$b); data.table(quantity = lab, n = u$n, est = round(u$est - v$est, 2), lo = round(c0[1], 2), hi = round(c0[2], 2)) }

out <- list()
for (v in c(correlated = "c", laboratory = "l")) {
  nm <- names(which(c(correlated = "c", laboratory = "l") == v)); has <- !is.na(d[[v]])
  only <- function(x) ifelse(has, x, NA)
  out[[length(out) + 1]] <- row(paste0(nm, ": experts agree"), ratio(only(d$s == d[[v]])))
  ks <- ratio(only(d$pred == d$s)); kv <- ratio(only(d$pred == d[[v]]))
  out[[length(out) + 1]] <- row(paste0(nm, ": key = as sampled"), ks)
  out[[length(out) + 1]] <- row(paste0(nm, ": key = ", nm), kv)
  out[[length(out) + 1]] <- dif(paste0(nm, ": key = ", nm, " minus key = as sampled"), kv, ks)
  out[[length(out) + 1]] <- row(paste0(nm, ": key = either"), ratio(only(d$pred == d$s | d$pred == d[[v]])))
  dis <- has & d$s != d[[v]]
  out[[length(out) + 1]] <- row(paste0(nm, ", experts disagree: key = as sampled"), ratio(ifelse(dis, d$pred == d$s, NA)))
  out[[length(out) + 1]] <- row(paste0(nm, ", experts disagree: key = ", nm), ratio(ifelse(dis, d$pred == d[[v]], NA)))
  # which classification is later, where both are dated
  ds <- as.IDate(substr(d$samp_classdate, 1, 10)); dv <- as.IDate(substr(d[[paste0(c(c = "corr", l = "SSL")[[v]], "_classdate")]], 1, 10))
  later <- dis & !is.na(ds) & !is.na(dv) & dv > ds
  out[[length(out) + 1]] <- data.table(quantity = paste0(nm, ", experts disagree: second classification dated later"),
    n = sum(dis & !is.na(ds) & !is.na(dv)), est = round(100 * sum(later) / sum(dis & !is.na(ds) & !is.na(dv)), 2), lo = NA, hi = NA)
}
out <- rbindlist(out); fwrite(out, file.path(res, "summaries/expert_labels.csv")); print(out)

# record coherence: recorded Mollisols keyed as Alfisols in H, mollic epipedon in NASIS?
nas <- DBI::dbConnect(RSQLite::SQLite(), file.path(RAW, "NASIS_Morphological_09142021.sqlite"))
mol <- unique(as.data.table(DBI::dbGetQuery(nas, "SELECT DISTINCT peiidref AS peiid FROM pediagfeatures WHERE featkind = 'Mollic epipedon'"))$peiid)
anyd <- unique(as.data.table(DBI::dbGetQuery(nas, "SELECT DISTINCT peiidref AS peiid FROM pediagfeatures"))$peiid)
DBI::dbDisconnect(nas)
grp <- function(sel, lab) { x <- d[sel]; wd <- x$peiid %in% anyd
  data.table(group = lab, n = nrow(x), with_features = sum(wd), mollic_recorded = sum(x$peiid %in% mol),
             pct_of_with_features = round(100 * sum(x$peiid %in% mol) / sum(wd), 1)) }
mc <- rbind(grp(d$ref == "mollisols" & d$pred == "alfisols", "recorded Mollisols keyed as Alfisols"),
            grp(d$ref == "mollisols" & d$pred == "mollisols", "recorded Mollisols keyed as Mollisols"),
            grp(d$ref == "alfisols" & d$pred == "alfisols", "recorded Alfisols keyed as Alfisols"))
fwrite(mc, file.path(res, "summaries/expert_labels_mollic.csv")); print(mc)
