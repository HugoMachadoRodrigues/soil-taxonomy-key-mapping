# Figures 2 to 4. Usage: Rscript 12_figures.R   (from this folder; run 11_cluster_bootstrap.R first)
suppressMessages({library(data.table); library(ggplot2)}); setDTthreads(1)
res <- "../../04_results/A_key_ceiling"; fig <- "../../01_manuscript/figures"; dir.create(fig, FALSE, TRUE)
ink <- "#0b0b0b"; ink2 <- "#52514e"; grid <- "#e1e0d9"; axis <- "#c3c2b7"; blue <- "#2a78d6"
th <- theme_minimal(base_size = 9, base_family = "Helvetica") + theme(text = element_text(colour = ink), axis.text = element_text(colour = ink2, size = 8),
  axis.title = element_text(size = 8.5, colour = ink2), panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
  panel.grid.major.x = element_line(colour = grid, linewidth = .3), strip.text = element_text(size = 8.5, hjust = 0, colour = ink),
  legend.position = "top", legend.justification = "left", legend.title = element_blank(), legend.text = element_text(size = 8, colour = ink2),
  legend.key.size = unit(3.2, "mm"), plot.margin = margin(4, 8, 4, 4))
save <- function(p, f, w, h) { ggsave(file.path(fig, paste0(f, ".pdf")), p, width = w, height = h, units = "cm")
  ggsave(file.path(fig, paste0(f, ".png")), p, width = w, height = h, units = "cm", dpi = 600, device = ragg::agg_png, bg = "white") }

## Figure 2: ladder
L <- fread(file.path(res, "summaries/summary_cluster_bootstrap.csv"))
lad <- L[metric == "order_acc"][, .(scenario, est = estimate, lo, hi)]
lb <- c(S = "S: SOLUS properties", V = "V: + base saturation, colour", W = "W: + structure", X = "X: + clay films",
  Y = "Y: + exchangeable Na, designations", Z = "Z: + slickensides, oxalate, pH 8.2", Z7 = "Z7: + andic, consistence, others",
  Z8 = "Z8: + dry value from moist", Z12 = "Z12: + chroma, hue, field estimates", H = "H: full data and PRISM climate")
d2 <- lad[scenario %in% names(lb)][, lab := factor(lb[scenario], levels = rev(lb))]
mj <- lad[scenario == "majority"]
p2 <- ggplot(d2, aes(est, lab)) +
  annotate("rect", xmin = mj$lo, xmax = mj$hi, ymin = -Inf, ymax = Inf, fill = "#f0efec") +
  geom_vline(xintercept = mj$est, colour = "#898781", linewidth = .5, linetype = "22") +
  geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = 0, linewidth = .7, colour = blue) +
  geom_point(aes(shape = scenario == "H"), size = 2.6, colour = blue, fill = "white", stroke = .9) +
  geom_text(aes(x = hi, label = sprintf("%.1f", est)), hjust = -.35, size = 2.7, colour = ink) +
  annotate("label", x = mj$est + .4, y = 9.5, linewidth = 0, label.padding = unit(.6, "mm"), fill = "white", label = sprintf("majority class %.1f", mj$est), hjust = 0, size = 2.6, colour = ink2) +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 21), guide = "none") +
  scale_x_continuous(limits = c(0, 72), breaks = seq(0, 60, 10), expand = c(0, 0)) +
  labs(x = "Correct order (%), 95 % interval from the MLRA bootstrap", y = NULL) + th
save(p2, "fig2_accuracy_ladder", 14, 8.5)

## per-pedon data and clusters (as in 11_cluster_bootstrap.R)
sc <- c(S = "S: SOLUS properties", X = "X: up to clay films", Z12 = "Z12: end of the ladder", H = "H: full data")
D <- rbindlist(lapply(names(sc), function(s) fread(cmd = sprintf("gunzip -c '%s/per_pedon/kssl_scenarios_part_%s.csv.gz'", res, s),
  select = c("scenario", "pedon_key", "ref_order", "err_type", "mlra", "lat", "lon"))))
D[, panel := factor(sc[scenario], levels = sc)]
u <- D[scenario == "S"]; xyz <- u[, cbind(cos(lat*pi/180)*cos(lon*pi/180), cos(lat*pi/180)*sin(lon*pi/180), sin(lat*pi/180))]
lab <- which(!is.na(u$mlra)); mm <- which(is.na(u$mlra)); u[, cl := mlra]
for (g in split(mm, ceiling(seq_along(mm) / 200))) u$cl[g] <- u$mlra[lab[max.col(tcrossprod(xyz[g, , drop = FALSE], xyz[lab, ]), ties.method = "first")]]
D <- merge(D, u[, .(pedon_key, cl)], by = "pedon_key")
no <- D[scenario == "S", .N, by = ref_order][order(-N)]
keep <- no[N >= 30, ref_order]; cat("left out (n < 30):", no[N < 30, paste(ref_order, N)], "\n")
D <- D[ref_order %in% keep]
ol <- no[ref_order %in% keep, sprintf("%s (%s)", ref_order, format(N, big.mark = ",", trim = TRUE))]
D[, olab := factor(ol[match(ref_order, keep)], levels = rev(ol))]

## Figure 3: what happens to the recorded order
kl <- c("Correct", "Another order fired first", "Recorded order failed its criteria", "Recorded order undecided (missing data)")
D[, k := factor(fcase(err_type == "correct", kl[1], grepl("^preempted", err_type), kl[2], err_type == "ref_failed_criteria", kl[3],
                      err_type == "ref_undecided_missing", kl[4]), levels = kl)]; stopifnot(!anyNA(D$k))
d3 <- D[, .N, by = .(panel, olab, k)][, pct := 100 * N / sum(N), by = .(panel, olab)]
p3 <- ggplot(d3, aes(pct, olab, fill = k)) + geom_col(position = position_stack(reverse = TRUE), width = .72, colour = "white", linewidth = .35) +
  geom_text(aes(label = ifelse(pct >= 17, sprintf("%.0f", pct), ""), colour = k), position = position_stack(vjust = .5, reverse = TRUE), size = 2.3, show.legend = FALSE) +
  facet_wrap(~panel, nrow = 2) + scale_fill_manual(values = setNames(c("#2a78d6", "#eb6834", "#1baf7a", "#eda100"), kl), guide = guide_legend(nrow = 2, byrow = TRUE)) +
  scale_colour_manual(values = setNames(c("white", ink, ink, ink), kl)) +
  scale_x_continuous(breaks = seq(0, 100, 25), expand = expansion(c(0, .03))) + labs(x = "Pedons of each recorded order (%)", y = NULL) + th + theme(panel.spacing = unit(5, "mm"))
save(p3, "fig3_error_anatomy", 17, 14)

## Figure 4: recall by order with MLRA intervals
f <- factor(D$cl); G <- nlevels(f); set.seed(20261201); W <- rmultinom(2000, G, rep(1 / G, G))
d4 <- D[, { ff <- factor(cl, levels = levels(f)); a <- as.numeric(table(ff)); b <- as.numeric(table(ff[k == kl[1]]))
  r <- 100 * colSums(W * b) / colSums(W * a); qq <- quantile(r, c(.025, .975), na.rm = TRUE, names = FALSE)
  .(n = .N, clusters = sum(a > 0), recall = 100 * sum(b) / .N, lo = qq[1], hi = qq[2]) }, by = .(scenario, panel, ref_order, olab)]
fwrite(d4[, .(scenario, ref_order, n, clusters, recall = round(recall, 1), lo = round(lo, 1), hi = round(hi, 1))], file.path(res, "summaries/summary_recall_cluster_bootstrap.csv"))
p4 <- ggplot(d4, aes(recall, olab)) + geom_errorbar(aes(xmin = lo, xmax = hi), orientation = "y", width = 0, linewidth = .6, colour = blue) +
  geom_point(size = 2, colour = blue) + facet_wrap(~panel, nrow = 1) + scale_x_continuous(limits = c(0, 100), breaks = c(0, 50, 100), expand = expansion(c(.03, .05))) +
  coord_cartesian(clip = "off") +
  labs(x = "Pedons of the recorded order that the key places in it (%), 95 % interval from the MLRA bootstrap", y = NULL) + th + theme(panel.spacing = unit(4, "mm"), plot.margin = margin(4, 12, 4, 4))
save(p4, "fig4_recall_by_order", 17, 8)
print(dcast(d4, ref_order ~ scenario, value.var = "recall"))
