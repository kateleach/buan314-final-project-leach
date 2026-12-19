# =============================================================================
# 12_report_figures.R: the remaining figures of the chosen set for the reports
# =============================================================================
# Chosen set: documentation/interactive_plan.md ("Chosen set"). Figures 3, 4 and 7
# (Q6 line, Q6 scatter, correlation heat map) are made by 08_figures.R and
# 06_explore.R. This script makes the other four:
#   Figure 1  Q1   q01_price_histogram             histogram of nightly price
#   Figure 2  Q4   q04_price_by_guests_room_type   median price by guests, one line per room type
#   Figure 5  Q9   q09_slopes_alone_vs_full        each slope alone vs in the full model
#   Figure 6  Q11  q11_neighbourhood_alone_vs_full each neighbourhood gap alone vs with all features
# Reads the processed data and the saved tables in output/tables (made by
# 06_explore.R). Loads the project style first. Each figure is saved as PDF and
# PNG in output/figures, 6.5 inches wide (the report's text width).

source("scripts/00_figure_style.R")
suppressPackageStartupMessages({ library(dplyr); library(stringr); library(readr) })

x <- readRDS("data/processed/listings_clean.rds")
fig_width <- 6.5
base <- 12
eur <- "\u20ac"
src <- "Source: Inside Airbnb, Paris, scraped 16 September 2026 (processed data)."
fmt <- function(v) format(v, big.mark = ",", trim = TRUE)
theme_report <- theme_project(base_size = base) +
  theme(plot.title = element_text(size = rel(1.0)), plot.caption = element_text(size = rel(0.75)),
        plot.title.position = "plot", plot.caption.position = "plot")

# =============================================================================
# Figure 1 (Q1): How are nightly prices spread?
# =============================================================================
med <- median(x$price); avg <- mean(x$price)
t1 <- sprintf("Half of listings cost %s%.0f a night or less; a long tail of expensive listings pulls the mean up to %s%.0f",
              eur, med, eur, avg)
p1 <- ggplot(x, aes(x = price)) +
  geom_histogram(bins = 60, fill = project_single[["main"]], colour = "white", linewidth = 0.15) +
  geom_vline(xintercept = med, colour = project_single[["reference"]], linewidth = 0.8) +
  geom_vline(xintercept = avg, colour = project_single[["highlight"]], linewidth = 0.8, linetype = "dashed") +
  annotate("text", x = med, y = Inf, label = sprintf("Median %s%.0f ", eur, med), vjust = 1.5, hjust = 1,
           size = base * 0.3, colour = project_single[["reference"]]) +
  annotate("text", x = avg, y = Inf, label = sprintf(" Mean %s%.0f", eur, avg), vjust = 1.5, hjust = 0,
           size = base * 0.3, colour = project_single[["highlight"]]) +
  scale_x_log10(breaks = c(10, 30, 100, 300, 1000, 3000, 10000), labels = scales::label_comma()) +
  scale_y_continuous(labels = scales::label_comma(), expand = expansion(mult = c(0, 0.1))) +
  labs(title = str_wrap(t1, 60), x = "Nightly price (euros per night, log scale)", y = "Listings (count)",
       caption = str_wrap(sprintf("%s All %s listings with a price (%s%.0f to %s%s).", src, fmt(nrow(x)),
                                  eur, min(x$price), eur, fmt(round(max(x$price)))), 90)) +
  theme_report
save_figure(p1, "q01_price_histogram", width = fig_width, height = 4.6)

# =============================================================================
# Figure 2 (Q4): price by number of guests, one line per room type (3 variables)
# =============================================================================
q4 <- x |> group_by(room_type, accommodates) |>
  summarise(listings = n(), median_price = median(price), .groups = "drop")
q4_shown <- q4 |> filter(listings >= 30)
write_csv(q4 |> mutate(median_price = round(median_price, 2), shown_in_figure = listings >= 30) |>
            rename(`Room type` = room_type, `Maximum number of guests` = accommodates,
                   `Listings (count)` = listings, `Median nightly price (euros)` = median_price,
                   `Shown in figure (30 or more listings)` = shown_in_figure),
          "output/tables/q04_figure_data.csv")
t2 <- "Median price generally rises with guest capacity; up to 4 guests, private rooms cost about the same as entire homes"
p2 <- ggplot(q4_shown, aes(x = accommodates, y = median_price, colour = room_type)) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 2.2) +
  scale_colour_project("room_type", name = "Room type") +
  scale_x_continuous(breaks = 1:16) +
  scale_y_continuous(labels = scales::label_comma(prefix = eur), limits = c(0, NA),
                     expand = expansion(mult = c(0, 0.05))) +
  labs(title = str_wrap(t2, 60), x = "Maximum number of guests", y = "Median nightly price (euros per night)",
       caption = str_wrap(sprintf("%s Each point is one room type and guest count with 30 or more listings: %s of %s listings shown (%s in smaller groups not shown).",
                                  src, fmt(sum(q4_shown$listings)), fmt(nrow(x)),
                                  fmt(nrow(x) - sum(q4_shown$listings))), 90)) +
  theme_report
save_figure(p2, "q04_price_by_guests_room_type", width = fig_width, height = 4.8)

# =============================================================================
# Figure 5 (Q9): slopes alone vs in the full model (3 variables: feature, slope, model)
# =============================================================================
q9 <- read_csv("output/tables/q09_slopes_alone_vs_full.csv", show_col_types = FALSE)
names(q9) <- c("feature", "alone", "n_alone", "full", "n_full", "change")
q9 <- q9 |> mutate(feature = str_remove(feature, " \\(.*\\)$"),
                   feature = recode(feature, "Bathroom is shared" = "Bathroom is shared (yes vs no)",
                                    "Overall guest rating" = "Overall guest rating (per point)"),
                   feature = factor(feature, levels = feature[order(abs(alone))]))
q9_long <- bind_rows(q9 |> transmute(feature, model = "Feature alone", slope = alone),
                     q9 |> transmute(feature, model = "With all features", slope = full)) |>
  mutate(model = factor(model, levels = c("Feature alone", "With all features")))
t5 <- "All seven slopes move toward zero once the other features are held fixed; the slope for beds turns slightly negative"
p5 <- ggplot(q9) +
  geom_vline(xintercept = 0, colour = project_single[["reference"]], linewidth = 0.4) +
  geom_segment(aes(x = alone, xend = full, y = feature, yend = feature), colour = "#9A9A9A", linewidth = 0.6,
               arrow = arrow(length = unit(0.12, "cm"), type = "closed")) +
  geom_point(data = q9_long, aes(x = slope, y = feature, colour = model), size = 2.8) +
  scale_colour_project("model_version", name = NULL) +
  scale_x_continuous(labels = scales::label_comma(prefix = eur)) +
  labs(title = str_wrap(t5, 66), x = "Change in nightly price per one-unit increase (euros)", y = NULL,
       caption = str_wrap(sprintf("%s Ordinary linear regressions of price: each feature alone (%s to %s listings, depending on missing values) and all seven features plus neighbourhood together (%s listings). A grey line joins the two estimates for each feature.",
                                  src, fmt(min(q9$n_alone)), fmt(max(q9$n_alone)), fmt(q9$n_full[1])), 95)) +
  theme_report + theme(panel.grid.major.y = element_blank())
save_figure(p5, "q09_slopes_alone_vs_full", width = fig_width, height = 4.6)

# =============================================================================
# Figure 6 (Q11): neighbourhood gaps alone vs with all features (3 variables)
# =============================================================================
q11 <- read_csv("output/tables/q11_neighbourhood_alone_vs_full.csv", show_col_types = FALSE)
names(q11) <- c("neighbourhood", "listings", "alone", "n_alone", "full", "n_full", "change", "flag")
q11 <- q11 |> mutate(neighbourhood = factor(neighbourhood, levels = neighbourhood[order(alone)]))
q11_long <- bind_rows(q11 |> transmute(neighbourhood, model = "Feature alone", gap = alone),
                      q11 |> transmute(neighbourhood, model = "With all features", gap = full)) |>
  mutate(model = factor(model, levels = c("Feature alone", "With all features")))
top <- q11 |> slice_max(alone, n = 1)
t6 <- sprintf("Most neighbourhood price gaps shrink once listings are matched on features; %s falls from %s%.0f to %s%.0f above Buttes-Montmartre",
              top$neighbourhood, eur, top$alone, eur, top$full)
p6 <- ggplot(q11_long, aes(x = gap, y = neighbourhood, fill = model)) +
  geom_col(position = position_dodge(width = 0.75), width = 0.7) +
  geom_vline(xintercept = 0, colour = project_single[["reference"]], linewidth = 0.4) +
  scale_fill_project("model_version", name = NULL) +
  scale_x_continuous(labels = scales::label_comma(prefix = eur)) +
  labs(title = str_wrap(t6, 66), x = "Difference in nightly price from Buttes-Montmartre (euros)", y = NULL,
       caption = str_wrap(sprintf("%s Ordinary linear regressions of price: neighbourhood alone (%s listings) and with bedrooms, beds, bathrooms, shared bathroom, guests, amenities and rating (%s listings). Buttes-Montmartre is the comparison (%s0).",
                                  src, fmt(q11$n_alone[1]), fmt(q11$n_full[1]), eur), 95)) +
  theme_report + theme(panel.grid.major.y = element_blank(), axis.text.y = element_text(size = rel(0.8)))
save_figure(p6, "q11_neighbourhood_alone_vs_full", width = fig_width, height = 6.2)

cat("Saved figures: q01_price_histogram, q04_price_by_guests_room_type, q09_slopes_alone_vs_full, q11_neighbourhood_alone_vs_full (PDF + PNG)\n")
