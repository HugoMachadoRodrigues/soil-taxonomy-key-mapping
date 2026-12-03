# Figure 1: where the pedons are. Usage: Rscript 13_figure1_map.R   (from this folder)
# Pedons flagged by 12b_coordinate_flags.R are not drawn. State outlines: R package 'maps'. MLRA boundaries: v5.2 (2022), see ../mlra_boundaries.R.
suppressMessages({library(data.table); library(sf); library(ggplot2)}); setDTthreads(1); sf_use_s2(FALSE)
st <- st_transform(st_make_valid(st_as_sf(maps::map("state", plot = FALSE, fill = TRUE))), 5070)
source("../mlra_boundaries.R"); ml <- mlra_lines()
a <- fread(cmd = "gunzip -c ../../02_data/derived/sites.csv.gz", select = c("pedon_key", "lon", "lat"))
fl <- fread("../../02_data/derived/coordinate_flags.csv"); nA <- nrow(a); a <- a[!pedon_key %in% fl$pedon_key]
b <- as.data.table(readRDS("../../02_data/derived/test_data.rds"))[, .(pedon_key)]; b <- b[!pedon_key %in% fl$pedon_key]
A <- sprintf("(a) Key ceiling: %s pedons", format(nrow(a), big.mark = ",")); Bn <- sprintf("(b) Direct vs hybrid: %s pedons", format(nrow(b), big.mark = ","))
p <- st_transform(st_as_sf(a, coords = c("lon", "lat"), crs = 4326), 5070)
h <- st_sf(geometry = st_make_grid(st_buffer(st_as_sfc(st_bbox(p)), 6e4), cellsize = 6e4, square = FALSE)); h$id <- seq_len(nrow(h))
# assign each pedon to one hexagon (a point on an edge goes to the first)
id <- vapply(st_intersects(p, h), function(z) z[1], 1L); stopifnot(!anyNA(id))
cnt <- rbind(data.table(id, panel = A)[, .N, by = .(id, panel)], data.table(id = id[a$pedon_key %in% b$pedon_key], panel = Bn)[, .N, by = .(id, panel)])
stopifnot(cnt[panel == A, sum(N)] == nrow(a), cnt[panel == Bn, sum(N)] == nrow(b))
H <- merge(h, cnt, by = "id")
g <- ggplot() + geom_sf(data = st, fill = "#f9f9f7", colour = NA) + geom_sf(data = H, aes(fill = N), colour = NA) +
  geom_sf(data = ml, fill = NA, colour = "#6f6d66", linewidth = .08) + geom_sf(data = st, fill = NA, colour = "#3d3c39", linewidth = .22) + facet_wrap(~panel, ncol = 1) +
  scale_fill_gradientn(colours = c("#b7d3f6", "#6da7ec", "#2a78d6", "#184f95", "#0d366b"), transform = "log10", breaks = c(1, 3, 10, 30, 100),
    name = "Pedons per\nhexagon (log)") +
  theme_void(base_size = 9, base_family = "Helvetica") + theme(strip.text = element_text(hjust = 0, size = 9, margin = margin(2, 0, 2, 6)),
    legend.title = element_text(size = 8, colour = "#52514e"), legend.text = element_text(size = 7.5, colour = "#52514e"), legend.key.width = unit(3, "mm"), legend.key.height = unit(9, "mm"))
for (e in c("pdf", "png")) ggsave(paste0("../../01_manuscript/figures/fig1_pedon_map.", e), g, width = 14, height = 17.5, units = "cm", dpi = 600, device = if (e == "png") ragg::agg_png else pdf, bg = "white")
cat("hexagons:", nrow(cnt[panel == A]), nrow(cnt[panel == Bn]), " max:", max(cnt$N), " median (a):", median(cnt[panel == A]$N), "\n")
cat("hexagons holding half of the pedons (a):", cnt[panel == A][order(-N)][, which(cumsum(N) >= sum(N) / 2)[1]], "\n")
