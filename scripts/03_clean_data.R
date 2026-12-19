# =============================================================================
# 03_clean_data.R
# Cleans the raw listings file using ONLY the steps Kate approved on
# 18 Dec 2026 (see documentation/cleaning_plan.md, "My decision").
#
# Reads:   data/raw/listings.csv.gz            (never changed)
# Writes:  data/processed/listings_clean.rds   (keeps column types; for later scripts)
#          data/processed/listings_clean.csv   (same data, opens in a spreadsheet)
#          documentation/wrangling_log.md      (one row per step)
#          (the codebook is written by scripts/04_codebook.R)
#
# After each step the script prints rows before and after. If a step affects a
# different number of rows or values than the plan predicted, it STOPS.
# Run from the project folder (the one that holds README.md).
# =============================================================================

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(stringr)
})

if (!file.exists("README.md")) stop("Run this script from the project folder.")

raw_file  <- "data/raw/listings.csv.gz"
out_rds   <- "data/processed/listings_clean.rds"
out_csv   <- "data/processed/listings_clean.csv"
script    <- "scripts/03_clean_data.R"

fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)

# Stop if a count differs from the plan's prediction.
check <- function(step, what, actual, expected) {
  if (actual != expected) {
    stop(sprintf("STOPPED at step %s: %s was %s, but the plan predicted %s. Nothing was saved.",
                 step, what, fmt(actual), fmt(expected)), call. = FALSE)
  }
  cat(sprintf("   check passed: %s = %s (plan: %s)\n", what, fmt(actual), fmt(expected)))
}

log_rows <- list()
log_step <- function(step, what, why, before, after) {
  cat(sprintf("Step %-3s rows before: %7s | rows after: %7s | %s\n", step, fmt(before), fmt(after), what))
  log_rows[[length(log_rows) + 1]] <<- data.frame(step = step, what = what, why = why,
                                                  before = before, after = after)
}

# ---- Read the raw file (every column as text, exactly as stored) -----------
x <- read_csv(raw_file, col_types = cols(.default = col_character()), progress = FALSE)
n_raw <- nrow(x)
cat("Raw file:", fmt(n_raw), "rows x", ncol(x), "columns\n\n")
check("0", "rows in raw file", n_raw, 77149)
log_step("0", "Raw data downloaded into data/raw; nothing changed (no rows or columns dropped, filled or recoded)",
         "Starting point for all later cleaning steps", n_raw, n_raw)

# ---- Step 1: keep the 14 columns the analysis needs (decision: 1A) ---------
keep <- c("id", "price", "room_type", "property_type", "accommodates", "bedrooms", "beds",
          "bathrooms_text", "amenities", "neighbourhood_cleansed", "review_scores_rating",
          "number_of_reviews", "minimum_nights", "maximum_nights", "latitude", "longitude",
          "availability_30", "last_scraped")
before <- nrow(x)
x <- x[, keep]
check("1", "columns kept", ncol(x), 18)
log_step("1", "Kept 18 columns: id, price, room_type, property_type, accommodates, bedrooms, beds, bathrooms_text, amenities, neighbourhood_cleansed, review_scores_rating, number_of_reviews, minimum_nights, maximum_nights, latitude, longitude, availability_30, last_scraped. Dropped the other 72 (incl. 13 empty and the personal/host columns).",
         "Keeps every variable in the problem statements plus a few for checking; keeps personal details out of the processed file (decision 1A; revised 18 Dec 2026 at Kate's request to add maximum_nights, latitude and longitude, and availability_30 so the yes/no target has a variable correlated at 0.2 or more)", before, nrow(x))

# ---- Step 2: keep original column names (decision: 2B) ---------------------
log_step("2", "No change: original column names kept", "Kate's decision 2B", nrow(x), nrow(x))

# ---- Step 3: convert price from text to a number in euros (decision: 3A) ---
before <- nrow(x)
has_price_text <- !is.na(x$price) & x$price != ""
raw_text <- x   # text copy, used only to check that no values are lost below
x$price <- parse_number(x$price)
check("3", "price values converted to numbers", sum(!is.na(x$price)), 43537)
check("3", "price values still missing", sum(is.na(x$price)), 33612)
check("3", "price values that were text but failed to convert", sum(has_price_text & is.na(x$price)), 0)
x <- x |> mutate(accommodates = as.integer(accommodates), bedrooms = as.integer(bedrooms),
                 beds = as.integer(beds), review_scores_rating = as.numeric(review_scores_rating),
                 number_of_reviews = as.integer(number_of_reviews),
                 minimum_nights = as.integer(minimum_nights), maximum_nights = as.numeric(maximum_nights),
                 latitude = as.numeric(latitude), longitude = as.numeric(longitude),
                 availability_30 = as.integer(availability_30),
                 last_scraped = as.Date(last_scraped))
for (v in c("accommodates", "bedrooms", "beds", "review_scores_rating", "number_of_reviews",
            "minimum_nights", "maximum_nights", "latitude", "longitude", "availability_30", "last_scraped")) {
  check("3", paste0(v, " values lost when stored as a number/date"),
        sum(is.na(x[[v]])) - sum(is.na(raw_text[[v]]) | raw_text[[v]] == ""), 0)
}
log_step("3", "Converted price from text (e.g. \"$1,234.00\") to a number in euros: 43,537 values converted, 33,612 missing. Numeric columns (accommodates, bedrooms, beds, review_scores_rating, number_of_reviews, minimum_nights, maximum_nights, latitude, longitude, availability_30) set to numbers and last_scraped to a date; no values changed.",
         "Price must be a number to compare or model it; the $ sign is an export artifact per the data dictionary (decision 3A)", before, nrow(x))

# ---- Step 4: drop listings with no price (decision: 4B) --------------------
before <- nrow(x)
x <- x |> filter(!is.na(price))
check("4", "rows removed", before - nrow(x), 33612)
check("4", "rows remaining", nrow(x), 43537)
log_step("4", "Dropped 33,612 listings with no price",
         "Price is the outcome in every problem statement, so rows without it cannot be used (decision 4B)", before, nrow(x))

# ---- Step 5: drop listings priced over 10,000 (decision 5B, 18 Dec 2026) -----
# Kate first kept them (5A); on 18 Dec 2026 she chose to drop them, because these
# 31 listings (0.07%) changed the all-features regression a great deal (R squared
# 0.0607 with them, 0.3195 without) and a nightly price over 10,000 euros is outside
# the range of the question (what a traveller pays). They were not checked for errors.
before <- nrow(x)
over10k <- x$price > 10000
check("5", "listings priced above 10,000 (dropped)", sum(over10k), 31)
x <- x[!over10k, ]
check("5", "rows remaining", nrow(x), 43506)
log_step("5", "Dropped 31 listings priced above 10,000 euros per night (highest 100,666.10)",
         "Outside the range of the question (what a traveller pays) and they changed the all-features regression a great deal (decision 5B, 18 Dec 2026; replaces 5A)", before, nrow(x))

# ---- Step 6: number of bathrooms from bathrooms_text (decision: 6A) --------
before <- nrow(x)
bt <- str_to_lower(x$bathrooms_text)
x$bathrooms <- case_when(
  is.na(bt) | bt == ""          ~ NA_real_,
  str_detect(bt, "half-bath")   ~ 0.5,
  bt == "no bathroom"           ~ 0,
  TRUE                          ~ suppressWarnings(parse_number(bt))
)
# The plan predicted that every non-blank text converts and only blanks are missing.
check("6", "non-blank bathroom texts that failed to convert",
      sum(!is.na(bt) & bt != "" & is.na(x$bathrooms)), 0)
log_step("6", sprintf("Created bathrooms (number) from bathrooms_text: number in the text; any half-bath = 0.5; \"No bathroom\" = 0; blank = missing (%s missing)", fmt(sum(is.na(x$bathrooms)))),
         "The numeric bathrooms column in the raw file is empty; the problem statement uses number of bathrooms (decision 6A)", before, nrow(x))

# ---- Step 7: shared bathroom yes/no (decision: 7A) -------------------------
before <- nrow(x)
x$bathroom_shared <- ifelse(is.na(bt) | bt == "", NA, str_detect(bt, "shared"))
# Consistency check (not a plan figure): every listing with a bathrooms number gets a yes/no.
check("7", "bathroom_shared values created vs. listings with a bathrooms number", sum(!is.na(x$bathroom_shared)), sum(!is.na(x$bathrooms)))
log_step("7", sprintf("Created bathroom_shared (TRUE/FALSE): TRUE when bathrooms_text contains \"shared\" (%s TRUE, %s FALSE, %s missing)",
                      fmt(sum(x$bathroom_shared, na.rm = TRUE)), fmt(sum(!x$bathroom_shared, na.rm = TRUE)),
                      fmt(sum(is.na(x$bathroom_shared)))),
         "Keeps whether the bathroom is shared, which matters to a traveller (decision 7A)", before, nrow(x))

# ---- Steps 8 and 9: keep large bathroom and bedroom counts (decisions 8A, 9A)
log_step("8", sprintf("No change: %s listings with more than 10 bathrooms kept, count as listed", fmt(sum(x$bathrooms > 10, na.rm = TRUE))),
         "Kate's decision 8A", nrow(x), nrow(x))
log_step("9", sprintf("No change: listings with more bedrooms than guests (%s) or more than 10 bedrooms (%s) kept, count as listed",
                      fmt(sum(x$bedrooms > x$accommodates, na.rm = TRUE)), fmt(sum(x$bedrooms > 10, na.rm = TRUE))),
         "Kate's decision 9A", nrow(x), nrow(x))

# ---- Steps 11-13: amenity count; empty lists marked missing (11A, 12A, 13B)
before <- nrow(x)
items <- str_match_all(x$amenities, '"((?:[^"\\\\]|\\\\.)*)"')
x$amenity_count <- vapply(items, nrow, integer(1))
empty <- x$amenities == "[]"
check("13", "empty amenities lists set to missing", sum(empty), 48)
x$amenity_count[empty] <- NA_integer_
log_step("11-13", sprintf("Created amenity_count = number of items in the amenities list, counted as listed (median %s, max %s); the 48 empty lists set to missing",
                          fmt(median(x$amenity_count, na.rm = TRUE)), fmt(max(x$amenity_count, na.rm = TRUE))),
         "Problem statement uses number of amenities; an empty list is more likely not filled in than a real 0 (decisions 11A, 12A, 13B)", before, nrow(x))

# ---- Step 14: keep rows with no rating, rating missing (decision 14A) ------
check("14", "rows with no rating (kept, rating missing)", sum(is.na(x$review_scores_rating)), 7415)
log_step("14", "No change: 7,415 listings with no rating kept, rating left missing (all have 0 reviews)",
         "Kate's decision 14A", nrow(x), nrow(x))

# ---- Step 16: room type and neighbourhood as categories (decision 16A) -----
before <- nrow(x)
room_levels  <- names(sort(table(x$room_type), decreasing = TRUE))
neigh_levels <- names(sort(table(x$neighbourhood_cleansed), decreasing = TRUE))
# Plan: the comparison group is Entire home/apt and Buttes-Montmartre.
check("16", "room_type categories", length(room_levels), 4)
check("16", "neighbourhood categories", length(neigh_levels), 20)
x$room_type <- relevel(factor(x$room_type), ref = "Entire home/apt")
x$neighbourhood_cleansed <- relevel(factor(x$neighbourhood_cleansed), ref = "Buttes-Montmartre")
log_step("16", sprintf("Stored room_type (4 categories) and neighbourhood_cleansed (20) as categories; comparison groups Entire home/apt and Buttes-Montmartre (most common after step 4: %s; %s)",
                       room_levels[1], neigh_levels[1]),
         "Lets averages and regressions compare categories against a fixed group (decision 16A)", before, nrow(x))

# ---- Step 21: maximum_nights limited to 1,125 (decision 21B, 18 Dec 2026) ---
# Listings whose maximum_nights is above 1,125 are dropped. Listings with no
# maximum_nights value are kept (they are not above the limit).
before <- nrow(x)
over <- !is.na(x$maximum_nights) & x$maximum_nights > 1125
check("21", "listings with maximum_nights above 1,125", sum(over), 4)
x <- x[!over, ]
check("21", "rows remaining", nrow(x), 43502)
log_step("21", "Dropped 4 listings with maximum_nights above 1,125 (one at 3,000 and three at 2,147,483,647); the maximum allowed is now 1,125",
         "1,125 is a common upper setting in the data (8,842 listings); values above it look like placeholders (decision 21B)", before, nrow(x))

# ---- Step 22: yes/no target above_similar_median (Kate's decision, 18 Dec 2026)
# 1 = the listing's price is above the median price of listings with the same
# guest count (accommodates), neighbourhood and room type; 0 = at or below it.
# This is the target in Kate's approved predictive statement. It replaces an
# earlier version (costs_more_than_predicted), which was built from a regression
# on the same features and had no correlation of 0.2 or more with any variable.
before <- nrow(x)
x <- x |>
  group_by(accommodates, neighbourhood_cleansed, room_type) |>
  mutate(group_median = median(price), group_size = n()) |>
  ungroup()
x$above_similar_median <- as.integer(x$price > x$group_median)
check("22", "groups of similar listings (same guests, neighbourhood, room type)",
      nrow(dplyr::distinct(x, accommodates, neighbourhood_cleansed, room_type)), 514)
check("22", "listings coded 1 (price above the group median)", sum(x$above_similar_median == 1), 21545)
check("22", "listings coded 0 (price at or below the group median)", sum(x$above_similar_median == 0), 21957)
check("22", "listings in groups with fewer than 30 listings (kept)", sum(x$group_size < 30), 2606)
log_step("22", "Created above_similar_median: 1 if price is above the median price of listings with the same guest count, neighbourhood and room type (514 groups), 0 otherwise; 21,545 coded 1, 21,957 coded 0, none missing; the 2,606 listings in groups of fewer than 30 are kept",
         "Yes/no target from Kate's approved predictive statement; replaces costs_more_than_predicted (Kate's decision, 18 Dec 2026); no rows removed", before, nrow(x))
x <- x |> select(-group_median, -group_size)

# ---- Save ------------------------------------------------------------------
x <- x |> select(id, price, room_type, property_type, accommodates, bedrooms, beds,
                 bathrooms_text, bathrooms, bathroom_shared, amenities, amenity_count,
                 neighbourhood_cleansed, review_scores_rating, number_of_reviews,
                 minimum_nights, maximum_nights, latitude, longitude, availability_30,
                 last_scraped, above_similar_median)
dir.create("data/processed", showWarnings = FALSE)
saveRDS(x, out_rds)
write_csv(x, out_csv, na = "")
log_step("save", sprintf("Saved %s and %s (%s rows x %d columns)", out_rds, out_csv, fmt(nrow(x)), ncol(x)),
         "Processed data for analysis", nrow(x), nrow(x))

# ---- Wrangling log ----------------------------------------------------------
lg <- bind_rows(log_rows)
wl <- c("# Wrangling Log", "",
        "_Written by `scripts/01_download_data.R` (step 0) and `scripts/03_clean_data.R` (steps 1 to 16). Step numbers match `documentation/cleaning_plan.md`. Re-run `03_clean_data.R` to rebuild this file._", "",
        "| Step | What changed | Why | Rows before | Rows after | Script |",
        "|---|---|---|---|---|---|",
        sprintf("| %s | %s | %s | %s | %s | %s |", lg$step, lg$what, lg$why, fmt(lg$before), fmt(lg$after),
                ifelse(lg$step == "0", "scripts/01_download_data.R", script)))
writeLines(wl, "documentation/wrangling_log.md", useBytes = TRUE)

# The codebook is written by scripts/04_codebook.R.

# ---- Accounting -------------------------------------------------------------
removed <- lg$before - lg$after
cat("\nAccounting\n")
cat(sprintf("  Rows in raw file:          %7s\n", fmt(n_raw)))
for (i in which(removed != 0)) cat(sprintf("  minus step %-5s removed:   %7s\n", lg$step[i], fmt(removed[i])))
cat(sprintf("  = rows in processed file:  %7s   (check: %s)\n", fmt(nrow(x)),
            ifelse(n_raw - sum(removed) == nrow(x), "adds up", "DOES NOT ADD UP")))
