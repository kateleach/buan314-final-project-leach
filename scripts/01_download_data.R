# =============================================================================
# 01_download_data.R
# Downloads the raw data file and its data dictionary into data/raw/,
# then writes documentation/data_provenance.md.
#
# Run from the project folder (the folder that holds README.md).
# Raw files are never edited. If a raw file is already present, it is not
# downloaded again: its checksum is compared with the one recorded the first
# time, and the script stops if they differ.
# No passwords or keys are used.
# =============================================================================

suppressPackageStartupMessages({
  library(readr)
  library(digest)
})

if (!file.exists("README.md") || !dir.exists("data/raw")) {
  stop("Run this script from the project folder (the one that contains README.md).")
}

# ---- Sources ----------------------------------------------------------------
landing_page   <- "https://insideairbnb.com/get-the-data/"
data_url       <- "https://data.insideairbnb.com/france/ile-de-france/paris/2026-09-16/data/listings.csv.gz"
dictionary_url <- "https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/edit?gid=1322284596#gid=1322284596"
# The dictionary is a Google Sheet. Google's own download link for it, which
# returns the file under the name Google gives it:
dictionary_download_url <- "https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/export?format=xlsx"

raw_dir          <- "data/raw"
provenance_path  <- "documentation/data_provenance.md"
data_file        <- file.path(raw_dir, "listings.csv.gz")                 # original name
dictionary_file  <- file.path(raw_dir, "InsideAirbnbDataDictionary.xlsx") # name Google gives the download

# ---- Helpers ----------------------------------------------------------------
sha256 <- function(path) digest(file = path, algo = "sha256")

# Read checksums and download times recorded by an earlier run, if any.
previous <- list()
if (file.exists(provenance_path)) {
  lines <- readLines(provenance_path, warn = FALSE, encoding = "UTF-8")
  rows  <- grep("^\\| `data/raw/", lines, value = TRUE)
  for (r in rows) {
    cells <- trimws(strsplit(r, "\\|")[[1]])
    cells <- cells[cells != ""]
    name  <- gsub("`", "", cells[1])
    previous[[name]] <- list(downloaded = cells[3], sha256 = gsub("`", "", cells[5]))
  }
}

get_file <- function(url, dest) {
  if (file.exists(dest)) {
    checksum <- sha256(dest)
    before   <- previous[[dest]]
    if (!is.null(before) && grepl("^[0-9a-f]{64}$", before$sha256)) {
      if (checksum != before$sha256) {
        stop(dest, " is present but its checksum differs from the one recorded on ",
             before$downloaded, ". Raw files must not change. Stopping.")
      }
      message(dest, ": already present, checksum matches the recorded one. Not downloaded again.")
      return(list(downloaded = before$downloaded, sha256 = checksum, new = FALSE))
    }
    message(dest, ": already present (no earlier checksum recorded). Not downloaded again.")
    return(list(downloaded = format(file.info(dest)$mtime, "%Y-%m-%d %H:%M:%S %Z"),
                sha256 = checksum, new = FALSE))
  }
  message("Downloading ", url)
  tmp <- tempfile()
  status <- download.file(url, tmp, mode = "wb", quiet = TRUE)
  if (status != 0) stop("Download failed for ", url)
  # Stop if the site sent a web page (e.g. a sign-in or click-through) instead of the file.
  first_bytes <- readBin(tmp, "raw", n = 200)
  start_text <- iconv(rawToChar(first_bytes[first_bytes != as.raw(0)]), "latin1", "ASCII", sub = "")
  if (grepl("<html|<!doctype", start_text, ignore.case = TRUE)) {
    unlink(tmp)
    stop(url, " returned a web page, not the file. It may need a click-through or sign-in.")
  }
  file.copy(tmp, dest)
  unlink(tmp)
  when <- Sys.time()
  list(downloaded = paste0(format(when, "%Y-%m-%d %H:%M:%S %Z"), " (",
                           format(when, "%Y-%m-%d %H:%M:%S", tz = "UTC"), " UTC)"),
       sha256 = sha256(dest), new = TRUE)
}

# ---- Download ---------------------------------------------------------------
data_info <- get_file(data_url, data_file)
dict_info <- get_file(dictionary_download_url, dictionary_file)

# ---- Count rows and columns (read only; every column read as text) ---------
listings <- read_csv(data_file, col_types = cols(.default = col_character()),
                     progress = FALSE)
n_rows <- nrow(listings)
n_cols <- ncol(listings)
n_problems <- nrow(problems(listings))

# ---- Write the provenance record -------------------------------------------
fmt_size <- function(path) format(file.info(path)$size, big.mark = ",")

provenance <- c(
  "# Data Provenance",
  "",
  "_This file is written by `scripts/01_download_data.R`. Do not edit it by hand; re-run the script._",
  "",
  "## Files",
  "",
  "| File | Downloaded from | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns |",
  "|---|---|---|---|---|---|---|",
  sprintf("| `%s` | %s | %s | %s | `%s` | %s | %s |", data_file, data_url,
          data_info$downloaded, fmt_size(data_file), data_info$sha256,
          format(n_rows, big.mark = ","), n_cols),
  sprintf("| `%s` | %s | %s | %s | `%s` | n/a | n/a |", dictionary_file,
          dictionary_download_url, dict_info$downloaded, fmt_size(dictionary_file),
          dict_info$sha256),
  "",
  "## Source",
  "",
  "| Item | Detail |",
  "|---|---|",
  "| Data set | Inside Airbnb, Paris, Île-de-France, France — detailed listings (`listings.csv.gz`) |",
  "| Publisher | Inside Airbnb, stewarded by the not-for-profit Housing Justice Data Lab (https://insideairbnb.com/about/) |",
  "| Collected by | Inside Airbnb, founded in 2015 by Murray Cox (https://insideairbnb.com/about/) |",
  "| How collected | \"The data utilizes public information compiled from the Airbnb web-site\" (https://insideairbnb.com/data-assumptions/) |",
  paste0("| Landing page | ", landing_page, " |"),
  "| Snapshot date on landing page | 16 September, 2026 |",
  paste0("| Data dictionary (as published) | ", dictionary_url, " |"),
  "| License | Creative Commons Attribution 4.0 International (CC BY 4.0) (https://insideairbnb.com/data-policies/) |",
  "| Redistribution | The publisher asks: \"Do not republish the data.\" Raw files are therefore not stored in the Git repository; this script downloads them. |",
  "| Citation | Inside Airbnb. Paris, Île-de-France, France: listings.csv.gz, 16 September 2026. https://insideairbnb.com/get-the-data/ (CC BY 4.0). |",
  "",
  "## Row count check",
  "",
  "| Source | Rows |",
  "|---|---|",
  sprintf("| `%s` as read by this script | %s |", data_file, format(n_rows, big.mark = ",")),
  "| Stated on the publisher's landing page | not stated |",
  "",
  "## Manual steps",
  "",
  "None. Both files are downloaded by the script without a click-through or sign-in.",
  "",
  "## Notes",
  "",
  "- The data dictionary is a Google Sheet. The script saves Google's .xlsx export of it under the name Google gives the download. Because Google builds the export when asked, a fresh download can have a different checksum even if the content is unchanged; the copy recorded above is the one used.",
  sprintf("- Parse problems reported when reading the data file: %d.", n_problems)
)
writeLines(provenance, provenance_path, useBytes = TRUE)

# ---- Show results -----------------------------------------------------------
cat("\nRows:", format(n_rows, big.mark = ","), "| Columns:", n_cols,
    "| Rows stated on publisher's page: not stated\n")
cat("Provenance written to", provenance_path, "\n\n")
cat("First five rows (a few identifying columns; host details left out):\n")
print(as.data.frame(listings[1:5, c("id", "name", "neighbourhood_cleansed", "room_type",
                                    "accommodates", "bedrooms", "bathrooms_text", "price",
                                    "review_scores_rating", "last_scraped")]))
