# Figure 1: the design of the study, drawn as a schematic. Usage: Rscript fig1_study_design.R   (from 03_code)
# No data are read; the counts are those of the article (Sects. 2.1-2.8).
suppressMessages({library(ggplot2); library(ggforce); library(ggtext)})
source("fig_theme.R"); FIGDIR <- "../01_manuscript/figures"
OUT <- c(correct = CAT[["blue"]], first = CAT[["orange"]], failed = CAT[["aqua"]], undecided = CAT[["yellow"]])
box_fill <- "#f3f3f1"; tag_fill <- "#e3eefb"

rbox <- function(x0, x1, y0, y1, id, fill = box_fill)
  data.frame(x = c(x0, x1, x1, x0), y = c(y0, y0, y1, y1), id = id, fill = fill)
txt <- function(x, y, label, size = 6.5, hjust = 0, vjust = 1, colour = ink, lineheight = 1.15)
  geom_richtext(data = data.frame(x = x, y = y, label = label), aes(x, y, label = label), hjust = hjust, vjust = vjust,
                size = pt(size), colour = colour, family = FONT, fill = NA, label.colour = NA,
                label.padding = unit(0, "mm"), lineheight = lineheight)
arr <- function(x0, y0, x1, y1) geom_segment(data = data.frame(x0, y0, x1, y1), aes(x0, y0, xend = x1, yend = y1),
  colour = ink2, linewidth = .35, arrow = arrow(length = unit(1.4, "mm"), type = "closed"), lineend = "butt", linejoin = "mitre")
g2 <- function(...) sprintf("<span style='color:%s'>%s</span>", ink2, paste0(...))

B <- rbind(
  # (a) inputs
  rbox(2, 40, 89, 101, "a1"), rbox(2, 40, 75.5, 87.5, "a2"), rbox(2, 40, 62, 74, "a3"),
  # scenarios, key, comparison
  rbox(47, 92, 62, 101, "a4"), rbox(99, 131, 62, 101, "a5"), rbox(137, 169, 62, 101, "a6"),
  # (b) covariates, direct, hybrid, rule, scoring
  rbox(2, 40, 7, 42, "b1"), rbox(47, 92, 33, 42, "b2"), rbox(47, 92, 7, 27, "b3"),
  rbox(99, 131, 7, 27, "b4"), rbox(137, 169, 7, 42, "b5"))

p <- ggplot() + geom_shape(data = B, aes(x, y, group = id), fill = box_fill, radius = unit(1.2, "mm")) +
  # band titles
  txt(2, 111, "<b>(a) The key on measured data: can it decide without the attributes that maps lack?</b>", 8) +
  txt(2, 106.6, g2("26,726 KSSL pedons with a recorded order, in 260 MLRAs; each pedon is keyed once per scenario"), 6.8) +
  txt(2, 53, "<b>(b) Mapping: predict the order directly, or predict the diagnostics and key them?</b>", 8) +
  txt(2, 48.6, g2("12,660 pedons with NASIS diagnostic features, in 247 MLRAs; models fitted on some pedons, scored on others"), 6.8) +
  # (a) inputs
  txt(4, 99.4, paste0("<b>KSSL laboratory</b><br>", g2("particle size, carbon, pH, CEC,<br>bases, oxalate extracts, …"))) +
  txt(4, 85.9, paste0("<b>NASIS field description</b><br>", g2("colour, structure, clay films,<br>slickensides, designations, …"))) +
  txt(4, 72.4, paste0("<b>PRISM climate 1991–2020</b><br>", g2("soil temperature and moisture<br>regimes from fixed rules"))) +
  arr(40.6, 95, 46.4, 90) + arr(40.6, 81.5, 46.4, 81.5) + arr(40.6, 68, 46.4, 73) +
  # scenarios
  txt(49, 99.4, "<b>Scenario: what the key may read</b>") +
  txt(49, 94.6, paste0("<b>A to H</b><br>", g2("measured data; H: all that the soilKey<br>loader reads, regimes from climate"))) +
  txt(49, 84.2, paste0("<b>S</b><br>", g2("only the 13 properties of the kind<br>SOLUS maps, as measured in the pedon"))) +
  txt(49, 73.8, paste0("<b>V to Z12, the ladder</b><br>", g2("from S, give back one group at a time<br>what SOLUS does not map"))) +
  arr(92.6, 81.5, 98.4, 81.5) +
  # the key
  txt(101, 99.4, "<b>soilKey: Keys to Soil<br>Taxonomy, 13th edition</b>") +
  txt(101, 70.2, g2("orders tested in the order of<br>the Keys; the first to pass<br>is assigned"), 5.8)
ord <- c("Histosols", "Spodosols", "Andisols", "Vertisols", "Aridisols", "Ultisols", "Mollisols")
res <- c("fail", "fail", "undecided", "fail", "fail", "fail", "pass")
K <- data.frame(y = 90.5 - 2.75 * (seq_along(ord) - 1), ord, res)
p <- p + geom_text(data = K, aes(103.5, y, label = ord), hjust = 0, size = pt(6.2), family = FONT,
                   colour = ifelse(K$res == "pass", ink, ink2), fontface = ifelse(K$res == "pass", "bold", "plain")) +
  geom_point(data = K, aes(101.6, y, shape = res, colour = res), size = 1.3, stroke = .55) +
  scale_shape_manual(values = c(fail = 4, undecided = 1, pass = 16), guide = "none") +
  scale_colour_manual(values = c(fail = ink2, undecided = ink2, pass = ink), guide = "none") +
  geom_text(data = data.frame(x = 115.2, y = K$y[K$res != "fail"], l = c("undecided: go on", "pass: assigned")),
            aes(x, y, label = l), hjust = 0, size = pt(5.4), family = FONT, colour = ink2, fontface = "italic") +
  arr(131.6, 81.5, 136.4, 81.5) +
  # comparison and outcomes
  txt(139, 99.4, "<b>Compared with the<br>recorded class</b>") +
  txt(139, 92.2, g2("order, suborder, great group,<br>as the soil scientist recorded<br>them. The trace of the key<br>shows what became of the<br>recorded order:"), 5.8)
O <- data.frame(y = c(77.4, 73.4, 69.4, 65.4), k = names(OUT),
  l = c("correct", "another order passed first", "recorded order failed", "recorded order undecided"))
p <- p + geom_tile(data = O, aes(140.6, y, fill = k), width = 2.6, height = 2.6) +
  geom_text(data = O, aes(143, y, label = l), hjust = 0, size = pt(6.2), family = FONT, colour = ink) +
  scale_fill_manual(values = OUT, guide = "none") +
  # (b) covariates
  txt(4, 40.4, paste0("<b>Covariates, 1 km grid</b><br>", g2("climate: PRISM normals<br>relief: GMTED2010<br>vegetation: MODIS EVI<br>",
    "geology: SGMC lithology<br>land cover: NLCD 2021<br><br>not SOLUS, SSURGO or<br>STATSGO, which were<br>made with these pedons"))) +
  arr(40.6, 37.5, 46.4, 37.5) + arr(40.6, 17, 46.4, 17) +
  txt(49, 40.4, paste0("<b>Direct</b>: random forest ", g2("→ soil order"))) +
  txt(49, 36.6, g2("probabilities of the 10 orders"), 6.2) +
  txt(49, 25.4, paste0("<b>Hybrid</b>: random forests ", g2("→ 8 diagnostics"))) +
  txt(49, 21.4, g2("organic · spodic · andic · slickensides ·<br>argillic-type · mollic · Inceptisol-type ·<br>low base saturation"), 6.2) +
  txt(49, 11.6, g2("in a chain or independently; 25 draws<br>(planned) or exact sum of probabilities"), 5.8) +
  arr(92.6, 17, 98.4, 17) +
  txt(101, 25.4, "<b>First-match rule</b>") +
  txt(101, 21.6, g2("organic → Histosols<br>spodic → Spodosols<br>… 10 steps …<br>argillic-type → Alfisols<br>otherwise Entisols"), 5.8) +
  arr(92.6, 37.5, 136.4, 37.5) + arr(131.6, 17, 136.4, 17) +
  txt(139, 40.4, "<b>Scored on held-out<br>pedons</b>") +
  txt(139, 32.6, g2("ten folds, three ways:<br>random (grouped by location)<br>whole MLRAs left out<br>ten regions left out<br><br>accuracy and log loss of the<br>recorded order; hybrid minus<br>direct, paired"), 6.2) +
  coord_fixed(xlim = c(0, 170), ylim = c(4, 113), expand = FALSE) + theme_void() +
  theme(plot.background = element_rect(fill = paper, colour = NA))
save_fig(p, "fig1_study_design", 17, 10.9)
