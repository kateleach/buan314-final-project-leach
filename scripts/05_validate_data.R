# =============================================================================
# 05_validate_data.R
# Checks the processed data. Changes nothing.
#
# Reads:  data/processed/listings_clean.rds
#         documentation/codebook.md       (ranges and category values)
#         documentation/wrangling_log.md  (row accounting)
#
# Runs every test, prints PASS or FAIL beside each, then STOPS with a clear
# message if any test failed. Tests are never adjusted to make them pass.
# Run from the project folder (the one that holds README.md).
# =============================================================================

suppressPackageStartupMessages({
  library(stringr)
})

if (!file.exists("README.md")) stop("Run this script from the project folder.")

x <- readRDS("data/processed/listings_clean.rds")
expected_rows <- 43502   # 43,537 after step 4; step 5 (decision 5B) dropped 31 and step 21 dropped 4 (both approved 18 Dec 2026)
fmt <- function(v) format(v, big.mark = ",", scientific = FALSE, trim = TRUE)

results <- data.frame(test = character(), result = character(), detail = character())
test <- function(name, ok, detail = "") {
  results[nrow(results) + 1, ] <<- c(name, ifelse(isTRUE(ok), "PASS", "FAIL"), detail)
}

# ---- Read the codebook table ------------------------------------------------
cb_lines <- readLines("documentation/codebook.md", encoding = "UTF-8", warn = FALSE)
cb_rows  <- grep("^\\| `", cb_lines, value = TRUE)
cb <- do.call(rbind, lapply(cb_rows, function(r) {
  cells <- str_trim(str_split(r, " \\| ")[[1]])
  cells[1] <- str_remove(cells[1], "^\\| ")
  data.frame(variable = str_remove_all(cells[1], "`"), observed = cells[7])
}))
cb_value <- setNames(cb$observed, cb$variable)

# ---- Test 1: identifier is unique -------------------------------------------
dups <- sum(duplicated(x$id))
test("1. `id` is unique", dups == 0 && !any(is.na(x$id)),
     sprintf("%s duplicated, %s missing", fmt(dups), fmt(sum(is.na(x$id)))))

# ---- Test 2: row count ------------------------------------------------------
test(sprintf("2. Row count equals %s", fmt(expected_rows)), nrow(x) == expected_rows,
     sprintf("found %s rows", fmt(nrow(x))))

# ---- Test 3: every variable in the data is in the codebook, and vice versa --
test("3. Codebook lists exactly the columns in the data", setequal(names(x), cb$variable),
     sprintf("data: %d columns; codebook: %d rows; missing from codebook: %s; extra in codebook: %s",
             ncol(x), nrow(cb), paste(setdiff(names(x), cb$variable), collapse = ", "),
             paste(setdiff(cb$variable, names(x)), collapse = ", ")))

# ---- Test 4: numeric variables inside their codebook range ------------------
num_vars <- names(x)[sapply(x, is.numeric)]
for (v in num_vars) {
  stated <- cb_value[[v]]
  lims <- suppressWarnings(as.numeric(str_remove_all(str_split(stated, " to ")[[1]], ",")))
  if (length(lims) != 2 || any(is.na(lims))) {
    test(sprintf("4. `%s` inside codebook range", v), FALSE, sprintf("could not read a range from the codebook (\"%s\")", stated))
    next
  }
  z <- x[[v]][!is.na(x[[v]])]
  out <- sum(z < lims[1] | z > lims[2])
  test(sprintf("4. `%s` inside codebook range (%s to %s)", v, fmt(lims[1]), fmt(lims[2])), out == 0,
       sprintf("%s values outside", fmt(out)))
}
# Dates too
if (inherits(x$last_scraped, "Date")) {
  lims <- as.Date(str_split(cb_value[["last_scraped"]], " to ")[[1]])
  out <- sum(x$last_scraped < lims[1] | x$last_scraped > lims[2], na.rm = TRUE)
  test(sprintf("4. `last_scraped` inside codebook range (%s to %s)", lims[1], lims[2]), out == 0,
       sprintf("%s values outside", fmt(out)))
}

# ---- Test 5: categorical variables take only their codebook values ----------
cat_vars <- names(x)[sapply(x, function(z) is.factor(z) || is.logical(z))]
for (v in cat_vars) {
  stated <- str_trim(str_remove(str_split(cb_value[[v]], ";")[[1]], " \\([0-9,]+\\)$"))
  seen   <- unique(as.character(x[[v]][!is.na(x[[v]])]))
  extra  <- setdiff(seen, stated)
  test(sprintf("5. `%s` takes only its codebook values (%d listed)", v, length(stated)), length(extra) == 0,
       if (length(extra)) paste("not in codebook:", paste(extra, collapse = ", ")) else "all values listed")
}

# ---- Test 6: wrangling-log accounting adds up -------------------------------
wl <- readLines("documentation/wrangling_log.md", encoding = "UTF-8", warn = FALSE)
wl <- grep("^\\| [0-9a-z]", wl, value = TRUE)
wl <- wl[!grepl("^\\| Step ", wl)]
steps <- do.call(rbind, lapply(wl, function(r) {
  cells <- str_trim(str_split(r, " \\| ")[[1]])
  k <- length(cells)
  data.frame(step = str_remove(cells[1], "^\\| "),
             before = as.numeric(str_remove_all(cells[k - 2], ",")),
             after  = as.numeric(str_remove_all(cells[k - 1], ",")))
}))
chain_ok <- all(steps$before[-1] == steps$after[-nrow(steps)])
raw_rows <- steps$before[1]
removed  <- sum(steps$before - steps$after)
test("6a. Each step starts with the rows the previous step ended with", chain_ok,
     if (chain_ok) sprintf("%d steps checked", nrow(steps)) else
       paste("breaks at step(s):", paste(steps$step[-1][steps$before[-1] != steps$after[-nrow(steps)]], collapse = ", ")))
test("6b. Raw rows minus rows removed equals rows in the processed file",
     raw_rows - removed == nrow(x),
     sprintf("%s - %s = %s; processed file has %s", fmt(raw_rows), fmt(removed), fmt(raw_rows - removed), fmt(nrow(x))))

# ---- Report -----------------------------------------------------------------
cat("\nValidation results\n")
for (i in seq_len(nrow(results))) cat(sprintf("  %-4s %s  [%s]\n", results$result[i], results$test[i], results$detail[i]))
n_fail <- sum(results$result == "FAIL")
cat(sprintf("\n%d tests: %d passed, %d failed\n", nrow(results), nrow(results) - n_fail, n_fail))
if (n_fail > 0) {
  stop(sprintf("VALIDATION FAILED: %s", paste(results$test[results$result == "FAIL"], collapse = "; ")), call. = FALSE)
}
cat("All tests passed.\n")
