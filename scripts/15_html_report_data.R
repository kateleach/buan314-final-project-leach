# =============================================================================
# 15_html_report_data.R: build the data file for the interactive HTML report
# =============================================================================
# Builds, from the processed data, exactly the data each view of the HTML
# report needs (documentation/interactive_plan.md, plus the three model figures
# that are also in the LaTeX report), and saves them as one file:
#   docs/report_data.json
# and writes the same data into the marked block of docs/index.html (between
# "BEGIN REPORT DATA" and "END REPORT DATA"), so the page is rebuilt whenever the
# data change. The block also holds every number the text quotes, read from
# report/static/generated/numbers.tex (written by 13_report_tables.R), so the
# page and the PDF report quote the same numbers.
# Every view is summarised or sampled so that it draws at most 5,000 points.
# Labels come from documentation/codebook.md. No listing IDs, host details or
# map coordinates are written. Each summary, sample and rounding rule is
# recorded in documentation/wrangling_log.md (steps H1 to H11).
# Also writes output/tables/html_data_checks.csv: one number per view from the
# data file next to the same number in output/tables.
# Changes no data. Must run after 06, 09, 10, 12 and 13 (it checks against their tables).

suppressPackageStartupMessages({ library(dplyr); library(readr); library(stringr); library(jsonlite) })

set.seed(314)
x <- readRDS("data/processed/listings_clean.rds")
N <- nrow(x)
dir.create("docs", showWarnings = FALSE)
r2 <- function(v) round(v, 2)
q <- function(v, p) unname(quantile(v, p, names = FALSE))

# ---- Labels from the codebook ------------------------------------------------------
cb <- readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE)
cb <- grep("^\\| `", cb, value = TRUE)
lab <- setNames(sapply(str_split(cb, " \\| "), `[`, 2),
                str_remove_all(sapply(str_split(cb, " \\| "), `[`, 1), "^\\| |`"))
used_vars <- c("price", "accommodates", "bedrooms", "beds", "bathrooms", "bathroom_shared",
               "amenity_count", "review_scores_rating", "number_of_reviews", "minimum_nights",
               "maximum_nights", "availability_30", "latitude", "longitude",
               "neighbourhood_cleansed", "room_type", "above_similar_median")
labels <- as.list(lab[used_vars])
room_levels <- levels(x$room_type)
nbhd_levels <- sort(levels(x$neighbourhood_cleansed))

views <- list(); log_rows <- list()
add_log <- function(step, what, why) log_rows[[length(log_rows) + 1]] <<-
  sprintf("| %s | %s | %s | %s | %s | scripts/15_html_report_data.R |", step, what, why,
          format(N, big.mark = ","), format(N, big.mark = ","))

# ---- View 1 (Q1): histogram of price on a log scale ------------------------------------
# The bins are taken from the report figure itself (ggplot2, 60 bins on a log10 scale,
# as in scripts/12_report_figures.R), so the page draws exactly the same bars.
suppressPackageStartupMessages(library(ggplot2))
ld <- layer_data(ggplot(x, aes(x = price)) + geom_histogram(bins = 60) + scale_x_log10())
h1 <- list(counts = as.integer(ld$count))
views$q01_histogram <- list(
  bins = data.frame(from = r2(10^ld$xmin), to = r2(10^ld$xmax), listings = h1$counts),
  median = r2(median(x$price)), mean = r2(mean(x$price)), q25 = r2(q(x$price, .25)), q75 = r2(q(x$price, .75)),
  listings = N)
add_log("H1", "HTML data, Q1 histogram: counted all listings into the 60 bins of equal width on a log10 price scale used by the report figure (bin edges taken from the figure); bin edges, median, mean and quartiles rounded to 2 decimals",
        "The page draws bars, not 43,502 listings; same 60 bins as the report figure")

# ---- View 2 (Q4): median price by guests, one line per room type -----------------------------
v2 <- x |> group_by(room_type, accommodates) |>
  summarise(listings = n(), median = r2(median(price)), q25 = r2(q(price, .25)), q75 = r2(q(price, .75)),
            .groups = "drop") |>
  mutate(room_type = as.character(room_type), shown = listings >= 30)
views$q04_guests_room_type <- list(groups = v2, min_listings_shown = 30)
add_log("H2", "HTML data, Q4: median, 25th and 75th percentile of price for each room type x guest-count group (39 groups), rounded to 2 decimals; groups with fewer than 30 listings flagged, not removed",
        "Same summary as the report figure; hover shows the middle 50%")

# ---- Views 3 and 4 (Q6): rating groups and a sample of rated listings ---------------------------
xr <- x |> filter(!is.na(review_scores_rating))
grp <- cut(xr$review_scores_rating, breaks = c(-Inf, 4, 4.5, 4.8, 4.9, 5), right = FALSE, include.lowest = TRUE,
           labels = c("0 to below 4", "4 to below 4.5", "4.5 to below 4.8", "4.8 to below 4.9", "4.9 to 5"))
v3 <- xr |> mutate(group = grp) |> group_by(group) |>
  summarise(listings = n(), mean_rating = r2(mean(review_scores_rating)), mean_price = r2(mean(price)),
            median_price = r2(median(price)), from = min(review_scores_rating), to = max(review_scores_rating),
            .groups = "drop") |> mutate(group = as.character(group))
views$q06_rating_groups <- list(groups = v3, listings = nrow(xr))
m6 <- lm(price ~ review_scores_rating, data = xr)
smp <- xr[sample(nrow(xr), 5000), ]
views$q06_rating_scatter <- list(
  listings = smp |> transmute(rating = r2(review_scores_rating), price = r2(price),
                              room_type = as.character(room_type), guests = accommodates,
                              neighbourhood = as.character(neighbourhood_cleansed)),
  line = list(intercept = round(coef(m6)[[1]], 3), slope = round(coef(m6)[[2]], 3),
              r_squared = round(summary(m6)$r.squared, 4), listings_used = nobs(m6)),
  sample_size = 5000, rated_listings = nrow(xr), seed = 314)
add_log("H3", "HTML data, Q6 groups: mean rating, mean and median price of the 5 rating groups (36,088 rated listings), rounded to 2 decimals",
        "Same summary as the report's line figure")
add_log("H4", "HTML data, Q6 scatter: random sample of 5,000 of the 36,088 rated listings (seed 314) with rating, price, room type, guests and neighbourhood only; prices and ratings rounded to 2 decimals. Regression line fitted on all 36,088 rated listings",
        "Keeps the view under 5,000 points; 31,088 listings (86%) are not drawn, but the line uses every rated listing")

# ---- View 5 (Q9) and view 6 (Q11): slopes and neighbourhood gaps alone vs full model ---------------
full <- lm(price ~ bedrooms + beds + bathrooms + bathroom_shared + accommodates + amenity_count +
             review_scores_rating + neighbourhood_cleansed, data = x)
feat <- c(bedrooms = "bedrooms", beds = "beds", bathrooms = "bathrooms", bathroom_shared = "bathroom_sharedTRUE",
          accommodates = "accommodates", amenity_count = "amenity_count", review_scores_rating = "review_scores_rating")
v5 <- bind_rows(lapply(names(feat), function(v) {
  m1 <- lm(reformulate(v, "price"), data = x)
  tibble(variable = v, feature = lab[[v]], slope_alone = round(coef(m1)[[feat[[v]]]], 3), listings_alone = nobs(m1),
         slope_full = round(coef(full)[[feat[[v]]]], 3))
}))
views$q09_slopes <- list(features = v5, listings_full = nobs(full))
m7 <- lm(price ~ neighbourhood_cleansed, data = x)
nb <- grep("^neighbourhood_cleansed", names(coef(m7)), value = TRUE)
v6 <- tibble(neighbourhood = str_remove(nb, "^neighbourhood_cleansed"),
             gap_alone = r2(coef(m7)[nb]), gap_full = r2(coef(full)[nb])) |>
  mutate(listings = as.integer(table(x$neighbourhood_cleansed)[neighbourhood]), change = r2(gap_full - gap_alone))
views$q11_neighbourhoods <- list(neighbourhoods = v6, comparison = "Buttes-Montmartre",
                                 listings_alone = nobs(m7), listings_full = nobs(full))
add_log("H5", "HTML data, Q9: each feature's slope alone and in the all-features model (7 features), rounded to 3 decimals",
        "Same numbers as output/tables/q09_slopes_alone_vs_full.csv")
add_log("H6", "HTML data, Q11: each neighbourhood's difference from Buttes-Montmartre alone and in the all-features model (19 neighbourhoods), rounded to 2 decimals",
        "Same numbers as output/tables/q11_neighbourhood_alone_vs_full.csv")

# ---- View 7: correlation matrix with the listings behind each pair -----------------------------------
cv <- c("price", "accommodates", "bedrooms", "beds", "bathrooms", "bathroom_shared", "amenity_count",
        "review_scores_rating", "number_of_reviews", "minimum_nights", "maximum_nights", "availability_30",
        "latitude", "longitude", "above_similar_median")
cd <- x[, cv] |> mutate(across(everything(), as.numeric))
cmat <- round(cor(cd, use = "pairwise.complete.obs"), 3)
nmat <- crossprod(!is.na(as.matrix(cd)))
views$correlation <- list(variables = cv, labels = unname(lab[cv]), r = unname(cmat), listings = unname(nmat))
add_log("H7", "HTML data, correlation heat map: pairwise correlations of 15 variables rounded to 3 decimals, with the number of listings behind each pair (225 cells)",
        "Same matrix as output/tables/correlation_matrix.csv; latitude and longitude appear only as correlations, not as locations")

# ---- Views 8 and 9: price model, predicted against actual, and errors ----------------------------------
pm <- lm(price ~ accommodates + bathrooms + bedrooms + neighbourhood_cleansed + room_type + availability_30, data = x)
pdat <- tibble(predicted = fitted(pm), actual = x$price[as.integer(names(fitted(pm)))])
ps <- pdat[sample(nrow(pdat), 5000), ]
views$price_model <- list(
  listings = ps |> transmute(predicted = r2(predicted), actual = r2(actual)),
  r_squared = round(summary(pm)$r.squared, 4), rmse = r2(sqrt(mean(residuals(pm)^2))),
  listings_used = nobs(pm), sample_size = 5000, seed = 314,
  below_zero = sum(fitted(pm) < 0))
add_log("H8", "HTML data, price model figures: random sample of 5,000 of the 43,449 listings used by the price model (seed 314), with predicted and actual price only, rounded to 2 decimals; the error is actual minus predicted. R squared and RMSE from all 43,449",
        "Keeps each view under 5,000 points; 38,449 listings (88%) are not drawn")

# ---- View 10: yes/no model, predicted probability for actual yes and no --------------------------------
ym <- lm(above_similar_median ~ availability_30 + minimum_nights + bathroom_shared + review_scores_rating +
           amenity_count + bathrooms, data = x |> mutate(above_similar_median = as.integer(above_similar_median)))
yd <- tibble(p = fitted(ym), actual = as.integer(x$above_similar_median[as.integer(names(fitted(ym)))]))
v10 <- yd |> mutate(bin_from = floor(p / 0.02) * 0.02) |> count(actual, bin_from, name = "listings") |>
  mutate(bin_from = round(bin_from, 2), actual = ifelse(actual == 1, "Yes", "No"))
views$yes_model <- list(bins = v10, bin_width = 0.02, cutoff = 0.5, listings_used = nobs(ym),
                        correct_pct = round(100 * mean((yd$p >= 0.5) == (yd$actual == 1)), 2))
add_log("H9", "HTML data, yes/no model figure: counted the 35,920 listings used by the model into bins of 0.02 of predicted probability, separately for actual yes and no (only bins with listings are kept)",
        "The page draws lines through bin counts, not 35,920 listings; same bins as the report figure")

# ---- View 11: explorer (neighbourhood x nightly price range) ------------------------------------------
# Kate's design (19 Dec 2026): a guest chooses a neighbourhood and a price range; the chart
# shows how many listings each neighbourhood has in that range (the chosen one highlighted)
# and the table summarises the listings that match both choices.
ranges <- data.frame(id = c("any", "u100", "100-200", "200-300", "300-500", "500-1000", "1000+"),
                     label = c("Any price", "Under \u20ac100", "\u20ac100 to under \u20ac200", "\u20ac200 to under \u20ac300",
                               "\u20ac300 to under \u20ac500", "\u20ac500 to under \u20ac1,000", "\u20ac1,000 or more"),
                     from = c(0, 0, 100, 200, 300, 500, 1000), to = c(Inf, 100, 200, 300, 500, 1000, Inf),
                     stringsAsFactors = FALSE)
in_range <- function(p, i) p >= ranges$from[i] & p < ranges$to[i]
summ <- function(d) {
  n <- nrow(d); rated <- d$review_scores_rating[!is.na(d$review_scores_rating)]
  list(listings = n,
       median_price = if (n) r2(median(d$price)) else NA,
       mean_price = if (n) r2(mean(d$price)) else NA,
       median_guests = if (n) median(d$accommodates) else NA,
       median_amenities = if (n) median(d$amenity_count, na.rm = TRUE) else NA,
       mean_rating = if (length(rated)) r2(mean(rated)) else NA, rated = length(rated),
       entire_home_pct = if (n) round(100 * mean(d$room_type == "Entire home/apt"), 1) else NA,
       entire_home_count = sum(d$room_type == "Entire home/apt"),
       above_similar_pct = if (n) round(100 * mean(d$above_similar_median == 1), 1) else NA,
       above_similar_count = sum(d$above_similar_median == 1))
}
v11 <- list()
for (nb in c("All neighbourhoods", nbhd_levels)) for (i in seq_len(nrow(ranges))) {
  d <- x[in_range(x$price, i), ]
  if (nb != "All neighbourhoods") d <- d[d$neighbourhood_cleansed == nb, ]
  v11[[length(v11) + 1]] <- c(list(neighbourhood = nb, range = ranges$id[i]), summ(d))
}
counts11 <- lapply(seq_len(nrow(ranges)), function(i)
  as.list(setNames(as.integer(table(factor(x$neighbourhood_cleansed[in_range(x$price, i)], levels = nbhd_levels))), nbhd_levels)))
names(counts11) <- ranges$id
views$explorer <- list(ranges = ranges |> mutate(to = ifelse(is.infinite(to), NA, to)),
                       neighbourhoods = nbhd_levels, combinations = v11, counts_by_neighbourhood = counts11,
                       start = list(neighbourhood = "All neighbourhoods", range = "100-200"), small_group = 30)
add_log("H10", "HTML data, explorer: for each of the 147 combinations of neighbourhood (all or one of 20) and nightly price range (any, or one of 6 ranges from under 100 to 1,000 or more euros), computed the number of listings, median and mean price, median guests, median amenities, mean rating (with its count), share of entire homes and share costing more than similar listings; plus listings per neighbourhood in each range for the chart; prices and ratings rounded to 2 decimals, shares to 1 decimal",
        "Two controls change the chart and summary table without sending individual listings to the page")

# ---- Numbers quoted in the text (same as the PDF report) ------------------------------------------
nt <- readLines("report/static/generated/numbers.tex", encoding = "UTF-8", warn = FALSE)
nt <- str_match(nt, "^\\\\newcommand\\{\\\\([A-Za-z]+)\\}\\{(.*)\\}$")
nt <- nt[!is.na(nt[, 1]), , drop = FALSE]
numbers <- setNames(as.list(str_replace_all(nt[, 3], c("\\\\textminus\\{\\}" = "\u2212", "\\\\%" = "%", "\\{,\\}" = ","))),
                    nt[, 2])
if (any(str_detect(unlist(numbers), "\\\\"))) stop("A number in numbers.tex still contains LaTeX.")

# ---- Tables 1 to 7: the same tables the PDF report shows -------------------------------------------
# Read from the LaTeX tables written by 13_report_tables.R and turned into plain text, so the
# page's tables match the PDF report cell for cell.
latex_to_text <- function(s) {
  s <- str_replace_all(s, c("\\\\texttt\\{([^}]*)\\}" = "\\1", "\\\\euro\\{\\}" = "\u20ac", "\\\\textminus\\{\\}" = "\u2212",
                            "\\$R\\^2\\$" = "R\u00b2", "\\$p\\$" = "p", "\\$<\\$" = "<", "\\\\%" = "%", "\\\\\\$" = "$",
                            "\\\\_" = "_", "\\\\&" = "&", "\\\\quad\\s*" = "\u2003", "\\\\ " = " ", "``" = "\u201c", "''" = "\u201d", "---" = "\u2014"))
  str_squish(s)
}
read_tex_table <- function(name) {
  l <- readLines(file.path("report/static/generated/tables", paste0(name, ".tex")), encoding = "UTF-8", warn = FALSE)
  head_i <- which(str_detect(l, "^\\\\toprule"))[1] + 1
  start <- max(which(str_detect(l, "^\\\\midrule|^\\\\endlastfoot"))) + 1
  end <- which(str_detect(l, "^\\\\bottomrule|^\\\\end\\{(tabular|longtable)\\}"))
  end <- min(end[end >= start]) - 1
  split_row <- function(r) latex_to_text(str_split(str_remove(r, "\\\\\\\\\\s*$"), " & ")[[1]])
  body <- l[start:end]; body <- body[str_detect(body, "\\\\\\\\\\s*$")]
  list(header = split_row(l[head_i]), rows = lapply(body, split_row))
}
report_tables <- list(table_key_variables = read_tex_table("tab_key_variables"), table_cleaning = read_tex_table("tab_cleaning"),
                      table_price_model = read_tex_table("tab_price_model"), table_yes_model = read_tex_table("tab_yes_model"),
                      table_confusion = read_tex_table("tab_confusion"), table_model_fit = read_tex_table("tab_model_fit"),
                      table_cases = read_tex_table("tab_cases"))
if (any(str_detect(unlist(report_tables), "\\\\"))) stop("A table cell still contains LaTeX.")
cat("Tables for the page:", paste(sapply(report_tables, function(z) length(z$rows)), collapse = ", "), "rows\n")

# ---- Write the file --------------------------------------------------------------------------
out <- list(
  title = "Paris AirBnB Analysis: data for the interactive report",
  source = "Inside Airbnb, Paris, scraped 16 September 2026 (processed data), CC BY 4.0",
  built_by = "scripts/15_html_report_data.R", processed_listings = N,
  labels = labels, colours = fromJSON("report/static/figure_colors.json"), numbers = numbers, tables = report_tables, views = views)
write_json(out, "docs/report_data.json", auto_unbox = TRUE, na = "null", digits = NA)

# ---- Write the same data into the marked block of docs/index.html ------------------------------------
page <- "docs/index.html"
if (file.exists(page)) {
  html <- paste(readLines(page, encoding = "UTF-8", warn = FALSE), collapse = "\n")
  begin <- "<!-- BEGIN REPORT DATA"; end <- "<!-- END REPORT DATA -->"
  b <- str_locate(html, fixed(begin))[1, "start"]; e <- str_locate(html, fixed(end))[1, "end"]
  if (is.na(b) || is.na(e) || e < b) stop("docs/index.html has no BEGIN/END REPORT DATA block.")
  js <- as.character(toJSON(out, auto_unbox = TRUE, na = "null", digits = NA))
  js <- str_replace_all(js, fixed("</"), "<\\/")               # keeps the block from closing early
  block <- paste0("<!-- BEGIN REPORT DATA: written by scripts/15_html_report_data.R from the processed data. Do not edit by hand. -->\n",
                  "<script id=\"report-data\" type=\"application/json\">", js, "</script>\n", end)
  html <- paste0(substr(html, 1, b - 1), block, substr(html, e + 1, nchar(html)))
  con <- file(page, open = "wb"); writeBin(charToRaw(enc2utf8(paste0(html, "\n"))), con); close(con)
  cat(sprintf("Wrote the data block into docs/index.html: page is now %.0f KB\n", file.size(page) / 1024))
} else cat("docs/index.html not found: data block not written.\n")
add_log("H11", "Saved docs/report_data.json and wrote the same data, plus the numbers quoted in the text, into the marked data block of docs/index.html; no listing IDs, host details or coordinates",
        "The page carries its own data, so it works as one file with no internet connection")

# ---- Record the steps in the wrangling log (replacing this script's earlier rows) -------------------
wl <- readLines("documentation/wrangling_log.md", encoding = "UTF-8", warn = FALSE)
wl <- wl[!str_detect(wl, "scripts/15_html_report_data.R")]
writeLines(c(wl, unlist(log_rows)), "documentation/wrangling_log.md", useBytes = TRUE)

# ---- Records per view ------------------------------------------------------------------------
recs <- c(q01_histogram = 60, q04_guests_room_type = nrow(v2), q06_rating_groups = nrow(v3),
          q06_rating_scatter = nrow(smp), q09_slopes = nrow(v5), q11_neighbourhoods = nrow(v6),
          correlation = length(cmat), price_model = nrow(ps), yes_model = nrow(v10),
          explorer = length(v11))
cat(sprintf("Wrote docs/report_data.json: %.0f KB\n", file.size("docs/report_data.json") / 1024))
cat("Records per view:\n"); print(recs)

# ---- Check one number per view against output/tables -------------------------------------------
tb <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
q01 <- tb("q01_price_summary.csv"); q04 <- tb("q04_figure_data.csv"); q06 <- tb("q06_figure_data.csv")
q06r <- tb("q06_regression_rating.csv"); q09 <- tb("q09_slopes_alone_vs_full.csv"); q11 <- tb("q11_neighbourhood_alone_vs_full.csv")
cmt <- tb("correlation_matrix.csv"); pf <- tb("model_price_fit.csv"); yf <- tb("model_yes_fit.csv")
yc <- tb("model_yes_confusion.csv"); q07 <- tb("q07_price_by_neighbourhood.csv")
pf$Value <- suppressWarnings(as.numeric(pf$Value)); yf$Value <- suppressWarnings(as.numeric(yf$Value))
ex <- function(n, r) Filter(function(z) z$neighbourhood == n && z$range == r, v11)[[1]]
checks <- tribble(
  ~View, ~Number, ~`In data file`, ~`In output/tables`, ~Table,
  "Q1 histogram", "Listings (sum of bin counts)", sum(h1$counts), q01[[2]][q01$Measure == "Listings with a price (count)"], "q01_price_summary.csv",
  "Q4 guests by room type", "Median price, Entire home/apt, 2 guests", v2$median[v2$room_type == "Entire home/apt" & v2$accommodates == 2],
    q04[[4]][q04[[1]] == "Entire home/apt" & q04[[2]] == 2], "q04_figure_data.csv",
  "Q6 rating groups", "Mean price, rating 0 to below 4", v3$mean_price[1], q06[[4]][1], "q06_figure_data.csv",
  "Q6 scatter", "Regression slope (euros per rating point)", views$q06_rating_scatter$line$slope, q06r[[3]][2], "q06_regression_rating.csv",
  "Q9 slopes", "Bedrooms slope in full model", v5$slope_full[v5$variable == "bedrooms"], q09[[4]][1], "q09_slopes_alone_vs_full.csv",
  "Q11 neighbourhoods", "Élysée gap with all features", v6$gap_full[v6$neighbourhood == "Élysée"],
    q11[[5]][q11[[1]] == "Élysée"], "q11_neighbourhood_alone_vs_full.csv",
  "Correlation heat map", "Correlation of price and guests", cmat["price", "accommodates"], cmt[[3]][1], "correlation_matrix.csv",
  "Price model figures", "R squared", views$price_model$r_squared, pf$Value[pf$Measure == "R squared"], "model_price_fit.csv",
  "Price model figures", "RMSE (euros)", views$price_model$rmse, pf$Value[pf$Measure == "Root mean squared error (euros)"], "model_price_fit.csv",
  "Yes/no model figure", "Listings used (sum of bin counts)", sum(v10$listings), yf$Value[yf$Measure == "Rows used (count)"], "model_yes_fit.csv",
  "Yes/no model figure", "Actual yes (sum of yes bins)", sum(v10$listings[v10$actual == "Yes"]), sum(yc[[3]]), "model_yes_confusion.csv",
  "Explorer", "Mean price, Élysée, any price", ex("Élysée", "any")$mean_price, q07[[4]][q07[[1]] == "Élysée"], "q07_price_by_neighbourhood.csv",
  "Explorer", "Median price, all neighbourhoods, any price", ex("All neighbourhoods", "any")$median_price, q01[[2]][q01$Measure == "Median"], "q01_price_summary.csv"
) |> mutate(Match = abs(`In data file` - `In output/tables`) < 1e-6)
write_csv(checks, "output/tables/html_data_checks.csv")
print(as.data.frame(checks), right = FALSE)
if (!all(checks$Match)) stop("A number in docs/report_data.json does not match output/tables.")
cat("All", nrow(checks), "checks match.\n")
