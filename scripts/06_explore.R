# =============================================================================
# 06_explore.R
# Computes the summary table for each sub-question in documentation/eda_plan.md
# and saves it to output/tables/qNN_*.csv (NN = sub-question number).
#
# Numbers only: no charts, no interpretation. Changes no data.
# Every mean, median and percentage has its count beside it.
# Any group with fewer than 30 listings is flagged.
# Column headings use the variable labels from documentation/codebook.md.
# Models are ordinary linear regressions (lm). Each model uses the listings
# that have every value it needs; the number used is reported with it.
# Run from the project folder (the one that holds README.md).
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(readr)
  library(stringr)
})

if (!file.exists("README.md")) stop("Run this script from the project folder.")
x <- readRDS("data/processed/listings_clean.rds")
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

# ---- Labels from the codebook ----------------------------------------------
cb <- readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE)
cb <- grep("^\\| `", cb, value = TRUE)
lab <- setNames(sapply(str_split(cb, " \\| "), `[`, 2),
                str_remove_all(sapply(str_split(cb, " \\| "), `[`, 1), "^\\| |`"))
L <- function(v) paste0(lab[[v]], " (", v, ")")        # e.g. "Number of bedrooms (bedrooms)"
P <- L("price")

# ---- Helpers ----------------------------------------------------------------
flag <- function(n) ifelse(n < 30, "FEWER THAN 30", "")

# Price summary by group: count, share of listings, mean, median, quartiles
by_group <- function(d, g, glabel) {
  total <- sum(!is.na(d[[g]]) | TRUE)
  out <- d |>
    group_by(grp = .data[[g]]) |>
    summarise(n = n(), n_price = sum(!is.na(price)),
              mean = mean(price), median = median(price),
              q25 = quantile(price, 0.25), q75 = quantile(price, 0.75), .groups = "drop") |>
    mutate(pct = 100 * n / total, flag = flag(n))
  out <- out |> transmute(grp = as.character(grp),
                          n, pct = round(pct, 2), mean = round(mean, 2), median = round(median, 2),
                          q25 = round(q25, 2), q75 = round(q75, 2), flag)
  out$grp[is.na(out$grp)] <- "(missing)"
  names(out) <- c(glabel, "Listings (count)", sprintf("Share of all %s listings (%%)", format(total, big.mark = ",")),
                  paste("Mean of", P), paste("Median of", P),
                  paste("25th percentile of", P), paste("75th percentile of", P), "Small group flag")
  out
}

# Regression table: one row per coefficient, plus n used and R^2
reg_table <- function(formula, model_name) {
  m <- lm(formula, data = x)
  s <- summary(m)
  co <- as.data.frame(s$coefficients)
  tibble(Model = model_name,
         Term = rownames(co),
         `Estimate (euros)` = round(co[, 1], 3),
         `Standard error` = round(co[, 2], 3),
         `t value` = round(co[, 3], 2),
         `p value` = signif(co[, 4], 3),
         `Listings used (count)` = nobs(m),
         `Listings left out for missing values (count)` = nrow(x) - nobs(m),
         `R squared` = round(s$r.squared, 4))
}

save <- function(tbl, name) {
  write_csv(tbl, file.path("output/tables", name), na = "")
  cat("\n==== ", name, " ====\n", sep = "")
  print(as.data.frame(tbl), right = FALSE, row.names = FALSE)
  invisible(tbl)
}

# Give each term a readable label
term_label <- function(t) {
  t <- str_replace(t, "^neighbourhood_cleansed", paste0(lab[["neighbourhood_cleansed"]], ": "))
  t <- str_replace(t, "^bathroom_sharedTRUE$", paste0(lab[["bathroom_shared"]], ": yes (vs no)"))
  for (v in c("bedrooms", "beds", "bathrooms", "accommodates", "amenity_count", "review_scores_rating"))
    t[t == v] <- L(v)
  t[t == "(Intercept)"] <- "Intercept"
  t
}

# =============================================================================
# Q1. What does a typical Paris listing cost per night, and how wide is the range of prices?
# =============================================================================
q1 <- tibble(
  Measure = c("Listings with a price (count)", "Listings with no price (count)",
              "Mean", "Median", "25th percentile", "75th percentile",
              "Middle 50% width (75th minus 25th)", "Minimum", "Maximum", "Mean minus median"),
  !!P := c(sum(!is.na(x$price)), sum(is.na(x$price)),
           mean(x$price), median(x$price), quantile(x$price, 0.25), quantile(x$price, 0.75),
           IQR(x$price), min(x$price), max(x$price), mean(x$price) - median(x$price)) |> round(2),
  `Count behind it` = c(rep(nrow(x), 10)))
save(q1, "q01_price_summary.csv")

# =============================================================================
# Q2-Q7: groups and a simple regression for each feature
# =============================================================================
# Q2 beds (switched from bedrooms by Kate, 18 Dec 2026)
save(by_group(x, "beds", L("beds")), "q02_price_by_beds.csv")
save(reg_table(price ~ beds, "price ~ beds") |> mutate(Term = term_label(Term)), "q02_regression_beds.csv")

# Q3 bathrooms, and shared vs private
save(by_group(x, "bathrooms", L("bathrooms")), "q03_price_by_bathrooms.csv")
save(by_group(x, "bathroom_shared", L("bathroom_shared")), "q03_price_by_bathroom_shared.csv")
save(bind_rows(reg_table(price ~ bathrooms, "price ~ bathrooms"),
               reg_table(price ~ bathroom_shared, "price ~ bathroom_shared")) |> mutate(Term = term_label(Term)),
     "q03_regression_bathrooms.csv")

# Q4 guest capacity
save(by_group(x, "accommodates", L("accommodates")), "q04_price_by_guests.csv")
save(reg_table(price ~ accommodates, "price ~ accommodates") |> mutate(Term = term_label(Term)), "q04_regression_guests.csv")

# Q5 amenities, in groups of 10
xa <- x |> mutate(amenity_group = cut(amenity_count, breaks = seq(0, 110, 10),
                                      labels = paste0(seq(1, 101, 10), "-", seq(10, 110, 10))))
save(by_group(xa, "amenity_group", paste(L("amenity_count"), "in groups of 10")), "q05_price_by_amenities.csv")
save(reg_table(price ~ amenity_count, "price ~ amenity_count") |> mutate(Term = term_label(Term)), "q05_regression_amenities.csv")

# Q6 rating, in groups
xr <- x |> mutate(rating_group = cut(review_scores_rating, breaks = c(-Inf, 4, 4.5, 4.8, 4.9, 5),
                                     labels = c("0 to below 4", "4 to below 4.5", "4.5 to below 4.8",
                                                "4.8 to below 4.9", "4.9 to 5"), right = FALSE, include.lowest = TRUE))
xr$rating_group <- as.character(xr$rating_group)
xr$rating_group[!is.na(xr$review_scores_rating) & xr$review_scores_rating == 5] <- "4.9 to 5"
save(by_group(xr, "rating_group", paste(L("review_scores_rating"), "in groups")), "q06_price_by_rating.csv")
save(reg_table(price ~ review_scores_rating, "price ~ review_scores_rating") |> mutate(Term = term_label(Term)), "q06_regression_rating.csv")

# Q7 neighbourhood
q7g <- by_group(x, "neighbourhood_cleansed", L("neighbourhood_cleansed"))
q7g <- q7g[order(-q7g[[paste("Median of", P)]]), ]
save(q7g, "q07_price_by_neighbourhood.csv")
save(reg_table(price ~ neighbourhood_cleansed, "price ~ neighbourhood_cleansed (compared with Buttes-Montmartre)") |>
       mutate(Term = term_label(Term)), "q07_regression_neighbourhood.csv")

# =============================================================================
# Q8. All features in one model
# =============================================================================
full_f <- price ~ bedrooms + beds + bathrooms + bathroom_shared + accommodates +
  amenity_count + review_scores_rating + neighbourhood_cleansed
full <- lm(full_f, data = x)
q8 <- reg_table(full_f, "price ~ all features") |> mutate(Term = term_label(Term))
save(q8, "q08_regression_all_features.csv")

# =============================================================================
# Q9. Each feature's slope alone vs in the full model
# =============================================================================
feat <- c(bedrooms = "bedrooms", beds = "beds", bathrooms = "bathrooms", bathroom_shared = "bathroom_sharedTRUE",
          accommodates = "accommodates", amenity_count = "amenity_count", review_scores_rating = "review_scores_rating")
q9 <- bind_rows(lapply(names(feat), function(v) {
  m1 <- lm(reformulate(v, "price"), data = x)
  tibble(Feature = L(v),
         `Slope alone (euros)` = round(coef(m1)[[feat[[v]]]], 3),
         `Listings used alone (count)` = nobs(m1),
         `Slope in full model (euros)` = round(coef(full)[[feat[[v]]]], 3),
         `Listings used in full model (count)` = nobs(full),
         `Change (full minus alone)` = round(coef(full)[[feat[[v]]]] - coef(m1)[[feat[[v]]]], 3))
}))
save(q9, "q09_slopes_alone_vs_full.csv")

# =============================================================================
# Q10. R squared of each feature alone vs all together
# =============================================================================
q10 <- bind_rows(lapply(c(names(feat), "neighbourhood_cleansed"), function(v) {
  m1 <- lm(reformulate(v, "price"), data = x)
  tibble(Model = paste("price ~", v), `Feature(s)` = L(v),
         `R squared` = round(summary(m1)$r.squared, 4), `Listings used (count)` = nobs(m1))
}), tibble(Model = "price ~ all features", `Feature(s)` = "All of the above",
           `R squared` = round(summary(full)$r.squared, 4), `Listings used (count)` = nobs(full)))
save(q10, "q10_r_squared_alone_vs_full.csv")

# =============================================================================
# Q11. Neighbourhood differences alone vs with all features
# =============================================================================
m7 <- lm(price ~ neighbourhood_cleansed, data = x)
nb <- grep("^neighbourhood_cleansed", names(coef(m7)), value = TRUE)
nn <- table(x$neighbourhood_cleansed)
q11 <- tibble(Term = nb) |>
  mutate(Neighbourhood = str_remove(Term, "^neighbourhood_cleansed"),
         `Listings in neighbourhood (count)` = as.integer(nn[Neighbourhood]),
         `Difference from Buttes-Montmartre, alone (euros)` = round(coef(m7)[Term], 2),
         `Listings used alone (count)` = nobs(m7),
         `Difference from Buttes-Montmartre, with all features (euros)` = round(coef(full)[Term], 2),
         `Listings used with all features (count)` = nobs(full),
         `Change (with all features minus alone)` = round(coef(full)[Term] - coef(m7)[Term], 2),
         `Small group flag` = flag(`Listings in neighbourhood (count)`)) |>
  select(-Term) |>
  rename(!!L("neighbourhood_cleansed") := Neighbourhood)
save(q11, "q11_neighbourhood_alone_vs_full.csv")

cat("\nTables saved:", length(list.files("output/tables", pattern = "^q[0-9]{2}_")), "\n")
cat("Groups flagged FEWER THAN 30 rows are marked in the 'Small group flag' column.\n")
