# Figure 5: hybrid minus direct. Usage: Rscript 04_figure5.R   (from this folder)
# Reads the fold results of 02_test.R (v3) from 04_results/B_direct_vs_hybrid/folds; a
# validation scheme is drawn only when its 10 folds are there, so rerun when the random
# folds end. Intervals: the same bootstrap and seed as 03_summary.R (whole MLRAs for the
# random and MLRA schemes, the 10 clusters for the cluster scheme), so they match it.
# (a) MLRAs left out whole: chain - direct accuracy in each MLRA, at the mean position of
#     its pedons (MLRA v5.2 boundaries as context lines, ../mlra_boundaries.R; state outlines from 'maps').
# (b) chain and independent hybrids minus direct, accuracy and log loss, by scheme.
suppressMessages({library(data.table); library(sf); library(ggplot2); library(patchwork)}); setDTthreads(1); sf_use_s2(FALSE)
fo <- "../../04_results/B_direct_vs_hybrid/folds"; fig <- "../../01_manuscript/figures"
ink <- "#0b0b0b"; ink2 <- "#52514e"; grid <- "#e1e0d9"; blue <- "#2a78d6"; warm <- "#c4581f"; mid <- "#e9e8e3"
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
pa <- ggplot() + geom_sf(data = st, fill = "#f9f9f7", colour = NA) + geom_sf(data = ml, fill = NA, colour = "#c9c7c0", linewidth = .12) +
  geom_sf(data = st, fill = NA, colour = "#898781", linewidth = .2) +
  geom_point(data = M, aes(x, y, size = n, fill = pmax(-40, pmin(40, d))), shape = 21, colour = "white", stroke = .35) +
  scale_fill_gradient2(low = warm, mid = mid, high = blue, midpoint = 0, limits = c(-40, 40), breaks = c(-40, -20, 0, 20, 40),
    labels = c("-40 or less", "-20", "0", "+20", "+40 or more"), name = "Hybrid (chain) minus\ndirect, points") +
  scale_size_area(max_size = 6, breaks = c(10, 50, 200), name = "Pedons") + coord_sf(crs = 5070, datum = NA) +
  labs(title = sprintf("(a) Each MLRA left out whole: %d MLRAs", nrow(M))) +
  guides(fill = guide_colourbar(order = 1, barwidth = unit(3, "mm"), barheight = unit(22, "mm")), size = guide_legend(order = 2, override.aes = list(fill = "#b5b3ac", colour = "white"))) +
  theme_void(base_size = 9, base_family = "Helvetica") + theme(plot.title = element_text(size = 9, colour = ink, margin = margin(0, 0, 4, 2)),
    legend.title = element_text(size = 8, colour = ink2), legend.text = element_text(size = 7.5, colour = ink2))

## (b) intervals
lv <- c(random = "Random", mlra = "Whole MLRAs", cluster = "Ten regions")
S[, sch := factor(lv[scheme], levels = rev(lv[lv %in% lv[unique(scheme)]]))]
S[, mod := factor(c(chain = "Hybrid, classifier chain", indep = "Hybrid, independent")[model], levels = c("Hybrid, classifier chain", "Hybrid, independent"))]
pb <- ggplot(S, aes(est, sch, colour = mod)) + geom_vline(xintercept = 0, colour = "#898781", linewidth = .4) +
  geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = 0, linewidth = .7, position = position_dodge(width = .5)) +
  geom_point(aes(shape = mod), size = 2.3, fill = "white", stroke = .9, position = position_dodge(width = .5)) +
  facet_wrap(~metric, scales = "free_x") + scale_colour_manual(values = c(ink, "#7d7b74")) + scale_shape_manual(values = c(16, 21)) +
  labs(title = "(b) Difference from the direct model, 95 % interval", x = "Hybrid minus direct", y = NULL) +
  theme_minimal(base_size = 9, base_family = "Helvetica") + theme(text = element_text(colour = ink), axis.text = element_text(colour = ink2, size = 8),
    axis.title.x = element_text(size = 8, colour = ink2), panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(colour = grid, linewidth = .3), strip.text = element_text(size = 8.5, hjust = 0, colour = ink),
    legend.position = "bottom", legend.justification = "left", legend.title = element_blank(), legend.text = element_text(size = 8, colour = ink2),
    plot.title = element_text(size = 9, colour = ink, margin = margin(6, 0, 4, 0)))
g <- pa / pb + plot_layout(heights = c(2.3, 1))
for (e in c("pdf", "png")) ggsave(file.path(fig, paste0("fig5_hybrid_minus_direct.", e)), g, width = 16, height = 15, units = "cm", dpi = 600,
  device = if (e == "png") ragg::agg_png else pdf, bg = "white")
fwrite(M[, .(mlra_key = mlra, n, chain_minus_direct_pts = round(d, 2), x_5070 = round(x), y_5070 = round(y))], "../../04_results/B_direct_vs_hybrid/fig5_by_mlra.csv")
fwrite(S[, .(scheme, model, metric, est = round(est, 4), lo = round(lo, 4), hi = round(hi, 4))], "../../04_results/B_direct_vs_hybrid/fig5_intervals.csv")
