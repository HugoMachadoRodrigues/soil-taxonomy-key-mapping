# Figures 3 to 5. Usage: Rscript 12_figures.R   (from this folder; run 11_cluster_bootstrap.R and 21_expert_labels.R first)
#  3: the attribute ladder as a waterfall of paired gains, with the majority class and the agreement of two experts
#  4: what the key does with the pedons of each recorded order, with the recall and its MLRA interval
#  5: agreement between experts, and between the key and each expert
suppressMessages({library(data.table); library(ggplot2); library(ggtext); library(patchwork)}); setDTthreads(1)
source("../fig_theme.R"); FIGDIR <- "../../01_manuscript/figures"
res <- "../../04_results/A_key_ceiling"
f1 <- function(x) formatC(round(x + 1e-9, 1), format = "f", digits = 1)   # half up
ci1 <- function(lo, hi) sprintf("[%s, %s]", f1(lo), f1(hi))

## Figure 3: the ladder ------------------------------------------------------------------------
L <- fread(file.path(res, "summaries/summary_cluster_bootstrap.csv"))[metric == "order_acc"]
G <- fread(file.path(res, "summaries/summary_cluster_bootstrap_gains.csv"))
E <- fread(file.path(res, "summaries/expert_labels.csv"))
acc <- function(s) L[scenario == s]
gain <- function(k) G[contrast == k]
steps <- data.table(
  code = c("V", "W", "X", "Y", "Z", "Z2–Z7", "Z8", "Z9–Z12"),
  what = c("base saturation, Munsell colour", "structure", "clay films", "exchangeable Na, horizon designations",
           "slickensides, COLE, oxalate extracts, pH 8.2 data", "andic tests, consistence, effervescence, others",
           "dry colour value estimated from moist", "dry chroma and hue, field texture and clay"),
  k = c("V - S", "W - V", "X - W", "Y - X", "Z - Y", "Z7 - Z", "Z8 - Z7", "Z12 - Z8"),
  to = c("V", "W", "X", "Y", "Z", "Z7", "Z8", "Z12"))
steps[, `:=`(g = sapply(k, function(x) gain(x)$gain_pts), glo = sapply(k, function(x) gain(x)$lo), ghi = sapply(k, function(x) gain(x)$hi),
             end = sapply(to, function(x) acc(x)$estimate))]
steps[, start := end - g]
rowlab <- function(code, what) sprintf("<b>%s</b> <span style='color:%s'>+ %s</span>", code, ink2, what)
D3 <- rbind(
  data.table(row = sprintf("<b>S</b> <span style='color:%s'>13 properties of the kind SOLUS maps</span>", ink2), type = "level",
             start = 0, end = acc("S")$estimate, lo = acc("S")$lo, hi = acc("S")$hi,
             lab = sprintf("**%s** %s", f1(acc("S")$estimate), ci1(acc("S")$lo, acc("S")$hi))),
  steps[, .(row = rowlab(code, what), type = "gain", start, end, lo = NA_real_, hi = NA_real_,
            lab = sprintf("**+%s** %s", f1(g), ci1(glo, ghi)))],
  data.table(row = sprintf("<b>Z12</b> <span style='color:%s'>everything the key reads, and the estimates</span>", ink2), type = "level",
             start = 0, end = acc("Z12")$estimate, lo = acc("Z12")$lo, hi = acc("Z12")$hi,
             lab = sprintf("**%s** %s", f1(acc("Z12")$estimate), ci1(acc("Z12")$lo, acc("Z12")$hi))),
  data.table(row = sprintf("<b>H</b> <span style='color:%s'>full data as the soilKey loader reads it</span>", ink2), type = "level",
             start = 0, end = acc("H")$estimate, lo = acc("H")$lo, hi = acc("H")$hi,
             lab = sprintf("**%s** %s", f1(acc("H")$estimate), ci1(acc("H")$lo, acc("H")$hi))))
D3[, y := as.numeric(rev(seq_len(.N)))]; D3[row %like% "<b>Z12</b>|<b>H</b>", y := y - .5]
D3[, row := factor(row, levels = row)]
mj <- acc("majority"); ex <- E[quantity %like% "experts agree$"]
conn <- D3[type != "level" | row %like% "<b>S</b>"][order(-y)][, .(x = end, y0 = y, y1 = shift(y, -1))][!is.na(y1)]
glab <- D3[, .(y, lab, x = pmax(end, hi, na.rm = TRUE))]
yr <- c(.3, max(D3$y) + 1.7)
p3 <- ggplot(D3) +
  annotate("rect", xmin = mj$lo, xmax = mj$hi, ymin = yr[1], ymax = yr[2] - .55, fill = "#f1f1ef") +
  annotate("segment", x = mj$estimate, xend = mj$estimate, y = yr[1], yend = yr[2] - .55, colour = "#8f8f8b", linewidth = .35, linetype = "22") +
  annotate("text", x = mj$estimate, y = yr[2] - .2, label = sprintf("always guess Mollisols: %s %%", f1(mj$estimate)),
           size = pt(6.3), family = FONT, colour = ink2, hjust = .5) +
  annotate("rect", xmin = min(ex$lo), xmax = max(ex$hi), ymin = yr[1], ymax = yr[2] - .55, fill = "#eef1f6") +
  annotate("segment", x = range(ex$est), xend = range(ex$est), y = yr[1], yend = yr[2] - .55, colour = "#8a96a8", linewidth = .35) +
  annotate("text", x = max(ex$hi), y = yr[2] - .2, label = sprintf("two soil scientists agree: %s–%s %%", f1(min(ex$est)), f1(max(ex$est))),
           size = pt(6.3), family = FONT, colour = ink2, hjust = 1) +
  geom_segment(data = conn, aes(x = x, xend = x, y = y0 - .3, yend = y1 + .3), colour = axisc, linewidth = .3, linetype = "21") +
  geom_rect(aes(xmin = start, xmax = end, ymin = y - .3, ymax = y + .3, fill = type)) +
  geom_errorbar(data = D3[type == "level"], aes(xmin = lo, xmax = hi, y = y), orientation = "y", width = .28, linewidth = .35, colour = ink) +
  geom_richtext(data = D3, aes(x = -1.5, y = y, label = as.character(row)), hjust = 1, size = pt(6.8), family = FONT, colour = ink,
                fill = NA, label.colour = NA, label.padding = unit(0, "mm")) +
  geom_richtext(data = glab, aes(x = x + 1, y = y, label = lab), hjust = 0, size = pt(6.6), family = FONT, colour = ink,
                fill = NA, label.colour = NA, label.padding = unit(0, "mm")) +
  scale_fill_manual(values = c(level = BLUES[7], gain = CAT[["blue"]]), guide = "none") +
  scale_y_continuous(breaks = NULL, expand = c(0, 0)) +
  scale_x_continuous(breaks = seq(0, 100, 20), expand = c(0, 0), labels = function(x) paste0(x, " %")) +
  coord_cartesian(xlim = c(0, 100), ylim = yr, clip = "off") +
  labs(x = "Pedons keyed to their recorded order (26,726 pedons)", y = NULL,
       caption = "Each step adds one group of attributes to the step above. Dark bars: accuracy; blue bars: paired gain in points.\nIn brackets: 95 % interval from a bootstrap of whole MLRAs.") +
  theme_paper() + theme(panel.grid.major.y = element_blank(), plot.margin = margin(2, 12, 2, 64 * 2.835), plot.caption = element_text(hjust = 0, size = 6.5, margin = margin(5, 0, 0, -64 * 2.835)))
save_fig(p3, "fig3_attribute_ladder", 17, 8.4)

## per-pedon data and clusters (as in 11_cluster_bootstrap.R) --------------------------------
sc <- c(S = "S: SOLUS-type properties", X = "X: the ladder up to clay films", Z12 = "Z12: all the key reads", H = "H: full data")
D <- rbindlist(lapply(names(sc), function(s) fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", res, s),
  select = c("scenario", "pedon_key", "ref_order", "err_type", "mlra", "lat", "lon"))))
u <- D[scenario == "S"]; xyz <- u[, cbind(cos(lat*pi/180)*cos(lon*pi/180), cos(lat*pi/180)*sin(lon*pi/180), sin(lat*pi/180))]
lab <- which(!is.na(u$mlra)); mm <- which(is.na(u$mlra)); u[, cl := mlra]
for (g in split(mm, ceiling(seq_along(mm) / 200))) u$cl[g] <- u$mlra[lab[max.col(tcrossprod(xyz[g, , drop = FALSE], xyz[lab, ]), ties.method = "first")]]
D <- merge(D, u[, .(pedon_key, cl)], by = "pedon_key")
no <- D[scenario == "S", .N, by = ref_order][order(-N)]
keep <- no[N >= 30, ref_order]; cat("left out (n < 30):", no[N < 30, paste(ref_order, N)], "\n")
D <- D[ref_order %in% keep]
ol <- no[ref_order %in% keep, sprintf("%s (%s)", ref_order, format(N, big.mark = ",", trim = TRUE))]
D[, olab := factor(ol[match(ref_order, keep)], levels = rev(ol))]
kl <- c("correct", "another order passed first", "recorded order failed its criteria", "recorded order undecided (data missing)")
D[, k := factor(fcase(err_type == "correct", kl[1], grepl("^preempted", err_type), kl[2], err_type == "ref_failed_criteria", kl[3],
                      err_type == "ref_undecided_missing", kl[4]), levels = kl)]; stopifnot(!anyNA(D$k))

# recall by order with MLRA intervals
f <- factor(D$cl); Gn <- nlevels(f); set.seed(20261201); W <- rmultinom(2000, Gn, rep(1 / Gn, Gn))
d4 <- D[, { ff <- factor(cl, levels = levels(f)); a <- as.numeric(table(ff)); b <- as.numeric(table(ff[k == kl[1]]))
  r <- 100 * colSums(W * b) / colSums(W * a); qq <- quantile(r, c(.025, .975), na.rm = TRUE, names = FALSE)
  .(n = .N, clusters = sum(a > 0), recall = 100 * sum(b) / .N, lo = qq[1], hi = qq[2]) }, by = .(scenario, ref_order, olab)]
fwrite(d4[, .(scenario, ref_order, n, clusters, recall = round(recall, 1), lo = round(lo, 1), hi = round(hi, 1))], file.path(res, "summaries/summary_recall_cluster_bootstrap.csv"))

## Figure 4: what happens to the recorded order -----------------------------------------------
tot <- L[scenario %in% names(sc), setNames(estimate, scenario)]
D[, panel := factor(sprintf("%s  (%s %% correct)", sc[scenario], f1(tot[scenario])), levels = sprintf("%s  (%s %% correct)", sc, f1(tot[names(sc)])))]
d4[, panel := factor(sprintf("%s  (%s %% correct)", sc[scenario], f1(tot[scenario])), levels = levels(D$panel))]
d3 <- D[, .N, by = .(panel, olab, k)][, pct := 100 * N / sum(N), by = .(panel, olab)]
OUT <- setNames(unname(CAT[c("blue", "orange", "aqua", "yellow")]), kl)
# label positions: the middle of each segment, or of the part of it that the recall interval does not cover
setorder(d3, panel, olab, k); d3[, `:=`(x1 = cumsum(pct), x0 = cumsum(pct) - pct), by = .(panel, olab)]
d3 <- merge(d3, d4[, .(panel, olab, lo, hi)], by = c("panel", "olab"), all.x = TRUE)
half <- 3.5   # half the width of a two-digit label, in axis units
d3[, xl := fifelse(pct >= 15, (x0 + x1) / 2, NA_real_)]
d3[!is.na(xl) & k != kl[1] & lo < xl + half & hi > xl - half, xl := {
  fifelse(x1 - pmax(x0, hi + .5) >= 2 * half + 1, (pmax(x0, hi + .5) + x1) / 2,
          fifelse(pmin(x1, lo - .5) - x0 >= 2 * half + 1, (x0 + pmin(x1, lo - .5)) / 2, NA_real_)) }]
p4 <- ggplot(d3, aes(pct, olab)) +
  geom_col(aes(fill = k), position = position_stack(reverse = TRUE), width = .74, colour = paper, linewidth = .3) +
  geom_text(data = d3[!is.na(xl)], aes(x = xl, label = sprintf("%.0f", pct), colour = k), size = pt(6), family = FONT, show.legend = FALSE) +
  geom_errorbar(data = d4[hi - lo > 0], aes(xmin = lo, xmax = hi, y = olab), orientation = "y", width = .4, linewidth = .28, colour = ink, inherit.aes = FALSE) +
  facet_wrap(~panel, nrow = 2) +
  scale_fill_manual(values = OUT, name = NULL) + scale_colour_manual(values = setNames(c(paper, ink, ink, ink), kl)) +
  scale_x_continuous(breaks = seq(0, 100, 25), expand = expansion(c(0, .01))) +
  guides(fill = guide_legend(nrow = 1, override.aes = list(colour = NA))) +
  labs(x = "Pedons of each recorded order (%; numbers in the bars are shares of 15 % or more)\nBlack bar: 95 % interval of the correct share (recall), from a bootstrap of whole MLRAs", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), panel.spacing.x = unit(6, "mm"), panel.spacing.y = unit(3, "mm"),
    legend.position = "top", legend.justification = "left", legend.location = "plot", legend.margin = margin(0, 0, 2, 0),
    legend.key.size = unit(2.8, "mm"), strip.text = element_text(size = 7.5))
save_fig(p4, "fig4_key_outcomes", 17, 12.5)
print(dcast(d4, ref_order ~ scenario, value.var = "recall"))

## Figure 5: agreement between experts ---------------------------------------------------------
pick <- function(q) E[quantity == q]
mk <- function(nm, lab) {
  n <- pick(paste0(nm, ": experts agree"))$n
  data.table(set = sprintf("Pedons with a %s classification (%s)", lab, format(n, big.mark = ",")),
    what = c("Soil scientist and soil scientist", "Key (H) and the classification as sampled",
             sprintf("Key (H) and the %s classification", lab), "Key (H) and either of the two"),
    who = c("experts", "key", "key", "key"),
    rbind(pick(paste0(nm, ": experts agree")), pick(paste0(nm, ": key = as sampled")), pick(paste0(nm, ": key = ", nm)),
          pick(paste0(nm, ": key = either")))[, .(est, lo, hi)])
}
A5 <- rbind(mk("correlated", "correlated"), mk("laboratory", "laboratory"))
A5[, what2 := sub("the (correlated|laboratory) classification", "the second classification", what)]
A5[, what2 := factor(what2, levels = rev(unique(what2)))]
pa <- ggplot(A5, aes(est, what2)) +
  geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = 0, linewidth = .6, colour = ink2) +
  geom_point(aes(fill = who), shape = 21, size = 2.2, colour = paper, stroke = .5) +
  geom_text(aes(x = hi, label = f1(est)), hjust = -.35, size = pt(6.5), family = FONT, colour = ink) +
  facet_wrap(~set, ncol = 1) + scale_fill_manual(values = c(experts = BLUES[7], key = CAT[["blue"]]), guide = "none") +
  scale_x_continuous(limits = c(40, 100), breaks = seq(40, 100, 20), labels = function(x) paste0(x, " %"), expand = c(0, 0)) +
  labs(title = "(a) How often two classifications give the same order", x = "Same order; 95 % interval, bootstrap of whole MLRAs", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), strip.text = element_text(face = "plain", colour = ink2, size = 7))
dis <- rbindlist(lapply(c(correlated = "correlated", laboratory = "laboratory"), function(nm) {
  a <- pick(paste0(nm, ", experts disagree: key = as sampled")); b <- pick(paste0(nm, ", experts disagree: key = ", nm))
  later <- pick(paste0(nm, ", experts disagree: second classification dated later"))$est
  data.table(set = sprintf("%s (%s pedons)", c(correlated = "Correlated", laboratory = "Laboratory")[[nm]], format(a$n, big.mark = ",")),
             k = c("as sampled", "second classification", "neither"), pct = c(a$est, b$est, 100 - a$est - b$est), later = later)
}))
dis[, k := factor(k, levels = c("as sampled", "second classification", "neither"))]
pb <- ggplot(dis, aes(pct, set, fill = k)) +
  geom_col(position = position_stack(reverse = TRUE), width = .62, colour = paper, linewidth = .3) +
  geom_text(aes(label = sprintf("%.0f %%", pct), colour = k), position = position_stack(vjust = .5, reverse = TRUE), size = pt(6.5), family = FONT, show.legend = FALSE) +
  geom_text(data = unique(dis[, .(set, later)]), aes(x = 101, y = set, label = sprintf("second is later\nin %.0f %%", later)), inherit.aes = FALSE,
            hjust = 0, size = pt(6), family = FONT, colour = ink2, lineheight = .95) +
  scale_fill_manual(values = c(`as sampled` = CAT[["blue"]], `second classification` = CAT[["orange"]], neither = "#c9c9c6"), name = "The key gives the order of:") +
  scale_colour_manual(values = c(`as sampled` = paper, `second classification` = ink, neither = ink)) +
  scale_x_continuous(breaks = seq(0, 100, 25), labels = function(x) paste0(x, " %"), expand = c(0, 0)) +
  coord_cartesian(xlim = c(0, 100), clip = "off") +
  labs(title = "(b) Where the two soil scientists disagree, the key mostly sides with the second", x = "Pedons whose two classifications differ in order", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.justification = "left", legend.location = "plot",
                        plot.margin = margin(8, 46, 2, 2))
p5 <- pa / pb + plot_layout(heights = c(2.5, 1))
save_fig(p5, "fig5_expert_agreement", 17, 11.5)
