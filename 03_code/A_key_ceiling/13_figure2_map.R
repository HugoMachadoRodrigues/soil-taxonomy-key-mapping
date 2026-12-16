# Figure 2: where the pedons are. Usage: Rscript 13_figure2_map.R   (from this folder)
# Pedons flagged by 12b_coordinate_flags.R are not drawn. State outlines: R package 'maps'. MLRA boundaries: v5.2 (2022), see ../mlra_boundaries.R.
suppressMessages({library(data.table); library(sf); library(ggplot2)}); setDTthreads(1); sf_use_s2(FALSE)
source("../fig_theme.R"); FIGDIR <- "../../01_manuscript/figures"
st <- st_transform(st_make_valid(st_as_sf(maps::map("state", plot = FALSE, fill = TRUE))), 5070)
source("../mlra_boundaries.R"); ml <- mlra_lines()
a <- fread(cmd = "gunzip -c ../../02_data/derived/sites.csv.gz", select = c("pedon_key", "lon", "lat"))
fl <- fread("../../02_data/derived/coordinate_flags.csv"); nA <- nrow(a); a <- a[!pedon_key %in% fl$pedon_key]
b <- as.data.table(readRDS("../../02_data/derived/test_data.rds"))[, .(pedon_key)]; b <- b[!pedon_key %in% fl$pedon_key]
A <- sprintf("(a) The key on measured data: %s pedons", format(nrow(a), big.mark = ",")); Bn <- sprintf("(b) Direct vs hybrid: %s pedons", format(nrow(b), big.mark = ","))
p <- st_transform(st_as_sf(a, coords = c("lon", "lat"), crs = 4326), 5070)
h <- st_sf(geometry = st_make_grid(st_buffer(st_as_sfc(st_bbox(p)), 6e4), cellsize = 6e4, square = FALSE)); h$id <- seq_len(nrow(h))
# assign each pedon to one hexagon (a point on an edge goes to the first)
id <- vapply(st_intersects(p, h), function(z) z[1], 1L); stopifnot(!anyNA(id))
cnt <- rbind(data.table(id, panel = A)[, .N, by = .(id, panel)], data.table(id = id[a$pedon_key %in% b$pedon_key], panel = Bn)[, .N, by = .(id, panel)])
stopifnot(cnt[panel == A, sum(N)] == nrow(a), cnt[panel == Bn, sum(N)] == nrow(b))
H <- merge(h, cnt, by = "id")
H$panel <- factor(H$panel, levels = c(A, Bn))
g <- ggplot() + geom_sf(data = st, fill = land, colour = NA) + geom_sf(data = H, aes(fill = N), colour = NA) +
  geom_sf(data = ml, fill = NA, colour = "#ffffff", linewidth = .12, alpha = .7) + geom_sf(data = st, fill = NA, colour = "#7d7a70", linewidth = .18) +
  facet_wrap(~panel, ncol = 2) + coord_sf(crs = 5070, datum = NA, expand = FALSE) +
  scale_fill_gradientn(colours = SOIL[-1], transform = "log10", breaks = c(1, 3, 10, 30, 100), limits = c(1, max(cnt$N)),
    name = "Pedons per 60 km hexagon (log scale)") +
  guides(fill = guide_colourbar(title.position = "top", barwidth = unit(55, "mm"), barheight = unit(2.2, "mm"))) +
  theme_paper() + theme(axis.text = element_blank(), axis.title = element_blank(), axis.title.x = element_blank(), axis.line.x = element_blank(), panel.grid = element_blank(),
    panel.spacing = unit(4, "mm"), legend.position = "bottom", legend.justification = "center", legend.margin = margin(0, 0, 0, 0), legend.title = element_text(hjust = .5))
save_fig(g, "pedon_map", 17, 7.0)
cat("hexagons:", nrow(cnt[panel == A]), nrow(cnt[panel == Bn]), " max:", max(cnt$N), " median (a):", median(cnt[panel == A]$N), "\n")
cat("hexagons holding half of the pedons (a):", cnt[panel == A][order(-N)][, which(cumsum(N) >= sum(N) / 2)[1]], "\n")
