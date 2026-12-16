# Figures of the key in detail. Usage: Rscript 22_detail_figures.R   (from this folder; after 04_summarise.R,
# 14_extra_tables.R and the ablation and regime summaries)
#  confusion_H:        recorded against assigned order in scenario H, with recall and precision
#  missing_attributes: what the undecided pedons lacked, in S and in H, and whether SOLUS maps it
#  recall_ladder:      recall of each order along the attribute ladder, S to Z12, and in H
#  ablation:           accuracy lost when each attribute group is removed from Z12, and recall by order
#  regimes:            soil climate regimes from PRISM against the recorded regimes
suppressMessages({library(data.table); library(ggplot2); library(patchwork)}); setDTthreads(1)
source("../fig_theme.R"); FIGDIR <- "../../01_manuscript/figures"
res <- "../../04_results"
ORD <- c("Histosols", "Spodosols", "Andisols", "Oxisols", "Vertisols", "Aridisols", "Ultisols",
         "Mollisols", "Alfisols", "Inceptisols", "Entisols", "Gelisols")   # order of the Keys (Gelisols last: 3 pedons)
cap1 <- function(x) paste0(toupper(substring(x, 1, 1)), substring(x, 2))
txtcol <- function(v, cut = 55) ifelse(v >= cut, "white", ink)   # label colour on a sequential fill
heat_fill <- scale_fill_gradientn(colours = c("#f6f9fd", BLUES), limits = c(0, 100), na.value = "white",
                                  name = NULL, guide = "none")
soil_fill <- scale_fill_gradientn(colours = SOIL, limits = c(0, 100), na.value = "white", name = NULL, guide = "none")

## confusion matrix in H ------------------------------------------------------------------------
cm <- fread(file.path(res, "extra_tables/tableS7_confusion_matrix_H.csv"))
cm <- melt(cm, id.vars = "ref_order", variable.name = "pred", value.name = "n")
cm[, `:=`(ref = cap1(ref_order), pred = cap1(as.character(pred)))]
cm <- cm[ref != "Gelisols"]
cm[, share := 100 * n / sum(n), by = ref]
rows <- intersect(ORD, unique(cm$ref)); cols <- intersect(ORD, unique(cm$pred))
cm[, `:=`(ref = factor(ref, rev(rows)), pred = factor(pred, cols))]
rec <- cm[, .(n = sum(n), rec = 100 * sum(n[as.character(ref) == as.character(pred)]) / sum(n)), by = ref]
pr <- fread(file.path(res, "extra_tables/tableS6_precision_by_order_H.csv"))[, pred := factor(cap1(pred_order), cols)]
p_cm <- ggplot(cm, aes(pred, ref)) +
  geom_tile(aes(fill = share), colour = "white", linewidth = .6) +
  geom_tile(data = cm[as.character(ref) == as.character(pred)], fill = NA, colour = ink, linewidth = .45) +
  geom_text(data = cm[n > 0], aes(label = format(n, big.mark = ","), colour = I(txtcol(share))), size = pt(7), family = FONT) +
  geom_text(data = rec, aes(x = length(cols) + .95, y = ref, label = sprintf("%.0f%%", rec)), hjust = 0,
            size = pt(7.5), family = FONT, fontface = "bold", colour = ink) +
  geom_text(data = rec, aes(x = length(cols) + 2.05, y = ref, label = format(n, big.mark = ",")), hjust = 0,
            size = pt(7), family = FONT, colour = ink) +
  geom_text(data = pr, aes(x = pred, y = .1, label = sprintf("%.0f%%", precision)), vjust = 1,
            size = pt(7.5), family = FONT, fontface = "bold", colour = ink) +
  annotate("text", x = length(cols) + .95, y = length(rows) + .75, label = "recall", hjust = 0, size = pt(7.5), family = FONT, colour = ink) +
  annotate("text", x = length(cols) + 2.05, y = length(rows) + .75, label = "pedons", hjust = 0, size = pt(7.5), family = FONT, colour = ink) +
  annotate("text", x = .3, y = .1, label = "precision", hjust = 1, vjust = 1, size = pt(7.5), family = FONT, colour = ink) +
  heat_fill + scale_x_discrete(position = "top", expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  coord_cartesian(xlim = c(.5, length(cols) + .5), ylim = c(.5, length(rows) + .5), clip = "off") +
  labs(x = "Order assigned by the key (scenario H)", y = "Recorded order") +
  theme_paper() + theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(), axis.text.x.top = element_text(angle = 40, hjust = 0, vjust = 0),
                        axis.title.x.top = element_text(margin = margin(0, 0, 4, 0)),
                        plot.margin = margin(4, 88, 24, 4))
save_fig(p_cm, "confusion_H", 17, 12)

## what the undecided pedons lacked --------------------------------------------------------------
ATTR <- c(bs_pct = "Base saturation (NH4OAc)", munsell_value_moist = "Moist Munsell value", munsell_chroma_moist = "Moist Munsell chroma",
          munsell_value_dry = "Dry Munsell value", structure_type = "Structure", rupture_resistance = "Rupture resistance",
          clay_films_amount = "Clay films", caco3_pct = "Calcium carbonate", na_cmol = "Exchangeable sodium",
          munsell_hue_moist = "Moist Munsell hue", oc_pct = "Organic carbon", ec_dS_m = "Electrical conductivity",
          clay_pct = "Clay", cec_cmol = "CEC at pH 7", phosphate_retention_pct = "Phosphate retention",
          al_ox_pct = "Oxalate Al", fe_ox_pct = "Oxalate Fe", bulk_density_g_cm3 = "Bulk density", odoe = "ODOE",
          water_saturation_days = "Days of water saturation", sand_pct = "Sand", ph_h2o = "pH in water",
          volcanic_glass_pct = "Volcanic glass", designation = "Horizon designation")
SOLUS <- c("caco3_pct", "oc_pct", "ec_dS_m", "clay_pct", "cec_cmol", "bulk_density_g_cm3", "sand_pct", "ph_h2o", "silt_pct")
M <- fread(file.path(res, "A_key_ceiling/summaries/summary_missing_attributes.csv"))[scenario %in% c("S", "H")]
M <- M[!grepl("^site\\$", attr)]
undec <- c(S = 21945, H = 5124)   # undecided pedons (Sects. 3.2 and 3.3)
M <- M[order(-N), head(.SD, 10), by = scenario]
M[, `:=`(lab = ifelse(attr %in% names(ATTR), ATTR[attr], attr), solus = ifelse(attr %in% SOLUS, "mapped by SOLUS, but missing in the pedon", "not mapped by SOLUS"),
         share = 100 * N / undec[scenario])]
plab <- c(S = sprintf("(a) Scenario S (SOLUS-type)\n%s pedons undecided", format(undec[["S"]], big.mark = ",")),
          H = sprintf("(b) Scenario H (full data)\n%s pedons undecided", format(undec[["H"]], big.mark = ",")))
M[, panel := factor(plab[scenario], plab)]
M[, key := paste(scenario, lab)]; M[, key := factor(key, M[order(scenario, N)]$key)]
p_ms <- ggplot(M, aes(N, key, fill = solus)) + geom_col(width = .68) +
  geom_text(aes(label = sprintf("%s (%.0f%%)", format(N, big.mark = ","), share)), hjust = -.08, size = pt(7.3), family = FONT, colour = ink) +
  facet_wrap(~panel, scales = "free", ncol = 2) +
  scale_y_discrete(labels = function(x) sub("^[SH] ", "", x)) +
  scale_x_continuous(expand = expansion(c(0, .62)), labels = scales::label_comma(), n.breaks = 4) +
  scale_fill_manual(values = c("not mapped by SOLUS" = "#8f7d22", "mapped by SOLUS, but missing in the pedon" = "#e2d8a6"), name = NULL) +
  labs(x = "Undecided pedons lacking the attribute (share of the undecided)", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), legend.position = "top", legend.justification = "left",
                        strip.text = element_text(lineheight = 1.1), plot.margin = margin(4, 12, 4, 4))
save_fig(p_ms, "missing_attributes", 17, 9.2)

## recall of each order along the ladder ---------------------------------------------------------
R <- fread(file.path(res, "extra_tables/tableS5a_recall_by_order_all_scenarios.csv"))
sc <- c("S", "V", "W", "X", "Y", "Z", paste0("Z", 2:12), "H")
what <- c(S = "SOLUS\ntype", V = "base\nsat.,\ncolor", W = "struc-\nture", X = "clay\nfilms", Y = "Na,\nhoriz.\nnames",
          Z = "slick.,\noxal.", Z2 = "", Z3 = "", Z4 = "andic\ntests", Z5 = "", Z6 = "", Z7 = "", Z8 = "dry\nvalue\nestim.",
          Z9 = "", Z10 = "", Z11 = "", Z12 = "all\nestim.", H = "loader,\nfull\ndata")
R <- R[ref_order != "gelisols"]
ordlab <- R[, .(ref_order, lab = sprintf("%s (%s)", cap1(ref_order), format(n, big.mark = ",", trim = TRUE)))]
ordlab <- ordlab[match(intersect(ORD, cap1(ordlab$ref_order)), cap1(ref_order))]
R <- melt(R, id.vars = c("ref_order", "n"), measure.vars = sc, variable.name = "scen", value.name = "recall")
xpos <- setNames(seq_along(sc) + (sc == "H") * .6, sc)
R[, `:=`(ord = factor(ordlab$lab[match(ref_order, ordlab$ref_order)], rev(ordlab$lab)), x = xpos[as.character(scen)])]
xl <- data.table(x = unname(xpos), sc = sc, what = unname(what[sc]))
p_rl <- ggplot(R, aes(x, ord)) + geom_tile(aes(fill = recall), colour = "white", linewidth = .5, width = 1) +
  geom_text(aes(label = recall, colour = I(txtcol(recall))), size = pt(7), family = FONT) +
  heat_fill +
  scale_x_continuous(breaks = xl$x, labels = xl$sc, position = "top", expand = c(0, 0),
                     sec.axis = dup_axis(labels = xl$what, name = NULL)) +
  scale_y_discrete(expand = c(0, 0)) +
  labs(x = NULL, y = NULL) +
  theme_paper() + theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(), axis.text.x.top = element_text(colour = ink, face = "bold", size = 8),
                        axis.text.x.bottom = element_text(size = 6.6, lineheight = .9, colour = ink, vjust = 1))
save_fig(p_rl, "recall_ladder", 17, 9)

## ablation -----------------------------------------------------------------------------------------
A <- fread("../../01_manuscript/tables/table4_ablation.csv")
A[, short := c("Base saturation and Munsell color", "Horizon designations", "Structure",
               "Slickensides, COLE, oxalate, pH 8.2", "Dry color estimated", "Exchangeable sodium", "Clay films")]
A[, ladder := c(3.0, 10.7, 16.2, 2.3, 2.4, NA, 16.7)]   # ladder gains of the matching steps (Table 2)
A[, short := factor(short, A[order(loss_pts)]$short)]
p_a1 <- ggplot(A, aes(y = short)) +
  geom_segment(aes(x = loss_lo, xend = loss_hi, yend = short), colour = ACC, linewidth = .6) +
  geom_point(aes(x = loss_pts, shape = "lost when removed from Z12 (95 % interval)"), size = 2.2, colour = ACC) +
  geom_point(data = A[!is.na(ladder)], aes(x = ladder, shape = "gained on the ladder"), size = 2.3, colour = GAIN, stroke = 1) +
  geom_text(aes(x = loss_hi, label = sprintf("%.1f", loss_pts)), hjust = -.35, size = pt(7.3), family = FONT, colour = ink, fontface = "bold") +
  scale_shape_manual(values = c("lost when removed from Z12 (95 % interval)" = 16, "gained on the ladder" = 5), guide = "none") +
  scale_x_continuous(limits = c(-0.9, 22.5), breaks = seq(0, 20, 5), expand = c(0, 0)) +
  scale_y_discrete(expand = expansion(add = c(.5, .9))) +
  labs(title = "(a) Accuracy lost without each group",
       subtitle = "Dot: loss when the group is removed from Z12 (95% interval)\nLight diamond: gain of the matching step of the ladder",
       x = "Percentage points of order accuracy", y = NULL) +
  theme_paper() + theme(panel.grid.major.y = element_blank(), legend.position = "inside", legend.position.inside = c(.99, .02),
                        legend.justification = c(1, 0), legend.direction = "vertical",
                        legend.background = element_rect(fill = "white", colour = NA))
B <- fread(file.path(res, "extra_tables/tableS8_ablation_recall_by_order.csv"))
cols8 <- c(no_bscol = "Base saturation and Munsell color", no_desg = "Horizon designations", no_struct = "Structure",
           no_zlab = "Slickensides, COLE, oxalate, pH 8.2", no_dryest = "Dry color estimated", no_na = "Exchangeable sodium", no_films = "Clay films")
B <- melt(B[ref_order != "gelisols"], id.vars = c("ref_order", "n", "Z12"), measure.vars = names(cols8), variable.name = "g", value.name = "recall")
B[, `:=`(d = recall - Z12, short = factor(cols8[as.character(g)], levels(A$short)),
         ord = factor(cap1(ref_order), intersect(ORD, cap1(unique(ref_order)))))]
p_a2 <- ggplot(B, aes(ord, short)) + geom_tile(aes(fill = pmax(pmin(d, 50), -50)), colour = "white", linewidth = .5) +
  geom_text(aes(label = ifelse(abs(d) >= 1, sprintf("%+.0f", d), ""), colour = I(ifelse(abs(d) >= 30, "white", ink))), size = pt(6.8), family = FONT) +
  scale_fill_gradient2(low = DIV[["neg"]], mid = DIV[["mid"]], high = DIV[["pos"]], midpoint = 0, limits = c(-50, 50),
                       name = "Change in recall when removed (points)", breaks = c(-50, -25, 0, 25, 50), labels = c("−50", "−25", "0", "+25", "+50")) +
  scale_x_discrete(position = "top", expand = c(0, 0)) + scale_y_discrete(expand = expansion(add = c(.5, .9))) +
  labs(title = "(b) Change in recall of each order", x = NULL, y = NULL) +
  theme_paper() + theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(), axis.text.y = element_blank(), legend.position = "bottom",
                        legend.key.width = unit(8, "mm"), legend.key.height = unit(2.2, "mm"), legend.title.position = "top",
                        axis.text.x.top = element_text(angle = 40, hjust = 0, vjust = 0), plot.margin = margin(4, 22, 4, 4))
p_ab <- (p_a1 | p_a2) + plot_layout(widths = c(1, 1.05))
save_fig(p_ab, "ablation", 17, 9.2)

## regimes ---------------------------------------------------------------------------------------------
reg <- function(f, lv_r, lv_p, title) {
  d <- fread(file.path(res, "A_key_ceiling/summaries", f))
  d <- d[recorded %in% lv_r & prism %in% lv_p]
  d[, share := 100 * N / sum(N), by = recorded]
  d[, `:=`(recorded = factor(recorded, rev(lv_r)), prism = factor(prism, lv_p))]
  tot <- d[, .(N = sum(N)), by = recorded]
  ggplot(d, aes(prism, recorded)) + geom_tile(aes(fill = share), colour = "white", linewidth = .5) +
    geom_tile(data = d[as.character(recorded) == as.character(prism)], fill = NA, colour = ink, linewidth = .45) +
    geom_text(aes(label = format(N, big.mark = ","), colour = I(txtcol(share))), size = pt(7), family = FONT) +
    geom_text(data = tot, aes(x = length(lv_p) + .65, y = recorded, label = format(N, big.mark = ",")), hjust = 0,
              size = pt(7), family = FONT, colour = ink) +
    soil_fill + scale_x_discrete(position = "top", drop = FALSE, expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
    annotate("text", x = length(lv_p) + .65, y = length(lv_r) + .62, label = "pedons", hjust = 0, vjust = 0, size = pt(7), family = FONT, colour = ink) +
    coord_cartesian(clip = "off") +
    labs(title = title, x = "Regime from PRISM rules", y = "Recorded regime") +
    theme_paper() + theme(panel.grid.major = element_blank(), panel.grid.minor = element_blank(), axis.text.x.top = element_text(angle = 35, hjust = 0, vjust = 0),
                          plot.margin = margin(4, 26, 4, 4))
}
p_r1 <- reg("review_regimes_smr.csv", c("aridic", "xeric", "ustic", "udic", "aquic"), c("aridic", "xeric", "ustic", "udic", "perudic"),
            "(a) Moisture regime")
p_r2 <- reg("review_regimes_str.csv", c("cryic", "frigid", "mesic", "thermic", "hyperthermic", "isomesic", "isothermic"),
            c("cryic", "frigid", "mesic", "thermic", "hyperthermic", "isomesic", "isothermic"), "(b) Temperature regime")
save_fig((p_r1 | p_r2) + plot_layout(widths = c(5, 7)), "regimes", 17, 7.6)
