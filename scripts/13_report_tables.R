# =============================================================================
# 13_report_tables.R: every number and table the LaTeX report quotes
# =============================================================================
# Reads only saved results (output/tables/*.csv, documentation/codebook.md,
# documentation/wrangling_log.md, documentation/data_provenance.md) and the
# processed data. Changes no data. Writes, into report/static/generated/:
#   numbers.tex        one LaTeX command per number the text quotes, e.g.
#                      \PriceMedian prints 218.00. No number in the report text is
#                      typed by hand.
#   tables/*.tex       the report's tables, as plain LaTeX (booktabs) code.
# Re-run after any change to the data or the models (run_all.R does this).

suppressPackageStartupMessages({ library(dplyr); library(readr); library(stringr) })

out_dir <- "report/static/generated"
dir.create(file.path(out_dir, "tables"), recursive = TRUE, showWarnings = FALSE)
rd <- function(f) read_csv(file.path("output/tables", f), show_col_types = FALSE)
x  <- readRDS("data/processed/listings_clean.rds")

# ---- helpers -------------------------------------------------------------------
# Format numbers: thousands separator, fixed decimals, real minus sign
num <- function(v, d = 2) {
  s <- formatC(abs(v), format = "f", digits = d, big.mark = ",")
  ifelse(v < 0, paste0("\\textminus{}", s), s)
}
int <- function(v) formatC(v, format = "d", big.mark = ",")
# Make text safe for LaTeX
esc <- function(s) {
  s <- as.character(s)
  s <- gsub("\\\\", "\\\\textbackslash{}", s)
  s <- gsub("([&%$#_{}])", "\\\\\\1", s)
  s <- gsub("~", "\\\\textasciitilde{}", s)
  s <- gsub("\\^", "\\\\textasciicircum{}", s)
  s <- gsub("\u20ac", "\\\\euro{}", s)
  s <- gsub("\u00d7", "$\\\\times$", s)
  s <- gsub("\u2013", "--", s); s <- gsub("\u2014", "---", s)
  s <- gsub("\u2212", "\\\\textminus{}", s)
  s <- gsub("[\u201c\u201d]", "\"", s); s <- gsub("[\u2018\u2019]", "'", s)
  s <- gsub("\u2265", "$\\\\geq$", s); s <- gsub("\u2264", "$\\\\leq$", s)
  s <- gsub("\u00b2", "$^2$", s); s <- gsub("\u2026", "\\\\ldots{}", s)
  s <- gsub("`", "", s)
  s
}

macros <- character()
m <- function(name, value) {
  stopifnot(grepl("^[A-Za-z]+$", name), length(value) == 1, !is.na(value))
  macros[[name]] <<- sprintf("\\newcommand{\\%s}{%s}", name, value)
}
get_val <- function(tab, measure_col, value_col, pattern) {
  hit <- tab[[measure_col]] == pattern
  if (!any(hit)) hit <- str_detect(tab[[measure_col]], fixed(pattern))
  v <- tab[[value_col]][hit]
  stopifnot(length(v) == 1)
  v
}

# =============================================================================
# 1. Numbers
# =============================================================================
# ---- Data and cleaning ------------------------------------------------------------
prov <- paste(readLines("documentation/data_provenance.md", encoding = "UTF-8"), collapse = " ")
raw_dims <- str_match(prov, "([0-9,]+) rows \u00d7 ([0-9]+) columns as downloaded")
m("NRaw", raw_dims[2]); m("NColsRaw", raw_dims[3])
wl <- readLines("documentation/wrangling_log.md", encoding = "UTF-8")
wl <- wl[str_detect(wl, "^\\| [0-9]|^\\| save")]
wl_tab <- tibble(step = str_trim(str_split_i(wl, "\\|", 2)), what = str_trim(str_split_i(wl, "\\|", 3)),
                 why = str_trim(str_split_i(wl, "\\|", 4)), before = str_trim(str_split_i(wl, "\\|", 5)),
                 after = str_trim(str_split_i(wl, "\\|", 6)), script = str_trim(str_split_i(wl, "\\|", 7)))
rows_n <- function(s) as.numeric(gsub(",", "", s))
step_drop <- function(st) rows_n(wl_tab$before[wl_tab$step == st]) - rows_n(wl_tab$after[wl_tab$step == st])
m("NNoPrice", int(step_drop("4"))); m("NAfterPrice", wl_tab$after[wl_tab$step == "4"])
m("NOverTenK", int(step_drop("5"))); m("NMaxNightsDrop", int(step_drop("21")))
m("NProcessed", int(nrow(x))); m("NColsProcessed", int(ncol(x)))
m("NRated", int(sum(!is.na(x$review_scores_rating)))); m("NUnrated", int(sum(is.na(x$review_scores_rating))))
m("NNeighbourhoods", int(nlevels(x$neighbourhood_cleansed)))
m("NYes", int(sum(x$above_similar_median == 1))); m("NNo", int(sum(x$above_similar_median == 0)))
m("NSimilarGroups", int(nrow(distinct(x, accommodates, neighbourhood_cleansed, room_type))))
m("NEntireHome", int(sum(x$room_type == "Entire home/apt")))
m("ShareEntireHome", num(100 * mean(x$room_type == "Entire home/apt"), 1))

# ---- Q1 price ---------------------------------------------------------------------
q1 <- rd("q01_price_summary.csv")
q1v <- function(p) get_val(q1, "Measure", "Nightly price (price)", p)
m("PriceMean", num(q1v("Mean"))); m("PriceMedian", num(q1v("Median")))
m("PriceQone", num(q1v("25th percentile"))); m("PriceQthree", num(q1v("75th percentile")))
m("PriceMin", num(q1v("Minimum"))); m("PriceMax", num(q1v("Maximum")))
m("PriceMeanMinusMedian", num(q1v("Mean minus median")))

# ---- Q2 beds ----------------------------------------------------------------------
q2 <- rd("q02_price_by_beds.csv"); names(q2)[1:4] <- c("beds", "n", "share", "mean")
for (b in 1:5) m(paste0("BedsMean", c("One", "Two", "Three", "Four", "Five")[b]), num(q2$mean[q2$beds == b]))
m("BedsShareOne", num(q2$share[q2$beds == 1])); m("BedsShareTwo", num(q2$share[q2$beds == 2]))
m("BedsShareOneTwo", num(sum(q2$share[q2$beds %in% 1:2]), 1))
q2r <- rd("q02_regression_beds.csv")
m("BedsSlope", num(q2r$`Estimate (euros)`[2])); m("BedsRsq", num(q2r$`R squared`[1], 4)); m("BedsN", int(q2r$`Listings used (count)`[1]))

# ---- Q3 bathrooms -----------------------------------------------------------------
q3s <- rd("q03_price_by_bathroom_shared.csv"); names(q3s)[1:4] <- c("shared", "n", "share", "mean")
m("BathPrivateShare", num(q3s$share[q3s$shared == "FALSE"])); m("BathPrivateN", int(q3s$n[q3s$shared == "FALSE"]))
m("BathSharedN", int(q3s$n[q3s$shared == "TRUE"]))
m("BathPrivateMean", num(q3s$mean[q3s$shared == "FALSE"])); m("BathSharedMean", num(q3s$mean[q3s$shared == "TRUE"]))
q3b <- rd("q03_price_by_bathrooms.csv"); names(q3b)[1:4] <- c("baths", "n", "share", "mean")
m("BathMeanOne", num(q3b$mean[q3b$baths == 1])); m("BathMeanTwo", num(q3b$mean[q3b$baths == 2])); m("BathMeanThree", num(q3b$mean[q3b$baths == 3]))
q3r <- rd("q03_regression_bathrooms.csv")
m("BathSlope", num(q3r$`Estimate (euros)`[2])); m("BathRsq", num(q3r$`R squared`[1], 4)); m("BathN", int(q3r$`Listings used (count)`[1]))
m("SharedGapAlone", num(abs(q3r$`Estimate (euros)`[4])))

# ---- Q4 guests --------------------------------------------------------------------
q4 <- rd("q04_price_by_guests.csv"); names(q4)[1:4] <- c("g", "n", "share", "mean")
for (g in c(1, 2, 4, 6, 11, 16)) m(paste0("GuestMean", c("One", "Two", "x", "Four", "x", "Six", rep("x", 4), "Eleven", rep("x", 4), "Sixteen")[g]), num(q4$mean[q4$g == g]))
m("GuestShareTwo", num(q4$share[q4$g == 2]))
q4r <- rd("q04_regression_guests.csv")
m("GuestSlope", num(q4r$`Estimate (euros)`[2])); m("GuestRsq", num(q4r$`R squared`[1], 4))
q4f <- rd("q04_figure_data.csv")
med4 <- function(rt, g) q4f$`Median nightly price (euros)`[q4f$`Room type` == rt & q4f$`Maximum number of guests` == g]
m("MedEntireTwo", num(med4("Entire home/apt", 2))); m("MedPrivateTwo", num(med4("Private room", 2)))
m("MedEntireFour", num(med4("Entire home/apt", 4))); m("MedPrivateFour", num(med4("Private room", 4)))
m("MedEntireSix", num(med4("Entire home/apt", 6))); m("MedPrivateSix", num(med4("Private room", 6)))
m("FigTwoShown", int(sum(q4f$`Listings (count)`[q4f$`Shown in figure (30 or more listings)`])))

# ---- Q5 amenities -----------------------------------------------------------------
q5r <- rd("q05_regression_amenities.csv")
m("AmenSlope", num(q5r$`Estimate (euros)`[2])); m("AmenRsq", num(q5r$`R squared`[1], 3)); m("AmenN", int(q5r$`Listings used (count)`[1]))
m("AmenMedian", int(median(x$amenity_count, na.rm = TRUE))); m("AmenMax", int(max(x$amenity_count, na.rm = TRUE)))

# ---- Q6 rating --------------------------------------------------------------------
q6 <- rd("q06_figure_data.csv")
mp <- q6$`Mean nightly price (euros)`
m("RatingMeanA", num(mp[1])); m("RatingMeanB", num(mp[2])); m("RatingMeanC", num(mp[3]))
m("RatingMeanD", num(mp[4])); m("RatingMeanE", num(mp[5])); m("RatingNE", int(q6$`Listings (count)`[5]))
m("RatingLowMin", num(min(mp[1:3]), 0)); m("RatingLowMax", num(max(mp[1:3]), 0))
q6r <- rd("q06_regression_rating.csv")
m("RatingSlope", num(q6r$`Estimate (euros)`[2])); m("RatingRsq", num(q6r$`R squared`[1], 4))
unrated_mean <- mean(x$price[is.na(x$review_scores_rating)]); m("UnratedMean", num(unrated_mean))

# ---- Q7 neighbourhood -------------------------------------------------------------
q7 <- rd("q07_price_by_neighbourhood.csv"); names(q7)[1:5] <- c("nb", "n", "share", "mean", "median")
nbv <- function(nb, col) q7[[col]][q7$nb == nb]
m("ElyseeMean", num(nbv("\u00c9lys\u00e9e", "mean"))); m("ElyseeMedian", num(nbv("\u00c9lys\u00e9e", "median"))); m("ElyseeN", int(nbv("\u00c9lys\u00e9e", "n")))
m("MenilMean", num(nbv("M\u00e9nilmontant", "mean"))); m("MenilMedian", num(nbv("M\u00e9nilmontant", "median")))
m("MenilN", int(nbv("M\u00e9nilmontant", "n"))); m("MenilShare", num(nbv("M\u00e9nilmontant", "share")))
m("LouvreMedian", num(nbv("Louvre", "median"))); m("PassyMean", num(nbv("Passy", "mean")))
m("ButtesMontmartreN", int(nbv("Buttes-Montmartre", "n"))); m("ButtesMontmartreMean", num(nbv("Buttes-Montmartre", "mean")))
q7r <- rd("q07_regression_neighbourhood.csv"); m("NbhdRsq", num(q7r$`R squared`[1], 4))

# ---- Q8, Q10 full descriptive model ---------------------------------------------------
q8 <- rd("q08_regression_all_features.csv")
q8v <- function(p) q8$`Estimate (euros)`[str_detect(q8$Term, fixed(p))][1]
m("FullN", int(q8$`Listings used (count)`[1])); m("FullLeftOut", int(q8$`Listings left out for missing values (count)`[1]))
m("FullRsq", num(q8$`R squared`[1], 4)); m("FullRsqPct", num(100 * q8$`R squared`[1], 0))
m("FullIntercept", num(q8v("Intercept"))); m("FullBedrooms", num(q8v("bedrooms"))); m("FullBeds", num(q8v("(beds)")))
m("FullBathrooms", num(q8v("(bathrooms)"))); m("FullShared", num(abs(q8v("Bathroom is shared")))); m("FullGuests", num(q8v("accommodates")))
m("FullAmen", num(q8v("amenity_count"))); m("FullRating", num(q8v("review_scores_rating")))
q9 <- rd("q09_slopes_alone_vs_full.csv")
m("BedroomsSlope", num(q9$`Slope alone (euros)`[str_detect(q9$Feature, "bedrooms")]))
q10 <- rd("q10_r_squared_alone_vs_full.csv")
r10 <- function(p) num(100 * q10$`R squared`[str_detect(q10$Model, fixed(p))], 1)
m("PctGuests", r10("~ accommodates")); m("PctBath", r10("~ bathrooms")); m("PctBedrooms", r10("~ bedrooms"))
m("PctBeds", r10("~ beds")); m("PctNbhd", r10("~ neighbourhood")); m("PctAmen", r10("~ amenity_count"))
m("PctShared", r10("~ bathroom_shared")); m("PctRating", r10("~ review_scores_rating"))

# ---- Q11 -----------------------------------------------------------------------------
q11 <- rd("q11_neighbourhood_alone_vs_full.csv"); names(q11)[c(1, 3, 5)] <- c("nb", "alone", "full")
q11v <- function(nb, col) q11[[col]][q11$nb == nb]
m("ElyseeGapAlone", num(q11v("\u00c9lys\u00e9e", "alone"))); m("ElyseeGapFull", num(q11v("\u00c9lys\u00e9e", "full")))
m("PassyGapAlone", num(q11v("Passy", "alone"))); m("PassyGapFull", num(q11v("Passy", "full")))
m("LouvreGapFull", num(q11v("Louvre", "full"))); m("MenilGapAlone", num(abs(q11v("M\u00e9nilmontant", "alone"))))
m("MenilGapFull", num(abs(q11v("M\u00e9nilmontant", "full"))))

# ---- Correlations ------------------------------------------------------------------
cp <- rd("correlation_pairs_0.2_or_more.csv")
cr <- function(a, b) cp$Correlation[cp$`Variable 1` == a & str_detect(cp$`Variable 2`, fixed(b))]
m("CorrPriceGuests", num(cr("Nightly price", "Maximum number of guests"), 3))
m("CorrPriceBath", num(cr("Nightly price", "Number of bathrooms"), 3))
m("CorrPriceBedrooms", num(cr("Nightly price", "Number of bedrooms"), 3))
m("CorrPriceAvail", num(cr("Nightly price", "Days available"), 3))
m("CorrGuestsBeds", num(cr("Maximum number of guests", "Number of beds"), 3))
cru <- rd("correlation_matrix_rows_used.csv"); m("CorrMinRows", int(min(as.matrix(cru[, -1]), na.rm = TRUE)))
m("CorrTargetAvail", num(cr("Days available in the next 30 days", "Costs more"), 3))

# ---- Price model (Part 8) ------------------------------------------------------------
pf <- rd("model_price_fit.csv"); pfv <- function(p) get_val(pf, "Measure", "Value", p)
pe <- rd("model_price_estimates.csv"); pev <- function(p) pe$`Estimate (euros)`[pe$`Model term` == p]
m("PmN", int(as.numeric(pfv("Rows used")))); m("PmLeftOut", int(as.numeric(pfv("Rows left out"))))
m("PmLeftBath", int(as.numeric(pfv("bathrooms is missing")))); m("PmLeftBed", int(as.numeric(pfv("bedrooms is missing"))))
m("PmRsq", num(as.numeric(pfv("R squared")), 4)); m("PmRsqPct", num(100 * as.numeric(pfv("R squared")), 0))
m("PmAdjRsq", num(as.numeric(pfv("Adjusted R squared")), 4)); m("PmRMSE", num(as.numeric(pfv("Root mean squared error"))))
m("PmNegN", int(as.numeric(pfv("Predictions below 0")))); m("PmMinPred", num(as.numeric(pfv("Lowest prediction"))))
m("PmMaxPred", num(as.numeric(pfv("Highest prediction"))))
m("PmIntercept", num(pev("(Intercept)"))); m("PmGuests", num(pev("accommodates"))); m("PmBath", num(pev("bathrooms")))
m("PmBed", num(pev("bedrooms"))); m("PmAvail", num(pev("availability_30")))
m("PmHotel", num(pev("room_typeHotel room"))); m("PmPrivate", num(pev("room_typePrivate room"))); m("PmShared", num(pev("room_typeShared room")))
m("PmElysee", num(pev("neighbourhood_cleansed\u00c9lys\u00e9e"))); m("PmButtesChaumont", num(pev("neighbourhood_cleansedButtes-Chaumont")))

# ---- Yes/no model (Part 8) -----------------------------------------------------------
yf <- rd("model_yes_fit.csv"); yfv <- function(p) as.numeric(get_val(yf, "Measure", "Value", p))
ye <- rd("model_yes_estimates.csv"); yev <- function(p) ye$`Estimate (change in probability)`[ye$`Model term` == p]
m("YmN", int(yfv("Rows used"))); m("YmLeftOut", int(yfv("Rows left out")))
m("YmRsq", num(yfv("R squared"), 4)); m("YmMinP", num(yfv("Smallest predicted"), 3)); m("YmMaxP", num(yfv("Largest predicted"), 3))
m("YmBelowN", int(yfv("Predictions below 0 (count)"))); m("YmBelowPct", num(yfv("Predictions below 0 (share"), 2))
m("YmAboveN", int(yfv("Predictions above 1 (count)"))); m("YmAbovePct", num(yfv("Predictions above 1 (share"), 2))
m("YmOutsideN", int(yfv("Predictions below 0 (count)") + yfv("Predictions above 1 (count)")))
m("YmCorrect", num(yfv("Share classified correctly"), 2)); m("YmBaseline", num(yfv("always guessing"), 2))
m("YmShareYes", num(yfv("Share of yes rows"), 2)); m("YmMeanPred", num(yfv("Average predicted"), 2))
m("YmIntercept", num(yev("(Intercept)"), 5)); m("YmAvail", num(yev("availability_30"), 5))
m("YmMinNights", num(yev("minimum_nights"), 5)); m("YmShared", num(yev("bathroom_sharedTRUE"), 5))
m("YmRating", num(yev("review_scores_rating"), 5)); m("YmAmen", num(yev("amenity_count"), 5)); m("YmBath", num(yev("bathrooms"), 5))
m("YmAvailPP", num(100 * yev("availability_30"), 1)); m("YmSharedPP", num(abs(100 * yev("bathroom_sharedTRUE")), 1))
m("YmRatingPP", num(100 * yev("review_scores_rating"), 1)); m("YmMinNightsPP", num(abs(100 * yev("minimum_nights")), 2))
m("YmAmenPP", num(100 * yev("amenity_count"), 2)); m("YmBathPP", num(100 * yev("bathrooms"), 1))
cf <- rd("model_yes_confusion.csv")
m("CfNN", int(cf$`No (0)`[1])); m("CfNY", int(cf$`Yes (1)`[1])); m("CfYN", int(cf$`No (0)`[2])); m("CfYY", int(cf$`Yes (1)`[2]))

# ---- Scenario cases ----------------------------------------------------------------
cs <- rd("model_case_predictions.csv")
m("CaseBasePrice", num(cs$predicted_price_euros[1])); m("CaseBaseProb", num(cs$predicted_probability_yes[1], 3))
m("CaseAmenOneProb", num(cs$predicted_probability_yes[2], 3)); m("CaseAmenTenProb", num(cs$predicted_probability_yes[3], 3))
m("CaseRealPred", num(cs$predicted_price_euros[4])); m("CaseRealActual", num(cs$actual_price[4]))
m("CaseRealRmse", num(cs$residual_in_rmse[4])); m("CaseRealProb", num(cs$predicted_probability_yes[4], 3))
m("CaseLowRatingProb", num(cs$predicted_probability_yes[5], 3)); m("CaseTopRatingProb", num(cs$predicted_probability_yes[6], 3))
m("CaseBaseAmen", int(cs$amenity_count[1])); m("CaseBaseRating", num(cs$review_scores_rating[1]))

writeLines(c("% Written by scripts/13_report_tables.R. Do not edit by hand; re-run the script.",
             unname(macros)), file.path(out_dir, "numbers.tex"), useBytes = FALSE)
cat(sprintf("Wrote %d numbers to %s/numbers.tex\n", length(macros), out_dir))

# =============================================================================
# 2. Tables
# =============================================================================
tb <- function(...) { l <- list(...); names(l) <- paste0("c", seq_along(l)); as.data.frame(l, stringsAsFactors = FALSE) }
write_tab <- function(name, body, spec, header, caption = NULL, label = NULL, long = FALSE, size = "\\small") {
  rows <- apply(body, 1, function(r) paste0(paste(r, collapse = " & "), " \\\\"))
  if (long) {
    tex <- c(size, sprintf("\\begin{longtable}{%s}", spec),
             if (!is.null(caption)) sprintf("\\caption{%s}\\label{%s}\\\\", caption, label),
             "\\toprule", paste0(paste(header, collapse = " & "), " \\\\"), "\\midrule", "\\endfirsthead",
             "\\toprule", paste0(paste(header, collapse = " & "), " \\\\"), "\\midrule", "\\endhead",
             "\\bottomrule", "\\endlastfoot", rows, "\\end{longtable}", "\\normalsize")
  } else {
    tex <- c(sprintf("\\begin{tabular}{%s}", spec), "\\toprule", paste0(paste(header, collapse = " & "), " \\\\"),
             "\\midrule", rows, "\\bottomrule", "\\end{tabular}")
  }
  writeLines(c("% Written by scripts/13_report_tables.R. Do not edit by hand.", tex),
             file.path(out_dir, "tables", paste0(name, ".tex")), useBytes = FALSE)
}

# ---- Codebook (parsed once; used by Table 1 and Appendix A) ---------------------------
cb <- readLines("documentation/codebook.md", encoding = "UTF-8")
cb <- cb[str_detect(cb, "^\\| `")]
cbf <- function(i) str_trim(str_split_i(cb, " \\| ", i))
codebook <- tibble(variable = str_remove_all(str_remove(cbf(1), "^\\| "), "`"), label = cbf(2), definition = cbf(3),
                   type = cbf(4), units = cbf(5), observed = cbf(7), missing = cbf(8), transform = cbf(10))

# ---- Table 1: key variables ------------------------------------------------------------
key_vars <- c("price", "accommodates", "bedrooms", "beds", "bathrooms", "bathroom_shared", "amenity_count",
              "review_scores_rating", "neighbourhood_cleansed", "room_type", "availability_30", "minimum_nights",
              "above_similar_median")
k <- codebook |> filter(variable %in% key_vars) |> slice(match(key_vars, variable))
stopifnot(nrow(k) == length(key_vars))
write_tab("tab_key_variables",
          tb(paste0("\\texttt{", esc(k$variable), "}"), esc(k$label), esc(k$units),
                 esc(ifelse(k$variable == "neighbourhood_cleansed", "20 neighbourhoods (Paris arrondissements)", ifelse(k$variable == "room_type", "Entire home/apt, Private room, Hotel room, Shared room", ifelse(k$variable == "above_similar_median", "1 = yes, 0 = no", str_trunc(k$observed, 60))))), esc(str_remove(k$missing, " \\(.*$"))),
          "@{}p{3.3cm}p{3.6cm}p{1.9cm}p{4.2cm}r@{}",
          c("Variable", "Meaning", "Units", "Observed values", "Missing"))

# ---- Table 2: cleaning steps that change rows or create variables -----------------------
keep_steps <- c("1", "3", "4", "5", "6", "7", "11-13", "14", "21", "22")
cl <- wl_tab |> filter(step %in% keep_steps)
short_what <- c("1" = "Kept 18 of the 90 columns; dropped host and personal columns",
                "3" = "Converted price from text (e.g. \"$1,234.00\") to a number in euros",
                "4" = "Dropped listings with no price",
                "5" = "Dropped listings priced above 10,000 euros per night",
                "6" = "Created a numeric bathroom count from the bathroom text",
                "7" = "Created a yes/no flag for a shared bathroom",
                "11-13" = "Created amenity count; 48 empty lists set to missing",
                "14" = "Kept listings with no rating (rating left missing)",
                "21" = "Dropped listings with maximum nights above 1,125",
                "22" = "Created the yes/no target: price above the median of similar listings")
short_why <- c("1" = "Keeps every variable the problem statements need; keeps personal data out",
               "3" = "Price must be a number to compare or model it",
               "4" = "Price is the outcome in every problem statement",
               "5" = "Outside the range a traveller pays; distorted the full regression",
               "6" = "The raw numeric bathroom column is empty",
               "7" = "Whether the bathroom is shared matters to a traveller",
               "11-13" = "The statements use the number of amenities",
               "14" = "Dropping them would lose 17\\% of listings",
               "21" = "Values above 1,125 look like placeholders",
               "22" = "Target for the classification problem")
write_tab("tab_cleaning",
          tb(cl$step, esc(short_what[cl$step]), short_why[cl$step], cl$before, cl$after),
          "@{}lp{5.3cm}p{5.1cm}rr@{}",
          c("Step", "What changed", "Why", "Rows before", "Rows after"))

# ---- Table 3: price model estimates -------------------------------------------------------
pe_show <- pe |> mutate(.first_nb = cumsum(str_detect(Term, "^Neighbourhood: ")) == 1 & str_detect(Term, "^Neighbourhood: "),Term = str_remove(Term, " \\(vs Buttes-Montmartre\\)"),
                        Term = str_replace(Term, "^Neighbourhood: ", "\\\\quad "),
                        Term = str_replace(Term, " \\(vs Entire home/apt\\)", ""),
                        Term = str_replace(Term, "^Room type: ", "Room type: "))
nb_row <- which(pe_show$.first_nb)
pe_show <- bind_rows(pe_show[seq_len(nb_row - 1), ], tibble(Term = "Neighbourhood (compared with Buttes-Montmartre):"), pe_show[nb_row:nrow(pe_show), ])
write_tab("tab_price_model",
          tb(ifelse(str_detect(pe_show$Term, "^\\\\quad"), pe_show$Term, esc(pe_show$Term)),
                 ifelse(is.na(pe_show$`Estimate (euros)`), "", num(pe_show$`Estimate (euros)`)),
                 ifelse(is.na(pe_show$`Standard error`), "", num(pe_show$`Standard error`)),
                 ifelse(is.na(pe_show$`p value`), "", ifelse(pe_show$`p value` < 0.001, "$<$0.001", num(pe_show$`p value`, 3)))),
          "@{}p{8.6cm}rrr@{}", c("Term", "Estimate (\\euro{})", "Std.\\ error", "$p$ value"),
          caption = sprintf("Price model: ordinary linear regression of nightly price (euros) on six predictors (%s listings). Neighbourhood estimates are compared with Buttes-Montmartre; room types with Entire home/apt.", int(as.numeric(pfv("Rows used")))),
          label = "tab:pricemodel", long = TRUE)

# ---- Table 4: yes/no model estimates ---------------------------------------------------------
write_tab("tab_yes_model",
          tb(esc(ye$Term), num(ye$`Estimate (change in probability)`, 5), num(100 * ye$`Estimate (change in probability)`, 2),
                 num(ye$`Standard error`, 5), ifelse(ye$`p value` < 0.001, "$<$0.001", num(ye$`p value`, 3))),
          "@{}p{6.4cm}rrrr@{}", c("Term", "Estimate", "Percentage points", "Std.\\ error", "$p$ value"))

# ---- Table 5: fit of both models -------------------------------------------------------------
write_tab("tab_model_fit",
          tb(c("Rows used (left out for missing values)", "$R^2$", "Root mean squared error",
                   "Share classified correctly (cutoff 0.5)", "Predictions outside 0 to 1"),
                 c(sprintf("%s (%s)", int(as.numeric(pfv("Rows used"))), int(as.numeric(pfv("Rows left out")))),
                   num(as.numeric(pfv("R squared")), 4), paste0("\\euro{}", num(as.numeric(pfv("Root mean squared error")))), "---", "---"),
                 c(sprintf("%s (%s)", int(yfv("Rows used")), int(yfv("Rows left out"))), num(yfv("R squared"), 4), "---",
                   sprintf("%s\\%% (always ``No'': %s\\%%)", num(yfv("Share classified correctly"), 2), num(yfv("always guessing"), 2)),
                   sprintf("%s (%s\\%%)", int(yfv("Predictions below 0 (count)") + yfv("Predictions above 1 (count)")),
                           num(yfv("Predictions below 0 (share") + yfv("Predictions above 1 (share"), 2)))),
          "@{}p{5.6cm}p{3.6cm}p{4.8cm}@{}", c("Measure", "Price model", "Yes/no model"))

# ---- Table 6: classification table -----------------------------------------------------------
write_tab("tab_confusion",
          tb(c("Predicted No (below 0.5)", "Predicted Yes (0.5 or more)", "Total"),
                 c(int(cf$`No (0)`), int(sum(cf$`No (0)`))), c(int(cf$`Yes (1)`), int(sum(cf$`Yes (1)`))),
                 c(int(cf$`No (0)`[1] + cf$`Yes (1)`[1]), int(cf$`No (0)`[2] + cf$`Yes (1)`[2]), int(sum(cf[, 2:3])))),
          "@{}lrrr@{}", c("", "Actual No (0)", "Actual Yes (1)", "Total"))

# ---- Table 7: scenario cases ----------------------------------------------------------------
case_name <- c("Typical listing (base)", "Base with 1 amenity", "Base with 10 amenities",
               "Real listing, Panth\u00e9on", "Base with rating 3.0", "Base with rating 5.0")
stopifnot(nrow(cs) == length(case_name))
write_tab("tab_cases",
          tb(esc(case_name), int(cs$accommodates), num(cs$bathrooms, 0), int(cs$bedrooms), int(cs$availability_30),
                 int(cs$amenity_count), num(cs$review_scores_rating), num(cs$predicted_price_euros),
                 ifelse(is.na(cs$actual_price), "---", num(cs$actual_price)), num(cs$predicted_probability_yes, 3)),
          "@{}p{3.6cm}rrrrrrrrr@{}",
          c("Case", "Guests", "Baths", "Bedr.", "Avail.", "Amen.", "Rating", "Pred.\\ price (\\euro{})", "Actual (\\euro{})", "Pred.\\ prob."))

# ---- Appendix A: codebook ------------------------------------------------------------------
write_tab("tab_codebook",
          tb(paste0("\\texttt{", esc(codebook$variable), "}"), esc(codebook$label), esc(codebook$type),
                 esc(codebook$units), esc(str_remove(codebook$missing, " \\(.*$")), esc(str_trunc(codebook$definition, 150))),
          "@{}p{2.9cm}p{2.6cm}p{1.3cm}p{1.6cm}p{1.0cm}p{4.8cm}@{}",
          c("Variable", "Label", "Type", "Units", "Missing", "Definition (publisher's words)"),
          caption = "Codebook: every variable in the processed data. Definitions are quoted from the Inside Airbnb data dictionary; the full codebook, with observed values and transformations, is in documentation/codebook.md.",
          label = "tab:codebook", long = TRUE, size = "\\footnotesize")

# ---- Appendix B: wrangling log ----------------------------------------------------------------
write_tab("tab_wrangling",
          tb(esc(wl_tab$step), esc(wl_tab$what), esc(wl_tab$why), esc(wl_tab$before), esc(wl_tab$after),
                 esc(str_remove(wl_tab$script, "^scripts/"))),
          "@{}p{0.9cm}p{5.0cm}p{3.8cm}p{1.2cm}p{1.2cm}p{1.6cm}@{}",
          c("Step", "What changed", "Why", "Rows before", "Rows after", "Script"),
          caption = "Wrangling log: every step that changed rows or columns, from documentation/wrangling\\_log.md.",
          label = "tab:wrangling", long = TRUE, size = "\\footnotesize")

cat("Wrote tables:", paste(list.files(file.path(out_dir, "tables")), collapse = ", "), "\n")
