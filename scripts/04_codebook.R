# =============================================================================
# 04_codebook.R
# Writes documentation/codebook.md: one row per variable in the processed data.
#
# Reads:  data/processed/listings_clean.rds  (made by scripts/03_clean_data.R)
#         data/raw/InsideAirbnbDataDictionary.xlsx, sheet "listings.csv detail v4.3"
# Writes: documentation/codebook.md
#
# Definitions are quoted from the publisher's dictionary, with the sheet and row.
# Where the dictionary is silent the definition is UNDOCUMENTED and the label
# is left for Kate. Ranges and missing shares are computed from the processed
# file, never copied from the dictionary. Changes no data.
# =============================================================================

suppressPackageStartupMessages({
  library(dplyr)
  library(stringr)
  library(readxl)
})

if (!file.exists("README.md")) stop("Run this script from the project folder.")

processed  <- "data/processed/listings_clean.rds"
dict_file  <- "data/raw/InsideAirbnbDataDictionary.xlsx"
dict_sheet <- "listings.csv detail v4.3"
x <- readRDS(processed)
n <- nrow(x)
fmt <- function(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE)

# ---- Publisher's dictionary (row numbers are the spreadsheet's own rows) ----
d <- read_excel(dict_file, sheet = dict_sheet, col_names = FALSE, .name_repair = "minimal",
                col_types = "text")
dict_def <- function(field) {
  i <- which(d[[1]] == field)[1]
  if (is.na(i)) return(list(text = "UNDOCUMENTED (not in dictionary)", where = "", type = ""))
  txt <- d[[4]][i]
  where <- sprintf("dictionary sheet \"%s\", row %d", dict_sheet, i)
  if (is.na(txt) || txt == "") return(list(text = "UNDOCUMENTED", where = paste0(where, " (field listed, no description)"),
                                           type = ifelse(is.na(d[[2]][i]), "not stated", d[[2]][i])))
  txt <- str_squish(str_replace_all(txt, "[\r\n]+", " "))
  txt <- str_replace_all(txt, "\\|", "/")
  if (nchar(txt) > 220) txt <- paste0(substr(txt, 1, 217), "...")
  list(text = paste0("\"", txt, "\""), where = where, type = ifelse(is.na(d[[2]][i]), "not stated", d[[2]][i]))
}

# ---- What each variable is (labels from the dictionary wording) -------------
# label = "" means the dictionary is silent: left for Kate.
spec <- tibble::tribble(
  ~variable,               ~label,                                   ~units,                 ~source,                 ~transform,                                                                                    ~allowed,
  "id",                    "Listing ID",                             "",                     "id",                    "None (kept as text, because the 19-digit IDs are too long to store exactly as numbers)",    "unique per row (dictionary type: integer)",
  "price",                 "Nightly price",                          "euros per night",      "price",                 "Text such as \"$1,234.00\" converted to a number (step 3); rows with no price dropped (step 4)", "not stated (dictionary type: currency)",
  "room_type",             "Room type",                              "",                     "room_type",             "Stored as a category; comparison group Entire home/apt (step 16)",                         "Entire home/apt, Private room, Shared room, Hotel (as listed in the dictionary)",
  "property_type",         "Property type (chosen by the host)",     "",                     "property_type",         "None",                                                                                      "not stated (dictionary type: text)",
  "accommodates",          "Maximum number of guests",               "guests",               "accommodates",          "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "bedrooms",              "Number of bedrooms",                     "bedrooms",             "bedrooms",              "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "beds",                  "Number of beds",                         "beds",                 "beds",                  "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "bathrooms_text",        "Bathrooms, as written on Airbnb",        "",                     "bathrooms_text",        "None",                                                                                      "not stated (dictionary type: string)",
  "bathrooms",             "Number of bathrooms",                    "bathrooms",            "bathrooms_text",        "Created (step 6): the number in bathrooms_text; any half-bath = 0.5; \"No bathroom\" = 0; blank = missing", "0 or more, in steps of 0.5 (by construction)",
  "bathroom_shared",       "Bathroom is shared",                     "",                     "bathrooms_text",        "Created (step 7): TRUE if bathrooms_text contains \"shared\"; blank text = missing",          "TRUE or FALSE (by construction)",
  "amenities",             "",                                       "",                     "amenities",             "None",                                                                                      "not stated (dictionary type: json)",
  "amenity_count",         "Number of amenities listed",             "amenities",            "amenities",             "Created (steps 11-13): number of items in the amenities list, counted as listed; empty list = missing", "whole number, 1 or more (by construction: empty lists set to missing)",
  "neighbourhood_cleansed","Neighbourhood (from the listing's map location)", "",            "neighbourhood_cleansed","Stored as a category; comparison group Buttes-Montmartre (step 16)",                       "not stated (dictionary type: text)",
  "review_scores_rating",  "",                                       "",                     "review_scores_rating",  "None; missing kept as missing (step 14)",                                                    "not stated",
  "number_of_reviews",     "Number of reviews",                      "reviews",              "number_of_reviews",     "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "minimum_nights",        "Minimum nights per stay",                "nights",               "minimum_nights",        "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "maximum_nights",        "Maximum nights per stay",                "nights",               "maximum_nights",        "Stored as a number (step 3); listings above 1,125 dropped (step 21)",                        "1,125 or less (Kate's limit, step 21; dictionary type: integer)",
  "latitude",              "Latitude of the listing (approximate)",  "degrees",              "latitude",              "Stored as a number (step 3); values unchanged",                                             "not stated (dictionary type: numeric)",
  "longitude",             "Longitude of the listing (approximate)", "degrees",              "longitude",             "Stored as a number (step 3); values unchanged",                                             "not stated (dictionary type: numeric)",
  "last_scraped",          "Date the listing was collected",         "date (UTC)",           "last_scraped",          "Stored as a date (step 3); values unchanged",                                               "not stated (dictionary type: datetime; dates only accepted by Kate, 18 Dec 2026)",
  "availability_30",       "Days available in the next 30 days",     "days",                 "availability_30",       "Stored as a whole number (step 3); values unchanged",                                       "not stated (dictionary type: integer)",
  "above_similar_median", "Costs more than similar listings (1 = yes, 0 = no)", "", "price, accommodates, neighbourhood_cleansed, room_type", "Created (step 22): 1 if price is above the median price of listings with the same guest count, neighbourhood and room type; 0 otherwise", "0 or 1 (by construction)"
)
derived_def <- c(bathrooms = "bathrooms_text", bathroom_shared = "bathrooms_text", amenity_count = "amenities", above_similar_median = "price")
# Definitions written for columns the dictionary leaves blank; approved by Kate on 18 Dec 2026.
kate_def <- c(
  amenities = "The list of amenities the host says the listing offers, such as \"Wifi\", \"Kitchen\" and \"Washer\", stored as one text field in list form, like [\"Wifi\", \"Kitchen\"].",
  review_scores_rating = "The listing's overall rating from guest reviews, on a scale from 0 to 5. Missing when the listing has no reviews yet.")
kate_label <- c(amenities = "Amenities list", review_scores_rating = "Overall guest rating")

# ---- Observed values, computed from the processed file ----------------------
observed <- function(v) {
  z <- x[[v]]
  if (v == "id") return(sprintf("%s distinct of %s rows", fmt(n_distinct(z)), fmt(n)))
  if (is.factor(z)) {
    tb <- table(z)
    return(paste(sprintf("%s (%s)", names(tb), fmt(as.integer(tb))), collapse = "; "))
  }
  if (is.logical(z)) return(sprintf("TRUE (%s); FALSE (%s)", fmt(sum(z, na.rm = TRUE)), fmt(sum(!z, na.rm = TRUE))))
  if (inherits(z, "Date")) return(sprintf("%s to %s", min(z, na.rm = TRUE), max(z, na.rm = TRUE)))
  # Full precision, so the stated range contains every value exactly (no rounding).
  full <- function(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE, digits = 15)
  if (is.numeric(z)) return(sprintf("%s to %s", full(min(z, na.rm = TRUE)), full(max(z, na.rm = TRUE))))
  sprintf("text; %s distinct values", fmt(n_distinct(z[!is.na(z) & z != ""])))
}
missing_share <- function(v) {
  z <- x[[v]]
  m <- sum(is.na(z) | (is.character(z) & z == ""))
  sprintf("%.1f%% (%s of %s)", 100 * m / n, fmt(m), fmt(n))
}

# ---- Check observed values against the stated range -------------------------
outside <- list()
flag <- function(v, msg) outside[[length(outside) + 1]] <<- c(v, msg)
if (any(duplicated(x$id))) flag("id", "duplicated ids")
stated_rooms <- c("Entire home/apt", "Private room", "Shared room", "Hotel room")  # Kate, 18 Dec 2026: the dictionary's "Hotel" = "Hotel room"
extra_rooms <- setdiff(levels(x$room_type), stated_rooms)
if (length(extra_rooms)) flag("room_type", sprintf("value(s) not in the dictionary's list: %s (%s listings); the dictionary lists \"Hotel\"",
                                                   paste(extra_rooms, collapse = ", "), fmt(sum(x$room_type %in% extra_rooms))))
for (v in c("accommodates", "bedrooms", "beds", "number_of_reviews", "minimum_nights")) {
  z <- x[[v]]; if (any(!is.na(z) & z != round(z))) flag(v, "non-whole numbers, but dictionary type is integer")
}
b <- x$bathrooms
if (any(b < 0 | (b * 2) != round(b * 2), na.rm = TRUE)) flag("bathrooms", "values below 0 or not in steps of 0.5")
if (any(x$amenity_count < 1, na.rm = TRUE)) flag("amenity_count", "values below 1")
lt <- x$last_scraped
# Kate, 18 Dec 2026: dates only are acceptable for last_scraped, so this is not flagged.

# ---- Write the codebook -----------------------------------------------------
rows <- vapply(seq_len(nrow(spec)), function(i) {
  s <- spec[i, ]
  v <- s$variable
  def <- dict_def(if (v %in% names(derived_def)) derived_def[[v]] else v)
  if (v %in% names(derived_def)) {
    definition <- if (derived_def[[v]] %in% names(kate_def)) {
      sprintf("Created in this project from `%s`, which Kate defines as (the dictionary gives none): %s", derived_def[[v]], kate_def[[derived_def[[v]]]])
    } else sprintf("Created in this project from `%s`, which the dictionary defines as: %s", derived_def[[v]], def$text)
  } else if (v %in% names(kate_def)) {
    definition <- paste0("Kate's definition, based on observed values (the dictionary gives none): ", kate_def[[v]])
  } else definition <- def$text
  label <- if (v %in% names(kate_label)) kate_label[[v]] else if (s$label == "") "_left for Kate_" else s$label
  notes <- c()
  if (def$where != "") notes <- c(notes, paste0("Definition from ", def$where, "."))
  if (v == "price") notes <- c(notes, "Units: the dictionary says \"local currency\"; the publisher's Paris page shows prices in euros (https://insideairbnb.com/paris/).",
                               "Listings priced above 10,000 were dropped (step 5, decision 5B).")
  if (v == "room_type") notes <- c(notes, "The dictionary says \"three room types\" but lists four. The dictionary's \"Hotel\" is treated as the data's \"Hotel room\" (Kate's decision, 18 Dec 2026).")
  if (v == "bedrooms") notes <- c(notes, sprintf("%s listings have 0 bedrooms; what 0 means is not documented by the publisher.", fmt(sum(x$bedrooms == 0, na.rm = TRUE))))
  if (v %in% c("latitude", "longitude")) notes <- c(notes, "The publisher says listing locations are moved \"from 0-450 feet (150 metres) of the actual address\" (https://insideairbnb.com/data-assumptions/). Kept at Kate's request (18 Dec 2026); not used in models.")
  if (v == "maximum_nights") notes <- c(notes, sprintf("%s listings have minimum_nights greater than maximum_nights, kept as listed.", fmt(sum(x$minimum_nights > x$maximum_nights, na.rm = TRUE))))
  if (v == "review_scores_rating") notes <- c(notes, "Every missing rating belongs to a listing with 0 reviews.")
  if (v == "bathroom_shared") notes <- c(notes, "0/1 coding: TRUE = 1 (shared), FALSE = 0 (not shared), as used in the correlation matrix.")
  if (v == "above_similar_median") notes <- c(notes, "0/1 coding: 1 = yes, price is above the median of listings with the same guest count, neighbourhood and room type; 0 = no, at or below it. Yes/no target from Kate's approved predictive statement (18 Dec 2026). 514 groups; 2,606 listings are in groups of fewer than 30 and are kept.")
  if (v == "above_similar_median") notes <- c(notes, "Model use (Part 8): target of the linear probability model in scripts/10_model_above_median.R, which rebuilds it with the same rule and checks it is identical; a predicted probability of 0.5 or more is counted as a predicted yes.")
  if (v == "bathrooms") notes <- c(notes, sprintf("%s listings have more than 10 bathrooms, kept as listed (decision 8A).", fmt(sum(x$bathrooms > 10, na.rm = TRUE))))
  sprintf("| `%s` | %s | %s | %s | %s | %s | %s | %s | `%s` | %s | %s |",
          v, label, definition, class(x[[v]])[1], s$units, s$allowed, observed(v), missing_share(v),
          s$source, s$transform, paste(notes, collapse = " "))
}, character(1))

cb <- c("# Codebook",
        "",
        sprintf("_Written by `scripts/04_codebook.R` from `%s` (%s rows × %d columns). Definitions are quoted from the publisher's data dictionary (`data/raw/InsideAirbnbDataDictionary.xlsx`, sheet \"%s\"), with the row they come from. Where the dictionary gives no description, the definition is Kate's, written from the observed values, and says so. \"Observed values\" and \"%% missing\" are computed from the processed file. Re-run the script to rebuild this file._",
                processed, fmt(n), ncol(x), dict_sheet),
        "",
        "| Variable | Label (plain English) | Definition (publisher's words) | Type | Units | Allowed values (stated) | Observed values | % missing | Raw column | How it was transformed | Notes |",
        "|---|---|---|---|---|---|---|---|---|---|---|",
        rows,
        "",
        "## Checks",
        "",
        sprintf("- Variables in this codebook: %d. Columns in the processed file: %d. %s",
                nrow(spec), ncol(x), ifelse(nrow(spec) == ncol(x) && setequal(spec$variable, names(x)), "They match.", "THEY DO NOT MATCH.")),
        "- Variables whose observed values fall outside their stated allowed values or type:",
        if (length(outside)) vapply(outside, function(o) sprintf("  - `%s`: %s", o[1], o[2]), character(1)) else "  - none")
writeLines(cb, "documentation/codebook.md", useBytes = TRUE)

cat("Codebook rows:", nrow(spec), "| processed columns:", ncol(x),
    "| same variables:", setequal(spec$variable, names(x)), "\n")
cat("Outside stated range or type:\n")
if (length(outside)) for (o in outside) cat(" -", o[1], ":", o[2], "\n") else cat(" none\n")
