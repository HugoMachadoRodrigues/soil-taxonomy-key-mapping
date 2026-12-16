# Figure 6: hybrid minus direct. Usage: Rscript 04_figure6.R   (from this folder)
# Reads the fold results of 02_test.R (v3) from 04_results/B_direct_vs_hybrid/folds; a
# validation scheme is drawn only when its 10 folds are there, so rerun when the random
# folds end. Intervals: the same bootstrap and seed as 03_summary.R (whole MLRAs for the
# random and MLRA schemes, the 10 clusters for the cluster scheme), so they match it.
# (a) MLRAs left out whole: chain - direct accuracy in each MLRA, at the mean position of
#     its pedons (MLRA v5.2 boundaries as context lines, ../mlra_boundaries.R; state outlines from 'maps').
# (b) chain and independent hybrids minus direct, accuracy and log loss, by scheme, planned (25 draws)
#     and exact probabilities, from Table 5 (01_manuscript/tables/table5_direct_vs_hybrid.csv).
suppressMessages({library(data.table); library(sf); library(ggplot2); library(patchwork); library(ggtext)}); setDTthreads(1); sf_use_s2(FALSE)
source("../fig_theme.R"); FIGDIR <- "../../01_manuscript/figures"
fo <- "../../04_results/B_direct_vs_hybrid/folds"; fig <- "../../01_manuscript/figures"
ORD <- c("Alfisols","Andisols","Aridisols","Entisols","Histosols","Inceptisols","Mollisols","Spodosols","Ultisols","Vertisols")
set.seed(7); S <- list(); U <- list()
for (s in c("random", "mlra", "cluster")) {
  fs <- list.files(fo, paste0("^", s, "_"), full.names = TRUE); if (length(fs) < 10) next
  R <- lapply(fs, readRDS); ref <- unlist(lapply(R, `[[`, "ref")); ml <- unlist(lapply(R, `[[`, "mlra"))
  fold <- rep(seq_along(R), lengths(lapply(R, `[[`, "ref"))); id <- unlist(lapply(R, `[[`, "id"))
  P <- lapply(c(direct = "direct", chain = "chain", indep = "indep"), function(m) do.call(rbind, lapply(R, `[[`, m)))
  stopifnot(all(sapply(P, function(p) identical(colnames(p), ORD))))
  cl <- lapply(P, function(p) ORD[max.col(p, ties.method = "first")])
  ll <- lapply(P, function(p) { p <- pmax(p, 1e-3); p <- p / rowSums(p); -log(p[cbind(seq_along(ref), match(ref, ORD))]) })
  unit <- if (s == "cluster") fold else ml
  for (m in c("chain", "indep")) {
    dt <- data.table(u = unit, a = (cl[[m]] == ref) - (cl$direct == ref), l = ll[[m]] - ll$direct)[, .(n = .N, a = sum(a), l = sum(l)), by = u]
    B <- replicate(2000, { z <- dt[sample(.N, replace = TRUE)]; c(sum(z$a), sum(z$l)) / sum(z$n) })
    S[[length(S) + 1]] <- data.table(scheme = s, model = m, metric = c("Accuracy, points (> 0: hybrid better)", "Log loss (< 0: hybrid better)"),
      est = c(100, 1) * c(sum(dt$a), sum(dt$l)) / sum(dt$n), lo = c(100, 1) * apply(B, 1, quantile, .025), hi = c(100, 1) * apply(B, 1, quantile, .975))
  }
  if (s == "mlra") U <- data.table(id, mlra = ml, d = 100 * ((cl$chain == ref) - (cl$direct == ref)))
}
S <- rbindlist(S); print(S, digits = 3)

## (a) map
a <- fread(cmd = "gunzip -c ../../02_data/derived/sites.csv.gz", select = c("pedon_key", "lon", "lat"))
U <- merge(U, a, by.x = "id", by.y = "pedon_key"); stopifnot(nrow(U) == 12660)
xy <- st_coordinates(st_transform(st_as_sf(U, coords = c("lon", "lat"), crs = 4326), 5070)); U[, `:=`(x = xy[, 1], y = xy[, 2])]
M <- U[, .(n = .N, d = mean(d), x = mean(x), y = mean(y)), by = mlra][order(-n)]
cat("MLRAs:", nrow(M), "; chain better in", sum(M$d > 0), ", worse in", sum(M$d < 0), ", tied in", sum(M$d == 0),
    "; weighted mean", round(weighted.mean(M$d, M$n), 2), "; clamped at +-40:", sum(abs(M$d) > 40), "\n")
st <- st_transform(st_make_valid(st_as_sf(maps::map("state", plot = FALSE, fill = TRUE))), 5070)
source("../mlra_boundaries.R"); ml <- mlra_lines()
nb <- c(sum(M$d > 0), sum(M$d < 0), sum(M$d == 0))
pa <- ggplot() + geom_sf(data = st, fill = land, colour = NA) + geom_sf(data = ml, fill = NA, colour = "#dedbd2", linewidth = .08) +
  geom_sf(data = st, fill = NA, colour = "#a9a69c", linewidth = .15) +
  geom_point(data = M, aes(x, y, size = n, fill = pmax(-40, pmin(40, d))), shape = 21, colour = paper, stroke = .3) +
  scale_fill_gradient2(low = DIV[["neg"]], mid = DIV[["mid"]], high = DIV[["pos"]], midpoint = 0, limits = c(-40, 40), breaks = c(-40, -20, 0, 20, 40),
    labels = c("−40 or less", "−20", "0", "+20", "+40 or more"), name = "Hybrid minus direct accuracy in the MLRA (points; red: direct better, blue: hybrid better)") +
  scale_size_area(max_size = 5.5, breaks = c(10, 50, 200), name = "Pedons") + coord_sf(crs = 5070, datum = NA) +
  labs(title = sprintf("(a) Whole MLRAs left out: the hybrid (chain, 25 draws) is better in %d MLRAs, worse in %d and tied in %d", nb[1], nb[2], nb[3])) +
  guides(fill = guide_colourbar(order = 1, title.position = "top", barwidth = unit(60, "mm"), barheight = unit(2.2, "mm")),
         size = guide_legend(order = 2, title.position = "top", override.aes = list(fill = "#b9b5aa", colour = paper))) +
  theme_paper() + theme(axis.text = element_blank(), axis.title = element_blank(), axis.title.x = element_blank(), axis.line.x = element_blank(), panel.grid = element_blank(),
    legend.text = element_text(size = 6.3), legend.title = element_text(size = 6.8), legend.position = "bottom", legend.box.spacing = unit(1, "mm"),
    legend.spacing.x = unit(8, "mm"), legend.justification = "center", plot.margin = margin(4, 6, 12, 4))

## (b) intervals, from Table 5
T5 <- fread("../../01_manuscript/tables/table5_direct_vs_hybrid.csv")
dir5 <- T5[model == "direct", .(scheme, dacc = order_acc)]
T5 <- T5[model != "direct"][, `:=`(prob = ifelse(grepl("exact", model), "exact sum of probabilities", "25 draws (planned)"),
                                    struct = ifelse(grepl("chain", model), "classifier chain", "independent"))]
T5 <- merge(T5, dir5, by = "scheme")
sl <- c(random = "Random folds", `whole MLRAs` = "Whole MLRAs left out", `ten regions` = "Ten regions left out",
        `MLRA polygons v5.2` = "Whole MLRAs, v5.2 polygons")
T5[, sch := factor(sprintf("%s\n(direct: %.1f%%)", sl[scheme], dacc),
                   levels = rev(sprintf("%s\n(direct: %.1f%%)", sl[names(sl)], dir5[match(names(sl), dir5$scheme)]$dacc)))]
MA <- "Accuracy, hybrid minus direct (points)\n← direct better     hybrid better →"
ML <- "Log loss, hybrid minus direct\n← hybrid better     direct better →"
long <- rbind(T5[, .(sch, prob, struct, metric = MA, est = acc_diff, lo = acc_lo, hi = acc_hi)],
              T5[, .(sch, prob, struct, metric = ML, est = ll_diff, lo = ll_lo, hi = ll_hi)])
long[, grp := interaction(prob, struct)]
pd <- position_dodge(width = .72)
pb <- ggplot(long, aes(est, sch, group = grp)) + geom_vline(xintercept = 0, colour = ink3, linewidth = .4) +
  geom_errorbar(aes(xmin = lo, xmax = hi, colour = prob), orientation = "y", width = 0, linewidth = .55, position = pd) +
  geom_point(aes(fill = prob, shape = struct), size = 1.9, colour = paper, stroke = .35, position = pd) +
  facet_wrap(~metric, scales = "free_x") +
  scale_colour_manual(values = c(`25 draws (planned)` = "#8c887d", `exact sum of probabilities` = ACC), name = "Probabilities:") +
  scale_fill_manual(values = c(`25 draws (planned)` = "#8c887d", `exact sum of probabilities` = ACC), name = "Probabilities:") +
  scale_shape_manual(values = c(`classifier chain` = 21, independent = 24), name = "Hybrid:") +
  scale_x_continuous(n.breaks = 5, expand = expansion(c(.08, .08))) +
  guides(colour = "none", fill = guide_legend(order = 1, override.aes = list(shape = 21, size = 2.4)),
         shape = guide_legend(order = 2, override.aes = list(fill = ink2, size = 2.4))) +
  labs(title = "(b) Overall difference from the direct model, with 95% intervals", x = NULL, y = NULL) +
  theme_paper() + theme(axis.text.y = element_text(hjust = 1, lineheight = 1.05, colour = ink), panel.grid.major.y = element_blank(),
    legend.position = "bottom", legend.justification = "left", legend.location = "plot", panel.spacing.x = unit(6, "mm"),
    strip.text = element_text(margin = margin(2, 0, 4, 0), lineheight = 1.15))
g <- free(pa) / pb + plot_layout(heights = c(1.35, 1))
save_fig(g, "direct_vs_hybrid", 17, 16)
fwrite(M[, .(mlra_key = mlra, n, chain_minus_direct_pts = round(d, 2), x_5070 = round(x), y_5070 = round(y))], "../../04_results/B_direct_vs_hybrid/fig6_by_mlra.csv")
fwrite(S[, .(scheme, model, metric, est = round(est, 4), lo = round(lo, 4), hi = round(hi, 4))], "../../04_results/B_direct_vs_hybrid/fig6_intervals.csv")
