# =============================================================================
# 02_audit_data.R
# Read-only audit of the raw listings file.
# Profiles every column and lists problems, then writes
# documentation/data_audit.md.
#
# This script changes nothing: it does not edit data/raw, drops nothing,
# fixes nothing and saves no data file. Its only output is the audit report.
# Run from the project folder (the one that holds README.md).
# =============================================================================

suppressPackageStartupMessages({
  library(readr)
  library(dplyr)
  library(stringr)
  library(readxl)
})

if (!file.exists("README.md")) stop("Run this script from the project folder.")

data_file       <- "data/raw/listings.csv.gz"
dictionary_file <- "data/raw/InsideAirbnbDataDictionary.xlsx"
dictionary_sheet <- "listings.csv detail v4.3"   # chosen by Kate on 18 Dec 2026
audit_path      <- "documentation/data_audit.md"

# ---- Read the data two ways (nothing is changed) ----------------------------
# 1. As readr guesses the types: this is "type as read".
raw <- read_csv(data_file, guess_max = 100000, progress = FALSE, show_col_types = FALSE)
# 2. Every column as text, so values can be checked exactly as stored.
txt <- read_csv(data_file, col_types = cols(.default = col_character()),
                na = character(), progress = FALSE)
n <- nrow(raw)

# ---- Data dictionary --------------------------------------------------------
d <- read_excel(dictionary_file, sheet = dictionary_sheet, col_names = FALSE,
                .name_repair = "minimal", col_types = "text")
h <- which(d[[1]] == "Field")[1]
d <- d[(h + 1):nrow(d), ]
dict <- tibble(field = d[[1]], dict_type = d[[2]], description = d[[4]]) |>
  filter(!is.na(field))
dict_desc <- setNames(dict$description, dict$field)

# ---- Privacy: columns whose values are never written to the report ---------
# Their type, missing share and distinct count are still reported.
private_cols <- c("listing_url", "picture_url", "host_id", "host_url", "host_name",
                  "host_location", "host_about", "host_thumbnail_url",
                  "host_picture_url", "host_neighbourhood", "host_profile_id",
                  "host_profile_url", "name", "description", "neighborhood_overview",
                  "license", "latitude", "longitude")

# ---- Helpers ----------------------------------------------------------------
fmt  <- function(x, d = 0) format(round(x, d), big.mark = ",", nsmall = d, scientific = FALSE, trim = TRUE)
pct  <- function(k, total = n) sprintf("%.1f%%", 100 * k / total)
cell <- function(x) {                       # make text safe for a Markdown table
  x <- ifelse(is.na(x), "NA", as.character(x))
  x <- str_replace_all(x, "[\r\n]+", " ")
  x <- str_replace_all(x, "\\|", "/")
  ifelse(nchar(x) > 60, paste0(substr(x, 1, 57), "..."), x)
}
is_blank <- function(v) is.na(v) | v == ""

# ---- 1. Profile every column ------------------------------------------------
profile <- lapply(names(raw), function(col) {
  v      <- raw[[col]]
  stored <- txt[[col]]
  type   <- class(v)[1]
  miss   <- sum(is_blank(stored))
  dist   <- n_distinct(stored[!is_blank(stored)])
  num    <- ""
  top    <- ""
  if (is.numeric(v) && !col %in% private_cols) {
    num <- sprintf("min %s / median %s / mean %s / max %s",
                   fmt(min(v, na.rm = TRUE), 2), fmt(median(v, na.rm = TRUE), 2),
                   fmt(mean(v, na.rm = TRUE), 2), fmt(max(v, na.rm = TRUE), 2))
  } else if (is.numeric(v)) {
    num <- "not shown (location / identifier)"
  }
  if (!is.numeric(v)) {
    if (col %in% private_cols) {
      top <- "not shown (personal or identifying text)"
    } else {
      tb  <- sort(table(stored[!is_blank(stored)]), decreasing = TRUE)
      tb  <- head(tb, 5)
      top <- paste(sprintf("%s (%s)", cell(names(tb)), fmt(as.integer(tb))), collapse = "; ")
    }
  }
  def <- if (col %in% names(dict_desc)) {
    if (is.na(dict_desc[[col]]) || dict_desc[[col]] == "") "UNDOCUMENTED (listed, no description)" else cell(dict_desc[[col]])
  } else "UNDOCUMENTED (not in dictionary)"
  tibble(variable = col, type = type, missing = sprintf("%s (%s)", pct(miss), fmt(miss)),
         distinct = fmt(dist), numeric = num, top = top, definition = def)
}) |> bind_rows()

# ---- 2. Problems ------------------------------------------------------------
problems <- list()
add_problem <- function(category, problem, count, rows, cols, note = "") {
  ex <- if (count > 0) head(rows, 3) else integer(0)
  problems[[length(problems) + 1]] <<- list(category = category, problem = problem,
                                            count = count, ex_rows = ex, cols = cols, note = note)
}

price_num <- parse_number(txt$price)
scraped   <- as.Date(substr(txt$last_scraped, 1, 10))

# 2a. Duplicated identifiers
dup_id <- which(duplicated(txt$id) | duplicated(txt$id, fromLast = TRUE))
add_problem("Duplicated identifiers", "`id` appears more than once", length(dup_id), dup_id,
            c("id", "last_scraped"))
kate_cols <- c("property_type", "room_type", "bedrooms", "beds", "amenities", "price")
key <- do.call(paste, c(txt[kate_cols], sep = "\u001f"))
dup_key <- which(duplicated(key) | duplicated(key, fromLast = TRUE))
# Example rows: the largest matching group that has a price, so the match is visible
grp <- table(key[dup_key][!is_blank(txt$price[dup_key])])
best <- names(grp)[which.max(grp)]
dup_key <- c(which(key == best), setdiff(dup_key, which(key == best)))
add_problem("Duplicated identifiers",
            "Different `id`s with identical property_type, room_type, bedrooms, beds, amenities and price",
            length(dup_key), dup_key, c("id", kate_cols[-5], "neighbourhood_cleansed"),
            sprintf("These columns describe a listing; they are not a unique key. Matches may be separate units in the same building or repeat listings. %s of the %s rows have no price. The example rows below all match each other (their amenities lists are identical too).",
                    fmt(sum(is_blank(txt$price[dup_key]))), fmt(length(dup_key))))
add_problem("Impossible or implausible values", "`amenities` list is empty (`[]`)",
            sum(txt$amenities == "[]"), which(txt$amenities == "[]"),
            c("id", "room_type", "accommodates", "amenities"))

# 2b. Impossible or implausible values
add_problem("Impossible or implausible values", "`price` is 0 or below",
            sum(price_num <= 0, na.rm = TRUE), which(price_num <= 0),
            c("id", "room_type", "accommodates", "price"))
hi <- which(price_num > 10000); hi <- hi[order(-price_num[hi])]
add_problem("Impossible or implausible values", "`price` above 10,000 per night (threshold proposed for you to judge)",
            length(hi), hi, c("id", "room_type", "accommodates", "bedrooms", "price"))
add_problem("Impossible or implausible values", "`accommodates` is 0",
            sum(raw$accommodates == 0, na.rm = TRUE), which(raw$accommodates == 0),
            c("id", "room_type", "accommodates", "bedrooms", "beds"))
bb <- which(raw$bedrooms > raw$accommodates)
add_problem("Impossible or implausible values", "More bedrooms than guests (`bedrooms` > `accommodates`)",
            length(bb), bb, c("id", "room_type", "accommodates", "bedrooms", "beds"))
add_problem("Impossible or implausible values", "`beds` is 0",
            sum(raw$beds == 0, na.rm = TRUE), which(raw$beds == 0),
            c("id", "room_type", "accommodates", "bedrooms", "beds"))
mn <- which(raw$minimum_nights > 365); mn <- mn[order(-raw$minimum_nights[mn])]
add_problem("Impossible or implausible values", "`minimum_nights` above 365 (more than a year)",
            length(mn), mn, c("id", "room_type", "minimum_nights", "maximum_nights"))
mx <- which(raw$minimum_nights > raw$maximum_nights)
add_problem("Impossible or implausible values", "`minimum_nights` greater than `maximum_nights`",
            length(mx), mx, c("id", "minimum_nights", "maximum_nights"))
rs <- names(raw)[startsWith(names(raw), "review_scores_")]
bad_rs <- which(Reduce(`|`, lapply(rs, function(c) !is.na(raw[[c]]) & (raw[[c]] < 0 | raw[[c]] > 5))))
add_problem("Impossible or implausible values", "A `review_scores_*` value outside 0 to 5",
            length(bad_rs), bad_rs, c("id", rs[1:3]))
rz <- which(raw$review_scores_rating == 0)
add_problem("Impossible or implausible values", "`review_scores_rating` is exactly 0 (lowest possible)",
            length(rz), rz, c("id", "number_of_reviews", "review_scores_rating"))
av <- c("availability_30", "availability_60", "availability_90", "availability_365")
lim <- c(30, 60, 90, 365)
bad_av <- which(Reduce(`|`, Map(function(c, l) !is.na(raw[[c]]) & (raw[[c]] < 0 | raw[[c]] > l), av, lim)))
add_problem("Impossible or implausible values", "An availability count outside its window (e.g. `availability_30` above 30)",
            length(bad_av), bad_av, c("id", av))
rv <- which(raw$number_of_reviews_ltm > raw$number_of_reviews)
add_problem("Impossible or implausible values", "More reviews in the last 12 months than in total",
            length(rv), rv, c("id", "number_of_reviews", "number_of_reviews_ltm"))
bathnum <- ifelse(str_detect(tolower(txt$bathrooms_text), "half-bath"), 0.5,
                  suppressWarnings(parse_number(txt$bathrooms_text)))
bz <- which(bathnum > 10); bz <- bz[order(-bathnum[bz])]
add_problem("Impossible or implausible values", "More than 10 bathrooms in `bathrooms_text`",
            length(bz), bz, c("id", "room_type", "accommodates", "bedrooms", "bathrooms_text"))

# 2c. Categories spelled more than one way
norm <- function(x) {
  x <- iconv(x, to = "ASCII//TRANSLIT")
  x <- tolower(x)
  str_replace_all(x, "[^a-z0-9]", "")
}
cat_cols <- names(raw)[sapply(names(raw), function(c) {
  !is.numeric(raw[[c]]) && !c %in% private_cols &&
    n_distinct(txt[[c]]) <= 500 && !c %in% c("amenities")
})]
n_cat_found <- 0
for (c in cat_cols) {
  vals <- unique(txt[[c]][!is_blank(txt[[c]])])
  groups <- split(vals, norm(vals))
  multi <- groups[sapply(groups, length) > 1]
  if (length(multi) > 0) {
    n_cat_found <- n_cat_found + 1
    spell <- unlist(multi)
    rows  <- which(txt[[c]] %in% spell)
    rows  <- rows[!duplicated(txt[[c]][rows])]
    add_problem("Categories spelled more than one way",
                sprintf("`%s`: %s", c, paste(sapply(multi, function(g) paste0("\"", g, "\"", collapse = " vs ")), collapse = "; ")),
                sum(txt[[c]] %in% spell), rows, c("id", c))
  }
}
if (n_cat_found == 0) {
  add_problem("Categories spelled more than one way",
              sprintf("Checked %d category columns (ignoring capitals, accents, spaces and punctuation): no value spelled more than one way. Columns checked: %s",
                      length(cat_cols), paste0("`", cat_cols, "`", collapse = ", ")),
              0, integer(0), "id")
}
# Amenities: the same amenity written more than one way across listings
am <- str_match_all(txt$amenities, '"((?:[^"\\\\]|\\\\.)*)"')
am_items <- unlist(lapply(am, function(m) m[, 2]))
am_tab <- table(am_items)
am_groups <- split(names(am_tab), norm(names(am_tab)))
am_multi <- am_groups[sapply(am_groups, length) > 1]
if (length(am_multi) > 0) {
  # Within each group, the most common spelling is treated as the main one;
  # the others are the variant spellings.
  variants <- unlist(lapply(am_multi, function(g) setdiff(g, g[which.max(am_tab[g])])))
  has_variant <- vapply(am, function(m) any(m[, 2] %in% variants), logical(1))
  top_multi <- head(am_multi[order(-sapply(am_multi, function(g) sum(am_tab[g])))], 4)
  ex_rows <- head(which(has_variant), 3)
  ex_variant <- vapply(ex_rows, function(r) { m <- am[[r]][, 2]; paste(m[m %in% variants], collapse = "; ") }, character(1))
  add_problem("Categories spelled more than one way",
              sprintf("`amenities`: %s of %s distinct amenity names are variant spellings of another (different capitals, spaces or stray symbols), e.g. %s",
                      fmt(length(variants)), fmt(length(am_tab)),
                      paste(sapply(top_multi, function(g) paste0("\"", head(g[order(-am_tab[g])], 3), "\"", collapse = " vs ")), collapse = "; ")),
              sum(has_variant), ex_rows, c("id", "amenities"),
              "Count is the number of listings that use at least one variant spelling. This matters for counting amenities.")
  problems[[length(problems)]]$extra <- c(`variant spelling in this listing` = list(ex_variant))
}

# 2d. Dates outside the stated period
# Publisher's release date is 16 Sep 2026 (landing page); file scrape dates run 17 to 24 Sep 2026.
before_release <- which(scraped < as.Date("2026-09-16") | scraped > as.Date("2026-09-30"))
add_problem("Dates outside the stated period", "`last_scraped` outside September 2026 (16 to 30 Sep)",
            length(before_release), before_release, c("id", "last_scraped"))
after_release <- which(scraped > as.Date("2026-09-16"))
add_problem("Dates outside the stated period",
            "`last_scraped` later than the release date shown by the publisher (16 Sep 2026)",
            length(after_release), after_release, c("id", "last_scraped", "calendar_last_scraped"),
            "Every scrape date falls 1 to 8 days after the date on the landing page.")
for (dc in c("host_since", "first_review", "last_review")) {
  dv <- as.Date(raw[[dc]])
  fut <- which(dv > scraped)
  add_problem("Dates outside the stated period", sprintf("`%s` later than the listing's own `last_scraped`", dc),
              length(fut), fut, c("id", "last_scraped", dc))
}
fr <- which(as.Date(raw$first_review) > as.Date(raw$last_review))
add_problem("Dates outside the stated period", "`first_review` later than `last_review`",
            length(fr), fr, c("id", "first_review", "last_review"))

# 2e. Columns stored as the wrong type
add_problem("Columns stored as the wrong type", "`price` is text with a \"$\" sign and commas (should be a number)",
            sum(!is_blank(txt$price)), which(!is_blank(txt$price)), c("id", "price"),
            "The dictionary says the $ sign is \"a technical artifact of the export\"; the price is in local currency.")
empty_cols <- names(txt)[sapply(txt, function(v) all(is_blank(v)))]
add_problem("Columns stored as the wrong type",
            sprintf("%d columns are completely empty in every row: %s", length(empty_cols),
                    paste0("`", empty_cols, "`", collapse = ", ")),
            length(empty_cols), 1:3, c("id", head(empty_cols, 4)),
            "Count is the number of columns. readr reads an all-empty column as \"logical\".")
tf_cols <- names(txt)[sapply(txt, function(v) { u <- unique(v[!is_blank(v)]); length(u) > 0 && all(u %in% c("t", "f")) })]
tf_rows <- which(!is_blank(txt[[tf_cols[1]]]))
add_problem("Columns stored as the wrong type",
            sprintf("%d yes/no columns stored as the letters \"t\"/\"f\": %s", length(tf_cols), paste0("`", tf_cols, "`", collapse = ", ")),
            length(tf_cols), tf_rows, c("id", head(tf_cols, 3)), "Count is the number of columns.")
add_problem("Columns stored as the wrong type", "`amenities` is one text field holding a list (count of amenities must be derived)",
            sum(!is_blank(txt$amenities)), which(!is_blank(txt$amenities)), c("id", "amenities"))
add_problem("Columns stored as the wrong type", "`bathrooms_text` holds the number of bathrooms as words (e.g. \"1.5 baths\")",
            sum(!is_blank(txt$bathrooms_text)), which(!is_blank(txt$bathrooms_text)), c("id", "bathrooms", "bathrooms_text"),
            sprintf("The numeric `bathrooms` column is %s empty.", pct(sum(is_blank(txt$bathrooms)))))

# 2f. Columns the data dictionary does not explain
not_listed <- setdiff(names(raw), dict$field)
add_problem("Columns the dictionary does not explain",
            sprintf("%d columns are not in dictionary sheet \"%s\": %s", length(not_listed), dictionary_sheet,
                    paste0("`", not_listed, "`", collapse = ", ")),
            length(not_listed), 1:3, c("id", setdiff(head(not_listed[!not_listed %in% private_cols], 3), character(0))),
            "Count is the number of columns.")
no_desc <- intersect(names(raw), dict$field[is.na(dict$description) | dict$description == ""])
add_problem("Columns the dictionary does not explain",
            sprintf("%d columns are listed with no description: %s", length(no_desc),
                    paste0("`", no_desc, "`", collapse = ", ")),
            length(no_desc), 1:3, c("id", head(no_desc[!no_desc %in% private_cols], 3)),
            "Count is the number of columns.")

# ---- 3. Write the report ----------------------------------------------------
example_table <- function(p) {
  if (p$count == 0 || length(p$ex_rows) == 0) return("_No rows to show._")
  cols <- setdiff(p$cols, private_cols)
  ex   <- txt[p$ex_rows, cols, drop = FALSE]
  if (!is.null(p$extra)) {
    for (nm in names(p$extra)) ex[[nm]] <- p$extra[[nm]]
    cols <- names(ex)
  }
  c(paste0("| row | ", paste(cols, collapse = " | "), " |"),
    paste0("|---|", paste(rep("---", length(cols)), collapse = "|"), "|"),
    sapply(seq_len(nrow(ex)), function(i)
      paste0("| ", fmt(p$ex_rows[i] + 1), " | ", paste(cell(unlist(ex[i, ])), collapse = " | "), " |")))
}

summary_rows <- sapply(seq_along(problems), function(i) {
  p <- problems[[i]]
  sprintf("| %d | %s | %s | %s |", i, p$category, cell2 <- str_replace_all(p$problem, "\\|", "/"),
          fmt(p$count))
})

detail <- unlist(lapply(seq_along(problems), function(i) {
  p <- problems[[i]]
  c(sprintf("### %d. %s", i, str_replace_all(p$problem, "\\|", "/")), "",
    sprintf("**Category:** %s. **Count:** %s.%s", p$category, fmt(p$count),
            if (p$note != "") paste0(" ", p$note) else ""), "",
    example_table(p), "")
}))

report <- c(
  "# Data Audit (raw data before cleaning)",
  "",
  "_Written by `scripts/02_audit_data.R`. Read-only: nothing was fixed, dropped or saved as a new data file. Re-run the script to rebuild this file._",
  "",
  sprintf("**File:** `%s`, %s rows × %d columns. **Definitions from:** data dictionary sheet \"%s\". **One row:** one listing (`id`).",
          data_file, fmt(n), ncol(raw), dictionary_sheet),
  "",
  "\"Missing\" counts empty cells. \"Row\" in the examples is the line number in the file, counting the header as line 1. Values of personal or identifying columns (host details, listing names and descriptions, URLs, licence numbers, coordinates) are not written here.",
  "",
  "## Problems found",
  "",
  "| # | Category | Problem | Count |",
  "|---|---|---|---|",
  summary_rows,
  "",
  "Thresholds such as \"above 10,000 per night\" or \"more than 10 bathrooms\" are proposals for you to judge, not rules from the publisher.",
  "",
  "## Column profile",
  "",
  "| Variable | Type as read | % missing (count) | Distinct values | Numeric: min / median / mean / max | Most common values (count) | Dictionary definition |",
  "|---|---|---|---|---|---|---|",
  sprintf("| `%s` | %s | %s | %s | %s | %s | %s |", profile$variable, profile$type, profile$missing,
          profile$distinct, profile$numeric, profile$top, profile$definition),
  "",
  "## Problem details with example rows",
  "",
  detail
)
writeLines(report, audit_path, useBytes = TRUE)

# ---- Console summary --------------------------------------------------------
cat("Audit written to", audit_path, "\n")
cat("Rows:", fmt(n), "| Columns:", ncol(raw), "| Problems listed:", length(problems), "\n\n")
for (i in seq_along(problems)) cat(sprintf("%2d. [%s] %s -> %s\n", i, problems[[i]]$category,
                                           substr(problems[[i]]$problem, 1, 110), fmt(problems[[i]]$count)))
