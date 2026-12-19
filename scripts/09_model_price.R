# =============================================================================
# 09_model_price.R: linear regression of nightly price on Kate's six predictors
# =============================================================================
# Part 8, regression problem. Ordinary linear regression (lm), fitted on all
# rows of the processed data and judged on those same rows. No split, no
# variable selection, no transformations (Kate's rules).
#   Target:     price (euros per night)
#   Predictors (chosen by Kate, 18 Dec 2026): accommodates, bathrooms, bedrooms,
#               neighbourhood_cleansed, room_type, availability_30
# Writes:
#   output/tables/model_price_estimates.csv     one row per estimate
#   output/tables/model_price_fit.csv           R squared, RMSE, rows used / left out
#   output/tables/model_price_equation.txt      the fitted equation with numbers
#   output/tables/model_price_worked_examples.csv  three predictions worked out
#   output/figures/model_price_predicted_vs_actual.(pdf|png)
#   output/figures/model_price_errors_vs_predicted.(pdf|png)

source("scripts/00_figure_style.R")
suppressPackageStartupMessages({ library(dplyr); library(readr); library(stringr) })

x <- readRDS("data/processed/listings_clean.rds")
predictors <- c("accommodates", "bathrooms", "bedrooms", "neighbourhood_cleansed", "room_type", "availability_30")
f <- reformulate(predictors, response = "price")

# ---- Missing values ----------------------------------------------------------
miss <- sapply(c("price", predictors), function(v) sum(is.na(x[[v]])))
used <- complete.cases(x[, c("price", predictors)])
cat("Rows in processed data:", nrow(x), "\n")
cat("Rows used:", sum(used), "| left out for missing values:", sum(!used), "\n")
cat("Missing values by variable (a row can be missing more than one):\n"); print(miss[miss > 0])
cat("Rows missing only bathrooms:", sum(is.na(x$bathrooms) & !is.na(x$bedrooms)),
    "| only bedrooms:", sum(!is.na(x$bathrooms) & is.na(x$bedrooms)),
    "| both:", sum(is.na(x$bathrooms) & is.na(x$bedrooms)), "\n")

# ---- Fit ---------------------------------------------------------------------
m <- lm(f, data = x)
s <- summary(m)
ref_room <- levels(x$room_type)[1]
ref_nbhd <- levels(x$neighbourhood_cleansed)[1]
cat("Comparison categories: room_type =", ref_room, "| neighbourhood_cleansed =", ref_nbhd, "\n")

# Labels from the codebook
cb <- grep("^\\| `", readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE), value = TRUE)
lab <- setNames(sapply(str_split(cb, " \\| "), `[`, 2), str_remove_all(sapply(str_split(cb, " \\| "), `[`, 1), "^\\| |`"))
term_label <- function(t) {
  out <- t
  out[t == "(Intercept)"] <- "Intercept"
  for (v in c("accommodates", "bathrooms", "bedrooms", "availability_30")) out[t == v] <- paste0(lab[[v]], " (", v, ")")
  i <- str_detect(t, "^neighbourhood_cleansed")
  out[i] <- paste0("Neighbourhood: ", str_remove(t[i], "^neighbourhood_cleansed"), " (vs ", ref_nbhd, ")")
  i <- str_detect(t, "^room_type")
  out[i] <- paste0("Room type: ", str_remove(t[i], "^room_type"), " (vs ", ref_room, ")")
  out
}
co <- as.data.frame(s$coefficients)
est <- tibble(Term = term_label(rownames(co)), `Model term` = rownames(co),
              `Estimate (euros)` = round(co[, 1], 4), `Standard error` = round(co[, 2], 3),
              `t value` = round(co[, 3], 2), `p value` = signif(co[, 4], 3),
              `Rows used (count)` = nobs(m))
write_csv(est, "output/tables/model_price_estimates.csv")

rmse <- sqrt(mean(residuals(m)^2))
fit <- tibble(Measure = c("R squared", "Adjusted R squared", "Root mean squared error (euros)",
                          "Rows used (count)", "Rows left out for missing values (count)",
                          "Left out because bathrooms is missing", "Left out because bedrooms is missing",
                          "Left out because both are missing",
                          "Comparison category: room type", "Comparison category: neighbourhood",
                          "Predictions below 0 euros (count)", "Lowest prediction (euros)", "Highest prediction (euros)"),
              Value = c(round(s$r.squared, 4), round(s$adj.r.squared, 4), round(rmse, 2), nobs(m), sum(!used),
                        sum(is.na(x$bathrooms) & !is.na(x$bedrooms)), sum(!is.na(x$bathrooms) & is.na(x$bedrooms)),
                        sum(is.na(x$bathrooms) & is.na(x$bedrooms)), ref_room, ref_nbhd,
                        sum(fitted(m) < 0), round(min(fitted(m)), 2), round(max(fitted(m)), 2)))
write_csv(fit, "output/tables/model_price_fit.csv")
cat(sprintf("R squared %.4f | RMSE %.2f euros | rows used %d\n", s$r.squared, rmse, nobs(m)))

# ---- Fitted equation ---------------------------------------------------------
b <- coef(m)
fmt_term <- function(v, name) sprintf("%s %.2f x %s", ifelse(v < 0, "-", "+"), abs(v), name)
num <- c("accommodates", "bathrooms", "bedrooms", "availability_30")
nb <- b[str_detect(names(b), "^neighbourhood_cleansed")]
rt <- b[str_detect(names(b), "^room_type")]
eq <- c(
  "Fitted equation (ordinary linear regression, all rows with no missing values)",
  sprintf("Rows used: %d. R squared: %.4f. RMSE: %.2f euros.", nobs(m), s$r.squared, rmse), "",
  sprintf("predicted price (euros per night) = %.2f", b[["(Intercept)"]]),
  paste0("    ", sapply(num, function(v) fmt_term(b[[v]], v))),
  "    + neighbourhood amount (below)", "    + room type amount (below)", "",
  sprintf("Neighbourhood amount (euros; %s = 0):", ref_nbhd),
  sprintf("    %-22s %9.2f", str_remove(names(nb), "^neighbourhood_cleansed"), nb), "",
  sprintf("Room type amount (euros; %s = 0):", ref_room),
  sprintf("    %-22s %9.2f", str_remove(names(rt), "^room_type"), rt))
writeLines(eq, "output/tables/model_price_equation.txt", useBytes = FALSE)
cat("\n"); cat(eq, sep = "\n")

# ---- Three worked examples (rows chosen at random with a fixed seed) ---------
set.seed(314)
rows <- sample(which(used), 3)
ex <- bind_rows(lapply(rows, function(i) {
  r <- x[i, ]
  nb_amt <- if (as.character(r$neighbourhood_cleansed) == ref_nbhd) 0 else b[[paste0("neighbourhood_cleansed", r$neighbourhood_cleansed)]]
  rt_amt <- if (as.character(r$room_type) == ref_room) 0 else b[[paste0("room_type", r$room_type)]]
  parts <- c(Intercept = b[["(Intercept)"]],
             accommodates = b[["accommodates"]] * r$accommodates, bathrooms = b[["bathrooms"]] * r$bathrooms,
             bedrooms = b[["bedrooms"]] * r$bedrooms, availability_30 = b[["availability_30"]] * r$availability_30,
             neighbourhood = nb_amt, room_type = rt_amt)
  tibble(id = r$id, accommodates = r$accommodates, bathrooms = r$bathrooms, bedrooms = r$bedrooms,
         neighbourhood = as.character(r$neighbourhood_cleansed), room_type = as.character(r$room_type),
         availability_30 = r$availability_30,
         steps = paste(sprintf("%s %.2f", names(parts), parts), collapse = "; "),
         predicted = round(sum(parts), 2), predicted_by_R = round(unname(predict(m, r)), 2),
         actual = r$price, error = round(r$price - sum(parts), 2))
}))
write_csv(ex, "output/tables/model_price_worked_examples.csv")
cat("\nWorked examples:\n"); print(as.data.frame(ex), row.names = FALSE)

# ---- Figures -------------------------------------------------------------------
d <- tibble(predicted = fitted(m), actual = x$price[used], error = residuals(m))
fig_base <- 16 * 6.5 / 10
cap <- sprintf("Source: Inside Airbnb, Paris, scraped 16 September 2026 (processed data). %s listings (%s left out for missing bathrooms or bedrooms). Model: ordinary linear regression of price on guests, bathrooms, bedrooms, neighbourhood, room type and days available in the next 30 days.",
               format(nobs(m), big.mark = ","), format(sum(!used), big.mark = ","))
lim <- range(c(d$predicted, d$actual))
p1 <- ggplot(d, aes(predicted, actual)) +
  geom_point(colour = project_single[["main"]], alpha = 0.12, size = 0.7, stroke = 0) +
  geom_abline(slope = 1, intercept = 0, colour = project_single[["highlight"]], linewidth = 0.9) +
  coord_equal(xlim = lim, ylim = lim) +
  labs(title = sprintf("Predicted against actual nightly price (R\u00b2 = %.4f)", s$r.squared),
       x = "Predicted nightly price (euros per night)", y = "Actual nightly price (euros per night)",
       caption = str_wrap(paste(cap, "Red line: predicted = actual."), 95)) +
  theme_project(base_size = fig_base)
save_figure(p1, "model_price_predicted_vs_actual", width = 6.5, height = 6.5)
p2 <- ggplot(d, aes(predicted, error)) +
  geom_point(colour = project_single[["main"]], alpha = 0.12, size = 0.7, stroke = 0) +
  geom_hline(yintercept = 0, colour = project_single[["highlight"]], linewidth = 0.9) +
  labs(title = sprintf("Prediction errors against predicted price (RMSE = \u20ac%.2f)", rmse),
       x = "Predicted nightly price (euros per night)", y = "Error: actual minus predicted (euros)",
       caption = str_wrap(paste(cap, "Red line: error of zero."), 95)) +
  theme_project(base_size = fig_base)
save_figure(p2, "model_price_errors_vs_predicted", width = 6.5, height = 4.8)
cat("\nSaved tables in output/tables (model_price_*) and figures in output/figures (model_price_*)\n")
