# =============================================================================
# 00_figure_style.R: one figure style and one fixed set of colours for the project
# =============================================================================
# Every figure script loads this file first:
#     source("scripts/00_figure_style.R")
# It defines:
#   theme_project()      the shared ggplot2 theme (white background, light
#                        gridlines, text large enough for a slide)
#   project_colors       a fixed colour for every category of every categorical
#                        variable used in the analysis
#   scale_fill_project(), scale_colour_project()   apply those colours
#   save_figure()        saves a figure as PDF (for the LaTeX report) and PNG
#                        (for the HTML report) at the same size
# Sourcing it also writes the same colours to report/static/figure_colors.json
# and report/static/figure_colors.css, so the HTML report uses the same colours.
#
# Colour sources
#   * Room type and the yes/no variables use colours from the Okabe-Ito palette
#     (Okabe & Ito, "Color Universal Design", 2008), designed to stay
#     distinguishable under the common forms of colour-vision deficiency. For
#     room type, the 4 were chosen as the set of Okabe-Ito colours (plus grey)
#     that stays furthest apart under every simulated deficiency (see 07).
#   * The 20 neighbourhoods are Paris's 20 arrondissements. Each gets a colour
#     from the mako scale (viridisLite package) in arrondissement order
#     (1 = Louvre ... 20 = Ménilmontant), dark to light. mako is built to keep its order
#     under colour-vision deficiency, but no 20-colour set can keep every
#     neighbour apart, so neighbourhood figures should also label each bar or
#     point directly.
#   * property_type (57 categories) is not used in the analysis and gets no
#     colours.
# Checked by scripts/07_check_figure_style.R.

suppressPackageStartupMessages({
  library(ggplot2)
  library(jsonlite)
})

# ---- Fixed colours ---------------------------------------------------------
okabe_ito <- c(orange = "#E69F00", sky_blue = "#56B4E9", green = "#009E73",
               yellow = "#F0E442", blue = "#0072B2", vermillion = "#D55E00",
               pink = "#CC79A7", black = "#000000")

# Arrondissement number of each neighbourhood (names as in the data)
neighbourhood_order <- c(
  "Louvre" = 1, "Bourse" = 2, "Temple" = 3, "Hôtel-de-Ville" = 4, "Panthéon" = 5,
  "Luxembourg" = 6, "Palais-Bourbon" = 7, "Élysée" = 8, "Opéra" = 9, "Entrepôt" = 10,
  "Popincourt" = 11, "Reuilly" = 12, "Gobelins" = 13, "Observatoire" = 14,
  "Vaugirard" = 15, "Passy" = 16, "Batignolles-Monceau" = 17, "Buttes-Montmartre" = 18,
  "Buttes-Chaumont" = 19, "Ménilmontant" = 20)
neighbourhood_colors <- setNames(
  substr(viridisLite::mako(20, begin = 0, end = 0.9), 1, 7),   # stops before the palest colours, so every colour shows on white
  names(sort(neighbourhood_order)))

project_colors <- list(
  room_type = c("Entire home/apt" = okabe_ito[["blue"]],
                "Private room"    = okabe_ito[["orange"]],
                "Hotel room"      = okabe_ito[["black"]],
                "Shared room"     = "#999999"),
  # Both yes/no variables use the same pair: yes = vermillion, no = sky blue
  bathroom_shared = c("Shared" = okabe_ito[["vermillion"]],
                      "Not shared" = okabe_ito[["sky_blue"]]),
  above_similar_median = c("Yes" = okabe_ito[["vermillion"]],
                           "No" = okabe_ito[["sky_blue"]]),
  neighbourhood_cleansed = neighbourhood_colors,
  # Q9 and Q11 compare each estimate from a regression with that feature alone
  # against the same estimate in the model with all features (added 19 Dec 2026)
  model_version = c("Feature alone" = "#BBBBBB", "With all features" = okabe_ito[["green"]])
)
# Single colours for figures with no categories (e.g. one histogram) and for
# reference lines
project_single <- c(main = okabe_ito[["blue"]], highlight = okabe_ito[["vermillion"]],
                    reference = "#555555", grid = "#E5E5E5", text = "#222222")

# Labels to use when a yes/no variable is shown as categories
yes_no_labels <- list(bathroom_shared = c("TRUE" = "Shared", "FALSE" = "Not shared"),
                      above_similar_median = c("1" = "Yes", "0" = "No"))

# ---- Theme -----------------------------------------------------------------
theme_project <- function(base_size = 16) {
  theme_minimal(base_size = base_size) %+replace%
    theme(
      plot.background  = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      panel.grid.major = element_line(colour = project_single[["grid"]], linewidth = 0.4),
      panel.grid.minor = element_blank(),
      text             = element_text(colour = project_single[["text"]]),
      axis.text        = element_text(colour = project_single[["text"]], size = rel(0.85)),
      axis.title       = element_text(size = rel(0.95)),
      plot.title       = element_text(face = "bold", size = rel(1.15), hjust = 0, margin = margin(b = 6)),
      plot.subtitle    = element_text(size = rel(0.9), hjust = 0, colour = "#444444", margin = margin(b = 10)),
      plot.caption     = element_text(size = rel(0.7), hjust = 1, colour = "#666666"),
      legend.position  = "bottom",
      legend.title     = element_text(size = rel(0.85)),
      legend.text      = element_text(size = rel(0.8)),
      plot.margin      = margin(12, 16, 12, 12)
    )
}
theme_set(theme_project())

# ---- Scales ----------------------------------------------------------------
scale_fill_project <- function(variable, ...) {
  scale_fill_manual(values = project_colors[[variable]], drop = TRUE, ...)
}
scale_colour_project <- function(variable, ...) {
  scale_colour_manual(values = project_colors[[variable]], drop = TRUE, ...)
}

# ---- Saving ----------------------------------------------------------------
# Same size for both reports: 10 x 6.25 inches (16:10), PNG at 200 dpi.
save_figure <- function(plot, name, width = 10, height = 6.25) {
  dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
  ggsave(file.path("output/figures", paste0(name, ".pdf")), plot, width = width, height = height,
         device = grDevices::cairo_pdf)
  ggsave(file.path("output/figures", paste0(name, ".png")), plot, width = width, height = height,
         dpi = 200, bg = "white")
  invisible(file.path("output/figures", paste0(name, c(".pdf", ".png"))))
}

# ---- Colours for the HTML report -------------------------------------------
dir.create("report/static", showWarnings = FALSE, recursive = TRUE)
write_json(list(variables = lapply(project_colors, as.list), single = as.list(project_single)),
           "report/static/figure_colors.json", auto_unbox = TRUE, pretty = TRUE)
css_name <- function(v, k) paste0("--", gsub("_", "-", v), "-",
                                  gsub("[^a-z0-9]+", "-", tolower(iconv(k, "UTF-8", "ASCII//TRANSLIT"))))
css_lines <- c("/* Written by scripts/00_figure_style.R. Do not edit by hand. */", ":root {",
               unlist(lapply(names(project_colors), function(v)
                 sprintf("  %s: %s;", css_name(v, names(project_colors[[v]])), project_colors[[v]]))),
               sprintf("  --single-%s: %s;", names(project_single), project_single), "}")
writeLines(css_lines, "report/static/figure_colors.css", useBytes = FALSE)
