# =============================================================================
# 07_check_figure_style.R: sample figure and colour-vision check of the palette
# =============================================================================
# Reads nothing from the data. Writes:
#   output/figures/figure_style_sample.(pdf|png)          every category in its colour
#   output/figures/figure_style_colour_vision.(pdf|png)   the same colours as seen
#                                                          with each deficiency
#   output/tables/figure_style_colour_vision_check.csv    the numbers behind the check
#
# How the check works
#   1. Each colour is converted to what a person with protanopia, deuteranopia
#      or tritanopia would see, using the simulation matrices of Machado,
#      Oliveira & Fernandes (2009) at full severity (the strongest form).
#   2. For every pair of categories of the same variable, the colour difference
#      is measured with CIEDE2000 (delta E; farver package), for normal vision
#      and for each simulated deficiency.
#   3. Pass rule for unordered categories (room type, yes/no): the smallest
#      difference must be at least 15 in every view (about 2-3 is the smallest
#      difference people notice side by side; 15 is clearly different at a glance).
#   4. Neighbourhoods are ordered (arrondissement 1 to 20), so the rule there is
#      that lightness keeps rising in the same order in every view, and that
#      neighbours 2 or more steps apart differ by at least 5.

source("scripts/00_figure_style.R")
suppressPackageStartupMessages({ library(dplyr); library(farver) })

# ---- Sample figure ---------------------------------------------------------
sample_df <- bind_rows(lapply(names(project_colors), function(v) {
  tibble(variable = v, category = names(project_colors[[v]]), colour = unname(project_colors[[v]]))
})) |>
  group_by(variable) |> mutate(pos = row_number()) |> ungroup()
var_titles <- c(room_type = "Room type", bathroom_shared = "Bathroom is shared",
                above_similar_median = "Costs more than similar listings",
                neighbourhood_cleansed = "Neighbourhood (arrondissement order)",
                model_version = "Model version (Q9, Q11)")
sample_df$variable <- factor(var_titles[sample_df$variable], levels = var_titles)
p <- ggplot(sample_df, aes(x = 1, y = -pos)) +
  geom_tile(aes(fill = colour), width = 0.5, height = 0.85) +
  geom_text(aes(x = 1.35, label = category), hjust = 0, size = 4.2) +
  scale_fill_identity() +
  facet_wrap(~variable, nrow = 1, scales = "free_y") +
  scale_x_continuous(limits = c(0.7, 3.4)) +
  labs(title = "Project colours: every category in its fixed colour",
       subtitle = "Defined in scripts/00_figure_style.R and used by every figure",
       x = NULL, y = NULL) +
  theme(axis.text = element_blank(), panel.grid = element_blank(),
        strip.text = element_text(face = "bold", size = rel(0.8)))
save_figure(p, "figure_style_sample", width = 16, height = 9)

# ---- Colour-vision simulation (Machado et al. 2009, severity 1.0) -----------
machado <- list(
  protanopia   = matrix(c(0.152286, 1.052583, -0.204868,
                          0.114503, 0.786281,  0.099216,
                         -0.003882, -0.048116, 1.051998), 3, byrow = TRUE),
  deuteranopia = matrix(c(0.367322, 0.860646, -0.227968,
                          0.280085, 0.672501,  0.047413,
                         -0.011820, 0.042940,  0.968881), 3, byrow = TRUE),
  tritanopia   = matrix(c(1.255528, -0.076749, -0.178779,
                         -0.078411, 0.930809,  0.147602,
                          0.004733, 0.691367,  0.303900), 3, byrow = TRUE))
to_lin <- function(v) ifelse(v <= 0.04045, v / 12.92, ((v + 0.055) / 1.055)^2.4)
to_srgb <- function(v) { v <- pmin(pmax(v, 0), 1); ifelse(v <= 0.0031308, 12.92 * v, 1.055 * v^(1 / 2.4) - 0.055) }
simulate <- function(hex, m) {
  rgb_lin <- to_lin(t(col2rgb(hex)) / 255)
  out <- to_srgb(rgb_lin %*% t(m))
  rgb(out[, 1], out[, 2], out[, 3])
}
views <- c(normal = "normal", names(machado))
view_cols <- function(hex, view) if (view == "normal") hex else simulate(hex, machado[[view]])

checks <- list()
for (v in names(project_colors)) {
  cols <- project_colors[[v]]
  for (w in views) {
    sc <- view_cols(unname(cols), w)
    d <- compare_colour(decode_colour(sc), from_space = "rgb", method = "cie2000")
    if (v == "neighbourhood_cleansed") {
      L <- convert_colour(decode_colour(sc), "rgb", "lab")[, "l"]
      gap2 <- min(sapply(1:(length(sc) - 2), function(i) d[i, i + 2]))
      checks[[length(checks) + 1]] <- tibble(
        Variable = var_titles[[v]], View = w, Categories = length(sc),
        `Smallest difference (delta E)` = round(min(d[upper.tri(d)]), 1),
        `Smallest difference 2+ steps apart` = round(gap2, 1),
        `Lightness keeps rising in order` = all(diff(L) > 0),
        Rule = "lightness in order and 2+ steps apart >= 5",
        Pass = all(diff(L) > 0) && gap2 >= 5)
    } else {
      md <- min(d[upper.tri(d)])
      checks[[length(checks) + 1]] <- tibble(
        Variable = var_titles[[v]], View = w, Categories = length(sc),
        `Smallest difference (delta E)` = round(md, 1),
        `Smallest difference 2+ steps apart` = NA_real_,
        `Lightness keeps rising in order` = NA,
        Rule = "every pair >= 15", Pass = md >= 15)
    }
  }
}
checks <- bind_rows(checks)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
readr::write_csv(checks, "output/tables/figure_style_colour_vision_check.csv")
print(as.data.frame(checks), row.names = FALSE)
cat("\nAll colour checks pass:", all(checks$Pass), "\n")

# ---- Figure: the palette as seen with each deficiency ----------------------
sim_df <- bind_rows(lapply(views, function(w) sample_df |> mutate(view = w, shown = view_cols(colour, w))))
sim_df$view <- factor(sim_df$view, levels = views,
                      labels = c("Normal vision", "Protanopia", "Deuteranopia", "Tritanopia"))
p2 <- ggplot(sim_df, aes(x = view, y = -pos)) +
  geom_tile(aes(fill = shown), width = 0.9, height = 0.85) +
  scale_fill_identity() +
  facet_wrap(~variable, nrow = 1, scales = "free_y") +
  labs(title = "Project colours as seen with each colour-vision deficiency",
       subtitle = "Simulation: Machado, Oliveira & Fernandes (2009), full severity",
       x = NULL, y = NULL) +
  theme(axis.text.y = element_blank(), panel.grid = element_blank(),
        axis.text.x = element_text(angle = 45, hjust = 1, size = rel(0.7)),
        strip.text = element_text(face = "bold", size = rel(0.8)))
save_figure(p2, "figure_style_colour_vision", width = 16, height = 9)
cat("Saved output/figures/figure_style_sample and figure_style_colour_vision (.pdf and .png)\n")
