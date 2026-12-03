# Figure: skill of the predicted diagnostics and recall of the hybrid by order.
# Usage: Rscript 11_diagnostic_skill_figure.R   (from this folder)
# (a) AUC of the eight binary forests of the independent hybrid on held-out pedons, with the
#     95 % cluster-bootstrap intervals, by validation scheme (extra_tables/tableS10_diagnostic_skill.csv,
#     written by 05_diagnostic_skill.R).
# (b) recall of each order, classifier-chain hybrid minus direct model, planned run (25 draws),
#     by scheme (B_direct_vs_hybrid/review_testB_recall.csv, written by 10_review_summary.R).
suppressMessages({library(data.table); library(ggplot2); library(patchwork)}); setDTthreads(1)
source("../fig_theme.R"); FIGDIR <- "../../01_manuscript/figures"
res <- "../../04_results"

SCH <- c(random = "Random folds", mlra = "Whole MLRAs left out", cluster = "Ten regions left out")
SCOL <- c(`Random folds` = CAT[["blue"]], `Whole MLRAs left out` = CAT[["orange"]], `Ten regions left out` = CAT[["aqua"]])
DGN <- c(organic = "Organic materials", spodic = "Spodic horizon", andic = "Andic properties", slick = "Slickensides",
         argi = "Argillic-type horizon", mollic = "Mollic epipedon", incep = "Inceptisol-type horizon", low = "Low base saturation")

## (a) AUC
D <- fread(file.path(res, "extra_tables/tableS10_diagnostic_skill.csv"))
stopifnot(setequal(D$diagnostic, names(DGN)), setequal(D$scheme, names(SCH)))
D[, lab := sprintf("%s (%.1f %%)", DGN[diagnostic], prevalence)]
ordd <- D[scheme == "random"][order(auc)]$lab
D[, `:=`(lab = factor(lab, ordd), sch = factor(SCH[scheme], SCH))]
pd <- position_dodge(width = .62)
pa <- ggplot(D, aes(auc, lab, colour = sch, group = factor(sch, rev(SCH)))) +
  geom_vline(xintercept = .5, colour = "#8f8f8b", linewidth = .35, linetype = "22") +
  geom_errorbar(aes(xmin = auc_lo, xmax = auc_hi), orientation = "y", width = 0, linewidth = .5, position = pd) +
  geom_point(size = 1.7, position = pd) +
  scale_colour_manual(values = SCOL, name = NULL) +
  scale_x_continuous(limits = c(.35, 1), breaks = seq(.4, 1, .1), expand = c(0, 0)) +
  labs(title = "(a) Skill of each predicted diagnostic", subtitle = "Prevalence in brackets; dashed line: no skill",
       x = "Area under the ROC curve, with 95 % interval", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), legend.position = "bottom", legend.justification = "left",
                        legend.location = "plot")

## (b) recall, chain minus direct
R <- fread(file.path(res, "B_direct_vs_hybrid/review_testB_recall.csv"))[run == "draws" & model %in% c("direct", "chain")]
ORDS <- setdiff(names(R), c("run", "scheme", "model"))
L <- melt(R, id.vars = c("scheme", "model"), measure.vars = ORDS, variable.name = "ord", value.name = "recall")
L <- dcast(L, scheme + ord ~ model, value.var = "recall")[, d := chain - direct]
stopifnot(nrow(L) == 30)
oo <- L[scheme == "mlra"][order(d)]$ord
SL <- c(random = "Random\nfolds", mlra = "Whole\nMLRAs", cluster = "Ten\nregions")
L[, `:=`(ord = factor(ord, rev(as.character(oo))), sch = factor(SL[scheme], SL), r = round(d))]
pb <- ggplot(L, aes(sch, ord, fill = pmax(pmin(d, 40), -40))) +
  geom_tile(colour = "white", linewidth = .6) +
  geom_text(aes(label = ifelse(r == 0, "0", sprintf("%+.0f", r)), colour = I(ifelse(abs(d) >= 25, "white", ink))), size = pt(6.3), family = FONT) +
  scale_fill_gradient2(low = DIV[["neg"]], mid = DIV[["mid"]], high = DIV[["pos"]], midpoint = 0, limits = c(-40, 40), guide = "none") +
  scale_x_discrete(position = "top", expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(title = "(b) Recall, hybrid minus direct", subtitle = "Percentage points, by validation scheme", x = NULL, y = NULL) +
  theme_paper() + theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(), axis.ticks = element_blank(),
                        axis.text.x.top = element_text(lineheight = 1.05))

g <- (pa | pb) + plot_layout(widths = c(1.45, 1))
save_fig(g, "diagnostic_skill", 16, 8.6)
