# =============================================================================
# 10_model_above_median.R: linear probability model for the yes/no target
# =============================================================================
# Part 8, classification problem. Ordinary linear regression (lm) of a 0/1
# target, fitted on all rows of the processed data and judged on those same
# rows (a linear probability model). No split, no variable selection, no
# transformations; predicted probabilities are not trimmed, rounded or capped.
#   Target: costs more than similar listings.
#     1 = the listing's price is above the median price of listings with the
#         same guest count (accommodates), neighbourhood and room type;
#     0 = at or below that median.
#     Created here from price, accommodates, neighbourhood_cleansed and room_type,
#     and checked against above_similar_median in the processed data (cleaning
#     step 22), which uses the same rule.
#   Predictors (chosen by Kate, 18 Dec 2026): availability_30, minimum_nights,
#     bathroom_shared, review_scores_rating, amenity_count, bathrooms
#   Cutoff for calling a prediction "yes": 0.5 (Kate's rule)
# Writes:
#   output/tables/model_yes_estimates.csv, model_yes_fit.csv, model_yes_equation.txt,
#   output/tables/model_yes_confusion.csv
#   output/figures/model_yes_predicted_probability.(pdf|png)

source("scripts/00_figure_style.R")
suppressPackageStartupMessages({ library(dplyr); library(readr); library(stringr) })

x <- readRDS("data/processed/listings_clean.rds")

# ---- Create the 0/1 target -------------------------------------------------------
x <- x |>
  group_by(accommodates, neighbourhood_cleansed, room_type) |>
  mutate(target = as.integer(price > median(price))) |>
  ungroup()
stopifnot(identical(x$target, as.integer(x$above_similar_median)))
cat("Target created: 1 =", sum(x$target == 1), "| 0 =", sum(x$target == 0),
    "| matches above_similar_median in the processed data: TRUE\n")

predictors <- c("availability_30", "minimum_nights", "bathroom_shared", "review_scores_rating",
                "amenity_count", "bathrooms")
f <- reformulate(predictors, response = "target")

# ---- Missing values ----------------------------------------------------------------
used <- complete.cases(x[, c("target", predictors)])
miss <- sapply(predictors, function(v) sum(is.na(x[[v]])))
only <- sapply(predictors, function(v) sum(is.na(x[[v]]) & rowSums(is.na(x[, setdiff(predictors, v)])) == 0))
cat("Rows used:", sum(used), "| left out:", sum(!used), "\n")
cat("Missing by variable:\n"); print(miss)
cat("Missing only that variable:\n"); print(only)

# ---- Fit ---------------------------------------------------------------------------
m <- lm(f, data = x)
s <- summary(m)
p <- fitted(m)                                   # predicted probabilities, not trimmed
y <- x$target[used]

cb <- grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE), value = TRUE)
lab <- setNames(sapply(str_split(cb, " \\| "), `[`, 2), str_remove_all(sapply(str_split(cb, " \\| "), `[`, 1), "^\\| |`"))
term_label <- function(t) {
  out <- t
  out[t == "(Intercept)"] <- "Intercept"
  for (v in setdiff(predictors, "bathroom_shared")) out[t == v] <- paste0(lab[[v]], " (", v, ")")
  out[t == "bathroom_sharedTRUE"] <- paste0(lab[["bathroom_shared"]], ": yes (vs no)")
  out
}
co <- as.data.frame(s$coefficients)
est <- tibble(Term = term_label(rownames(co)), `Model term` = rownames(co),
              `Estimate (change in probability)` = round(co[, 1], 5), `Standard error` = round(co[, 2], 5),
              `t value` = round(co[, 3], 2), `p value` = signif(co[, 4], 3), `Rows used (count)` = nobs(m))
write_csv(est, "output/tables/model_yes_estimates.csv")

# ---- Equation ----------------------------------------------------------------------
b <- coef(m)
nm <- c(availability_30 = "availability_30", minimum_nights = "minimum_nights",
        bathroom_sharedTRUE = "bathroom_shared (1 if shared, 0 if not)",
        review_scores_rating = "review_scores_rating", amenity_count = "amenity_count", bathrooms = "bathrooms")
eq <- c("Fitted equation (linear probability model: ordinary linear regression of the 0/1 target)",
        sprintf("Rows used: %d. R squared: %.4f.", nobs(m), s$r.squared), "",
        sprintf("predicted probability of yes = %.5f", b[["(Intercept)"]]),
        sprintf("    %s %.5f x %s", ifelse(b[names(nm)] < 0, "-", "+"), abs(b[names(nm)]), nm))
writeLines(eq, "output/tables/model_yes_equation.txt")
cat("\n"); cat(eq, sep = "\n")

# ---- Predicted probabilities, 2x2 table, accuracy -----------------------------------
below0 <- sum(p < 0); above1 <- sum(p > 1)
pred_yes <- as.integer(p >= 0.5)
tab <- table(Predicted = factor(pred_yes, 0:1, c("No (below 0.5)", "Yes (0.5 or more)")),
             Actual = factor(y, 0:1, c("No (0)", "Yes (1)")))
correct <- mean(pred_yes == y)
majority <- max(mean(y), 1 - mean(y))
majority_cat <- ifelse(mean(y) >= 0.5, "Yes", "No")
conf <- as.data.frame.matrix(tab) |> tibble::rownames_to_column("Predicted")
write_csv(conf, "output/tables/model_yes_confusion.csv")

fit <- tibble(Measure = c("R squared", "Rows used (count)", "Rows left out for missing values (count)",
                          "Smallest predicted probability", "Largest predicted probability",
                          "Predictions below 0 (count)", "Predictions below 0 (share, %)",
                          "Predictions above 1 (count)", "Predictions above 1 (share, %)",
                          "Share classified correctly at cutoff 0.5 (%)",
                          sprintf("Share correct by always guessing the more common category, %s (%%)", majority_cat),
                          "Share of yes rows (%)", "Average predicted probability (%)"),
              Value = c(round(s$r.squared, 4), nobs(m), sum(!used), round(min(p), 5), round(max(p), 5),
                        below0, round(100 * below0 / length(p), 2), above1, round(100 * above1 / length(p), 2),
                        round(100 * correct, 2), round(100 * majority, 2), round(100 * mean(y), 4), round(100 * mean(p), 4)))
write_csv(fit, "output/tables/model_yes_fit.csv")
cat("\n"); print(as.data.frame(fit), row.names = FALSE)
cat("\nPredicted against actual (cutoff 0.5):\n"); print(tab)

# ---- Figure: predicted probability for actual yes and actual no -----------------------
d <- tibble(p = p, actual = factor(ifelse(y == 1, "Yes", "No"), levels = c("Yes", "No")))
fig_base <- 16 * 6.5 / 10
pp <- ggplot(d, aes(p, colour = actual)) +
  geom_freqpoly(binwidth = 0.02, linewidth = 1, boundary = 0) +
  geom_vline(xintercept = 0.5, colour = project_single[["reference"]], linetype = "dashed", linewidth = 0.6) +
  scale_colour_project("above_similar_median", name = "Actually costs more than similar listings") +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = sprintf("Predicted probability for listings that do and do not cost more than similar listings (%.1f%% classified correctly at 0.5)", 100 * correct),
       x = "Predicted probability of costing more than similar listings",
       y = "Listings (count, per 0.02 of probability)",
       caption = str_wrap(sprintf("Source: Inside Airbnb, Paris, scraped 16 September 2026 (processed data). %s listings (%s left out for missing values, mostly no rating). Model: linear probability model on days available in the next 30 days, minimum nights, shared bathroom, rating, amenities and bathrooms. Dashed line: cutoff 0.5.",
                                  format(nobs(m), big.mark = ","), format(sum(!used), big.mark = ",")), 95)) +
  theme_project(base_size = fig_base) +
  theme(plot.title = element_text(size = rel(0.9)))
pp$labels$title <- str_wrap(pp$labels$title, 60)
save_figure(pp, "model_yes_predicted_probability", width = 6.5, height = 4.8)
cat("\nSaved tables (model_yes_*) and figure (model_yes_predicted_probability)\n")

# ---- Three worked examples (rows chosen at random with a fixed seed) -------------------
# Each prediction is worked out by hand from the fitted equation and compared with
# R's own prediction for the same row.
set.seed(314)
rows_used <- which(used)
pick <- sample(rows_used, 3)
ex <- bind_rows(lapply(pick, function(i) {
  r <- x[i, ]
  parts <- c(Intercept = b[["(Intercept)"]],
             availability_30 = b[["availability_30"]] * r$availability_30,
             minimum_nights = b[["minimum_nights"]] * r$minimum_nights,
             bathroom_shared = b[["bathroom_sharedTRUE"]] * as.numeric(r$bathroom_shared),
             review_scores_rating = b[["review_scores_rating"]] * r$review_scores_rating,
             amenity_count = b[["amenity_count"]] * r$amenity_count,
             bathrooms = b[["bathrooms"]] * r$bathrooms)
  tibble(id = r$id, availability_30 = r$availability_30, minimum_nights = r$minimum_nights,
         bathroom_shared = r$bathroom_shared, review_scores_rating = r$review_scores_rating,
         amenity_count = r$amenity_count, bathrooms = r$bathrooms,
         steps = paste(sprintf("%s %.5f", names(parts), parts), collapse = "; "),
         predicted_probability = round(sum(parts), 5),
         predicted_by_R = round(unname(predict(m, r)), 5),
         predicted_yes_at_0.5 = as.integer(sum(parts) >= 0.5),
         actual = r$target)
}))
write_csv(ex, "output/tables/model_yes_worked_examples.csv")
cat("\nWorked examples:\n"); print(as.data.frame(ex), row.names = FALSE)
