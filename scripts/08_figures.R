# =============================================================================
# 08_figures.R: finished figures for the reports, one per sub-question
# =============================================================================
# Reads only the processed data. Loads the project style first, so every figure
# matches. Each figure is saved as PDF (LaTeX report) and PNG (slides) in
# output/figures, named after its sub-question number (q06_..., etc.).

source("scripts/00_figure_style.R")
suppressPackageStartupMessages({ library(dplyr); library(stringr) })

x <- readRDS("data/processed/listings_clean.rds")
source_note <- "Source: Inside Airbnb, Paris listings scraped 16 September 2026; processed data (scripts/03_clean_data.R)."
fig_width <- 6.5                       # inches, as Kate asked
fig_base  <- 16 * fig_width / 10       # keeps text the same size relative to the figure as the 10-inch project default

# =============================================================================
# Q6: Does price rise with the rating?
# =============================================================================
# Same rating groups as output/tables/q06_price_by_rating.csv (scripts/06_explore.R)
q6 <- x |>
  filter(!is.na(review_scores_rating)) |>
  mutate(rating_group = cut(review_scores_rating, breaks = c(-Inf, 4, 4.5, 4.8, 4.9, 5),
                            labels = c("0 to below 4", "4 to below 4.5", "4.5 to below 4.8",
                                       "4.8 to below 4.9", "4.9 to 5"),
                            right = FALSE, include.lowest = TRUE)) |>
  group_by(rating_group) |>
  summarise(listings = n(), mean_price = mean(price), median_price = median(price), .groups = "drop")
stopifnot(sum(q6$listings) == sum(!is.na(x$review_scores_rating)))
n_rated   <- sum(q6$listings)
n_unrated <- sum(is.na(x$review_scores_rating))

cat("\nSummary table behind figure q06 (listings with a rating):\n")
print(as.data.frame(q6 |> mutate(mean_price = round(mean_price, 2), median_price = round(median_price, 2))), row.names = FALSE)
readr::write_csv(q6 |> mutate(across(c(mean_price, median_price), \(v) round(v, 2))) |>
                   rename(`Overall guest rating (groups)` = rating_group, `Listings (count)` = listings,
                          `Mean nightly price (euros)` = mean_price, `Median nightly price (euros)` = median_price),
                 "output/tables/q06_figure_data.csv")

q6_title <- "As rating goes up, mean of nightly price goes up, rating below 4 has mean nightly price of 267.75, to the highest range 4.9 -5 rating having a mean nightly price of 329.85"
p6 <- ggplot(q6, aes(x = rating_group, y = mean_price, group = 1)) +
  geom_line(colour = project_single[["main"]], linewidth = 1) +
  geom_point(colour = project_single[["main"]], size = 2.6) +
  geom_text(aes(label = sprintf("%.2f\n(n = %s)", mean_price, format(listings, big.mark = ",", trim = TRUE))),
            vjust = -0.45, size = fig_base * 0.24, lineheight = 0.9, colour = project_single[["text"]]) +
  scale_y_continuous(limits = c(0, 400), breaks = seq(0, 400, 100), expand = expansion(mult = c(0, 0.02))) +
  labs(title = str_wrap(q6_title, 58),
       x = "Overall guest rating (0 to 5 scale), in groups",
       y = "Mean nightly price (euros per night)",
       caption = str_wrap(sprintf("%s %s listings with a rating; %s listings with no rating are not shown.",
                                  source_note, format(n_rated, big.mark = ","), format(n_unrated, big.mark = ",")), 95)) +
  theme_project(base_size = fig_base) +
  theme(axis.text.x = element_text(size = rel(0.75)), plot.title = element_text(size = rel(0.95)))
save_figure(p6, "q06_price_by_rating_line", width = fig_width, height = 4.8)
cat("Saved output/figures/q06_price_by_rating_line.pdf and .png\n")
