# MLRA boundaries for maps: USDA-NRCS MLRA v5.2 (Agriculture Handbook 296, 2022), conterminous US,
# in EPSG:5070, simplified to 1 km for drawing only. Sourced by 13_figure1_map.R and 04_figure5.R.
# Note: KSSL records MLRAs of earlier editions; 46 of the 247 MLRA codes in test B are not in v5.2,
# so the boundaries are drawn as context lines, not used to colour polygons.
mlra_lines <- function(root = "../..") {
  m <- sf::st_read(file.path(root, "02_data/raw/official/MLRA_52_2022/MLRA_52.shp"), quiet = TRUE)
  m <- sf::st_transform(sf::st_make_valid(m), 5070)
  box <- sf::st_as_sfc(sf::st_bbox(c(xmin = -2.4e6, ymin = 2.5e5, xmax = 2.3e6, ymax = 3.2e6), crs = sf::st_crs(5070)))
  m <- m[lengths(sf::st_intersects(m, box)) > 0 & !m$LRRSYM %in% c("V", "W", "X", "Y", "Z"), ]
  sf::st_simplify(m, dTolerance = 1000, preserveTopology = TRUE)
}
