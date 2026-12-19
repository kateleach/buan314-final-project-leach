# =============================================================================
# 11_model_cases.R: predictions from both Part 8 models for Kate's three cases
# =============================================================================
# Refits the two models exactly as in scripts 09 and 10 (same rows, same
# predictors), then predicts for a set of case listings. Predictions are not
# adjusted, trimmed or capped. Any predictor value outside the range seen in the
# rows a model was fitted on is flagged.
#
# How the cases were turned into values (Kate described situations, not values):
#   Base   a typical listing: the most common room type and neighbourhood
#          (Entire home/apt, Buttes-Montmartre) and the median of every number
#          predictor in the processed data.
#   Case 1 the base listing with 1 amenity (1a; Kate chose 1 because no listing has 0)
#          and with 10 amenities (1b);
#          everything else held the same.
#   Case 2 a real listing whose actual price is 2 to 3 RMSE above its predicted
#          price in the price model (picked at random with seed 314).
#   Case 3 the data hold one overall rating per listing, not a range of ratings,
#          so this case uses a rating far below the base (3a: 3.0) and the top
#          rating (3b: 5.0), with everything else as in the base.
# Writes: output/tables/model_case_predictions.csv

suppressPackageStartupMessages({ library(dplyr); library(readr); library(tibble) })
x <- readRDS("data/processed/listings_clean.rds")

price_vars <- c("accommodates", "bathrooms", "bedrooms", "neighbourhood_cleansed", "room_type", "availability_30")
yes_vars   <- c("availability_30", "minimum_nights", "bathroom_shared", "review_scores_rating", "amenity_count", "bathrooms")
m_price <- lm(reformulate(price_vars, "price"), data = x)
m_yes   <- lm(reformulate(yes_vars, "above_similar_median"), data = x)
rows_price <- x[complete.cases(x[, c("price", price_vars)]), ]
rows_yes   <- x[complete.cases(x[, c("above_similar_median", yes_vars)]), ]
rmse <- sqrt(mean(residuals(m_price)^2))

# ---- Build the cases -------------------------------------------------------------
mode_of <- function(v) names(sort(table(v), decreasing = TRUE))[1]
base <- tibble(
  accommodates = median(x$accommodates), bathrooms = median(x$bathrooms, na.rm = TRUE),
  bedrooms = median(x$bedrooms, na.rm = TRUE),
  neighbourhood_cleansed = factor(mode_of(x$neighbourhood_cleansed), levels = levels(x$neighbourhood_cleansed)),
  room_type = factor(mode_of(x$room_type), levels = levels(x$room_type)),
  availability_30 = median(x$availability_30), minimum_nights = median(x$minimum_nights, na.rm = TRUE),
  bathroom_shared = FALSE, review_scores_rating = median(x$review_scores_rating, na.rm = TRUE),
  amenity_count = median(x$amenity_count, na.rm = TRUE))

set.seed(314)
r <- residuals(m_price)
pick <- sample(which(r >= 2 * rmse & r <= 3 * rmse), 1)
real <- rows_price[pick, ]

cases <- bind_rows(
  base |> mutate(case = "Base: typical listing", actual_price = NA_real_),
  base |> mutate(case = "1a: 1 amenity (fewest in the data)", amenity_count = 1, actual_price = NA_real_),
  base |> mutate(case = "1b: 10 amenities", amenity_count = 10, actual_price = NA_real_),
  real |> transmute(case = paste0("2: real listing priced 2-3 RMSE above its prediction (id ", id, ")"),
                    accommodates, bathrooms, bedrooms, neighbourhood_cleansed, room_type, availability_30,
                    minimum_nights, bathroom_shared, review_scores_rating, amenity_count, actual_price = price),
  base |> mutate(case = "3a: low rating (3.0)", review_scores_rating = 3.0, actual_price = NA_real_),
  base |> mutate(case = "3b: top rating (5.0)", review_scores_rating = 5.0, actual_price = NA_real_))

# ---- Range check -----------------------------------------------------------------
out_of_range <- function(d, vars, fit_rows) {
  sapply(seq_len(nrow(d)), function(i) {
    bad <- c()
    for (v in vars) {
      val <- d[[v]][i]
      if (is.numeric(fit_rows[[v]])) {
        lo <- min(fit_rows[[v]]); hi <- max(fit_rows[[v]])
        if (val < lo || val > hi) bad <- c(bad, sprintf("%s = %s (seen %s to %s)", v, val, lo, hi))
      }
    }
    if (length(bad) == 0) "none" else paste(bad, collapse = "; ")
  })
}

res <- cases |>
  mutate(predicted_price_euros = round(unname(predict(m_price, cases)), 2),
         predicted_probability_yes = round(unname(predict(m_yes, cases)), 4),
         outside_range_price_model = out_of_range(cases, price_vars, rows_price),
         outside_range_yes_model = out_of_range(cases, yes_vars, rows_yes),
         residual_in_rmse = ifelse(is.na(actual_price), NA, round((actual_price - predicted_price_euros) / rmse, 2))) |>
  mutate(neighbourhood_cleansed = as.character(neighbourhood_cleansed), room_type = as.character(room_type)) |>
  select(case, accommodates, bathrooms, bedrooms, neighbourhood_cleansed, room_type, availability_30,
         minimum_nights, bathroom_shared, review_scores_rating, amenity_count,
         predicted_price_euros, predicted_probability_yes, actual_price, residual_in_rmse,
         outside_range_price_model, outside_range_yes_model)
write_csv(res, "output/tables/model_case_predictions.csv")
cat(sprintf("RMSE of price model: %.2f euros (rows %d); yes model rows %d\n", rmse, nobs(m_price), nobs(m_yes)))
print(as.data.frame(res), row.names = FALSE)

# ---- Worked arithmetic for case 1a ---------------------------------------------------
c1 <- cases[2, ]; bp <- coef(m_price); by <- coef(m_yes)
nb <- if (as.character(c1$neighbourhood_cleansed) == levels(x$neighbourhood_cleansed)[1]) 0 else bp[[paste0("neighbourhood_cleansed", c1$neighbourhood_cleansed)]]
rt <- if (as.character(c1$room_type) == levels(x$room_type)[1]) 0 else bp[[paste0("room_type", c1$room_type)]]
pp <- c(bp[["(Intercept)"]], bp[["accommodates"]] * c1$accommodates, bp[["bathrooms"]] * c1$bathrooms,
        bp[["bedrooms"]] * c1$bedrooms, bp[["availability_30"]] * c1$availability_30, nb, rt)
py <- c(by[["(Intercept)"]], by[["availability_30"]] * c1$availability_30, by[["minimum_nights"]] * c1$minimum_nights,
        by[["bathroom_sharedTRUE"]] * as.numeric(c1$bathroom_shared), by[["review_scores_rating"]] * c1$review_scores_rating,
        by[["amenity_count"]] * c1$amenity_count, by[["bathrooms"]] * c1$bathrooms)
cat("\nCase 1a price parts:", paste(round(pp, 4), collapse = " + "), "=", round(sum(pp), 2), "\n")
cat("Case 1a yes parts:", paste(round(py, 5), collapse = " + "), "=", round(sum(py), 4), "\n")
cat("Coefficients used (yes model):", paste(names(by), round(by, 5), collapse = "; "), "\n")
