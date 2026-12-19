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
  summarise(listings = n(), mean_rating = mean(review_scores_rating),
            mean_price = mean(price), median_price = median(price), .groups = "drop") |>
  mutate(from = c(0, 4, 4.5, 4.8, 4.9), to = c(4, 4.5, 4.8, 4.9, 5))   # rating range each group covers
stopifnot(sum(q6$listings) == sum(!is.na(x$review_scores_rating)))
n_rated   <- sum(q6$listings)
n_unrated <- sum(is.na(x$review_scores_rating))

cat("\nSummary table behind figure q06 (listings with a rating):\n")
print(as.data.frame(q6 |> mutate(across(c(mean_rating, mean_price, median_price), \(v) round(v, 2)))), row.names = FALSE)
readr::write_csv(q6 |> mutate(across(c(mean_rating, mean_price, median_price), \(v) round(v, 2))) |>
                   rename(`Overall guest rating (groups)` = rating_group, `Listings (count)` = listings,
                          `Mean rating in group` = mean_rating, `Group starts at rating` = from, `Group ends before rating` = to,
                          `Mean nightly price (euros)` = mean_price, `Median nightly price (euros)` = median_price),
                 "output/tables/q06_figure_data.csv")

# Revised 18 Dec 2026 after Kate's review (problems 1, 3 and 5):
#  1. The rating axis is a true number line. Each group's dot sits at the mean
#     rating of its listings, and a thin bar shows the ratings the group covers,
#     so the unequal group widths are drawn to scale.
#  3. A short title that matches the numbers (Kate asked for an accurate, simple title).
#  5. Larger text for a 6.5-inch figure. Labels sit in a row above the data with
#     a thin line to their dot, so the three close groups near 5 do not overlap.
# The axis starts at rating 2 so the groups near 5 have room; the lowest group
# (0 to below 4) runs off the left edge, which the caption says.
q6_base <- 12
q6 <- q6 |> mutate(label_x = c(2.5, 3.2, 3.85, 4.47, 5.08), label_y = 385)
q6_title <- sprintf("Mean nightly price stays near €%.0f–%.0f for ratings below 4.8, then rises to €%.0f for ratings of 4.9 to 5",
                    min(q6$mean_price[1:3]), max(q6$mean_price[1:3]), q6$mean_price[5])
p6 <- ggplot(q6) +
  geom_segment(aes(x = from, xend = to, y = mean_price, yend = mean_price),
               colour = project_single[["main"]], linewidth = 2.2, alpha = 0.3, lineend = "butt") +
  geom_line(aes(x = mean_rating, y = mean_price), colour = project_single[["main"]], linewidth = 1) +
  geom_point(aes(x = mean_rating, y = mean_price), colour = project_single[["main"]], size = 3) +
  geom_segment(aes(x = label_x, xend = mean_rating, y = label_y - 18, yend = mean_price + 8),
               colour = "#9A9A9A", linewidth = 0.3) +
  geom_text(aes(x = label_x, y = label_y, label = sprintf("€%.2f
n = %s", mean_price, format(listings, big.mark = ",", trim = TRUE))),
            size = q6_base * 0.3, lineheight = 0.9, colour = project_single[["text"]]) +
  scale_x_continuous(breaks = seq(2, 5, 0.5)) +
  scale_y_continuous(breaks = seq(0, 400, 100), expand = expansion(mult = c(0, 0.02))) +
  coord_cartesian(xlim = c(2, 5.3), ylim = c(0, 410), clip = "on") +
  labs(title = str_wrap(q6_title, 55),
       x = "Overall guest rating (0 to 5 scale)",
       y = "Mean nightly price (euros per night)",
       caption = str_wrap(sprintf("Source: Inside Airbnb, Paris, scraped 16 September 2026 (processed data). %s listings with a rating. Dot: each group's mean rating and mean price; bar: the ratings the group covers (the lowest group runs from 0).",
                                  format(n_rated, big.mark = ",")), 80)) +
  theme_project(base_size = q6_base) +
  theme(plot.title = element_text(size = rel(1.0)), plot.caption = element_text(size = rel(0.75)))
save_figure(p6, "q06_price_by_rating_line", width = fig_width, height = 4.8)
cat("Saved output/figures/q06_price_by_rating_line.pdf and .png\n")

# ---- Q6, version 2 (trial at Kate's request): scatter of rating against price
# with the ordinary linear regression line (same model as output/tables/
# q06_regression_rating.csv: price ~ review_scores_rating, all prices).
# Price is drawn on a log scale because it runs from about 10 to 100,666 euros;
# the regression itself is fitted on price in euros, so its straight line
# appears gently curved on the log axis.
r6 <- x |> filter(!is.na(review_scores_rating))
m6 <- lm(price ~ review_scores_rating, data = r6)
b6 <- coef(m6); rsq6 <- summary(m6)$r.squared
cat(sprintf("\nQ6 scatter: %s listings; regression intercept %.2f, slope %.2f euros per rating point, R squared %.4f\n",
            format(nrow(r6), big.mark = ","), b6[1], b6[2], rsq6))
q6b_title <- sprintf("The regression line rises %.2f euros per rating point, but ratings explain almost none of the spread in price (R\u00b2 = %.4f)",
                     b6[2], rsq6)
p6b <- ggplot(r6, aes(x = review_scores_rating, y = price)) +
  geom_point(colour = project_single[["main"]], alpha = 0.08, size = 0.8, stroke = 0,
             position = position_jitter(width = 0.01, height = 0, seed = 314)) +
  geom_function(fun = function(r) b6[1] + b6[2] * r, colour = project_single[["highlight"]], linewidth = 1.1, n = 200) +
  scale_y_log10(breaks = c(10, 30, 100, 300, 1000, 3000, 10000, 30000, 100000),
                labels = scales::label_comma()) +
  scale_x_continuous(limits = c(-0.05, 5.05), breaks = 0:5) +
  labs(title = str_wrap(q6b_title, 58),
       x = "Overall guest rating (0 to 5 scale)",
       y = "Nightly price (euros per night, log scale)",
       caption = str_wrap(sprintf("%s %s listings with a rating, one dot each; %s listings with no rating are not shown. Red line: ordinary linear regression of price on rating.",
                                  source_note, format(nrow(r6), big.mark = ","), format(n_unrated, big.mark = ",")), 95)) +
  theme_project(base_size = fig_base) +
  theme(plot.title = element_text(size = rel(0.95)))
save_figure(p6b, "q06_price_by_rating_scatter", width = fig_width, height = 4.8)
cat("Saved output/figures/q06_price_by_rating_scatter.pdf and .png\n")
