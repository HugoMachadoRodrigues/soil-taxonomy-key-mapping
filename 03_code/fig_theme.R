# Shared look of the figures: inks, palettes, theme and export. Sourced by the figure scripts.
# Widths: 8.5 cm (one column) or 17 cm (two columns); text set for print at that size:
# 6.5 pt for notes, 7 pt for ticks, 7.5 pt for labels, 8.5 pt for panel titles.
# Every figure is written as SVG (the master), and rendered from it to PDF and to PNG at 600 dpi
# with rsvg-convert, so the three files are identical.
suppressMessages({library(ggplot2)})
FONT  <- "Helvetica Neue"
ink   <- "#1c1c1a"   # primary text
ink2  <- "#6b6a64"   # secondary text
ink3  <- "#9d9b93"   # tertiary text, reference lines
gridc <- "#ebe9e3"   # gridlines
axisc <- "#c9c6bd"   # axis lines
land  <- "#f3f1ec"   # land fill on maps
band  <- "#f1efe9"   # reference bands
paper <- "#ffffff"

# Outcome of the key for the recorded order, in the order of the stack (validated with
# validate_palette.js, light mode: lightness, chroma, adjacent CVD and normal-vision separation pass;
# the orange and the sand are under 3:1 on white, so their bars always carry direct labels)
OUTC <- c(correct = "#2f6db5", earlier = "#e0913a", failed = "#b8453a", undecided = "#c9b04a")
# accuracy (dark) and gain (light) of the key, one hue
ACC  <- "#1f4a7a"; GAIN <- "#7ea6d6"
# reference: agreement between soil scientists
EXPERT <- "#7a5230"
# categorical slots kept for the scripts that index them by name
CAT <- c(blue = "#2f6db5", orange = "#e0913a", aqua = "#3a9a83", yellow = "#c9b04a",
         pink = "#c76d9b", green = "#4f8a3a", violet = "#6a56b8", red = "#b8453a")
# sequential, one hue (soil brown), light to dark: counts, shares of a row
SOIL  <- c("#f7f3ea", "#ecdfc8", "#dcc39e", "#c8a274", "#ad8050", "#8a6036", "#5e3f22")
BLUES <- c("#e3edf8", "#bcd3ee", "#8fb4e0", "#5f92cf", "#2f6db5", "#24558f", "#1a3d68")
# diverging for hybrid minus direct: rust (direct better) to blue (hybrid better) through warm gray
DIV <- c(neg = "#b8453a", mid = "#f1f1ef", pos = "#2f6db5")

pt <- function(x) x / .pt   # text size in points for geom_text

theme_paper <- function(base = 7.5) {
  theme_minimal(base_size = base, base_family = FONT) +
    theme(text = element_text(colour = ink),
          axis.text = element_text(colour = ink2, size = base - .5),
          axis.title = element_text(colour = ink2, size = base - .5),
          axis.title.x = element_text(margin = margin(4, 0, 0, 0)),
          axis.ticks = element_blank(),
          axis.line.x = element_line(colour = axisc, linewidth = .3),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = gridc, linewidth = .3),
          panel.grid.major.y = element_blank(),
          strip.text = element_text(colour = ink, size = base, hjust = 0, face = "bold", margin = margin(2, 0, 4, 0)),
          plot.title = element_text(colour = ink, size = base + 1, face = "bold", margin = margin(0, 0, 2, 0)),
          plot.title.position = "plot",
          plot.subtitle = element_text(colour = ink2, size = base - .5, margin = margin(0, 0, 6, 0), lineheight = 1.15),
          plot.caption = element_text(colour = ink2, size = base - 1, hjust = 0, lineheight = 1.15),
          plot.caption.position = "plot",
          plot.tag = element_text(size = base + 1.5, face = "bold", colour = ink),
          legend.title = element_text(colour = ink2, size = base - .5),
          legend.text = element_text(colour = ink, size = base - .5),
          legend.key.size = unit(3, "mm"),
          legend.position = "top", legend.justification = "left", legend.location = "plot",
          legend.margin = margin(0, 0, 2, 0), legend.box.spacing = unit(1, "mm"),
          plot.margin = margin(4, 6, 4, 4),
          plot.background = element_rect(fill = paper, colour = NA))
}

# SVG master (svglite, text kept as text), then PDF and 600 dpi PNG rendered from the SVG
svg_render <- function(svg, name, dir) {
  base <- file.path(dir, name)
  system2("rsvg-convert", c("-f", "pdf", "-o", shQuote(paste0(base, ".pdf")), shQuote(svg)))
  system2("rsvg-convert", c("-f", "png", "-d", "600", "-p", "600", "-b", "white", "-o", shQuote(paste0(base, ".png")), shQuote(svg)))
}
save_fig <- function(p, name, w, h, dir = FIGDIR) {
  svg <- file.path(dir, paste0(name, ".svg"))
  ggsave(svg, p, width = w, height = h, units = "cm", device = svglite::svglite, bg = paper,
         system_fonts = list(sans = FONT))
  svg_render(svg, name, dir)
  invisible(p)
}
