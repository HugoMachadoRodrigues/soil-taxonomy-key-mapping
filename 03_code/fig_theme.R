# Shared look of the figures: inks, palettes, theme and export. Sourced by the figure scripts.
# Widths follow Copernicus: 8.3 cm (one column) or 17 cm (two columns). Text is set for print at
# that size: 7 pt for ticks and notes, 8 pt for labels, 8.5 pt for panel titles.
suppressMessages({library(ggplot2)})
FONT  <- "Helvetica"
ink   <- "#191919"   # primary text
ink2  <- "#666666"   # secondary text
gridc <- "#e7e7e7"   # gridlines
axisc <- "#c2c2c2"   # axis lines, ticks
land  <- "#f4f4f2"   # land fill on maps
paper <- "#ffffff"

# categorical slots, fixed order (validated: node validate_palette.js, light mode, all checks pass)
CAT <- c(blue = "#257de0", orange = "#f47230", aqua = "#00b894", yellow = "#f2a600",
         pink = "#ee7fac", green = "#008a17", violet = "#6a4ce2", red = "#ec4647")
# sequential blue, light to dark
BLUES <- c("#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac", "#0e3d7e")
# diverging: red (negative) to blue (positive) through a neutral grey
DIV <- c(neg = "#c8393a", mid = "#efefef", pos = "#1b64be")

pt <- function(x) x / .pt   # text size in points for geom_text

theme_paper <- function(base = 8) {
  theme_minimal(base_size = base, base_family = FONT) +
    theme(text = element_text(colour = ink),
          axis.text = element_text(colour = ink2, size = base - 1),
          axis.title = element_text(colour = ink2, size = base - .5),
          axis.ticks = element_blank(),
          panel.grid.minor = element_blank(),
          panel.grid.major = element_line(colour = gridc, linewidth = .25),
          strip.text = element_text(colour = ink, size = base, hjust = 0, face = "bold", margin = margin(2, 0, 3, 0)),
          plot.title = element_text(colour = ink, size = base + .5, face = "bold", margin = margin(0, 0, 2, 0)),
          plot.title.position = "plot",
          plot.subtitle = element_text(colour = ink2, size = base - .5, margin = margin(0, 0, 5, 0), lineheight = 1.1),
          plot.caption = element_text(colour = ink2, size = base - 1.5, hjust = 0),
          plot.caption.position = "plot",
          legend.title = element_text(colour = ink2, size = base - .5),
          legend.text = element_text(colour = ink, size = base - 1),
          legend.key.size = unit(3, "mm"),
          plot.margin = margin(4, 6, 4, 4),
          plot.background = element_rect(fill = paper, colour = NA))
}

# PDF (vector, cairo for Unicode glyphs) and PNG at 600 dpi, same size in cm; FIGDIR is set by the calling script
save_fig <- function(p, name, w, h, dir = FIGDIR) {
  ggsave(file.path(dir, paste0(name, ".pdf")), p, width = w, height = h, units = "cm", device = cairo_pdf, bg = paper)
  ggsave(file.path(dir, paste0(name, ".png")), p, width = w, height = h, units = "cm", dpi = 600, device = ragg::agg_png, bg = paper)
  invisible(p)
}
