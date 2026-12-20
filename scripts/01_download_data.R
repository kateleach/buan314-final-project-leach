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
  library(readxl)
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

# ---- Facts read from the files (used in the provenance record) -------------
# Scrape dates in the file
scraped       <- as.Date(substr(listings$last_scraped, 1, 10))
scraped_first <- format(min(scraped, na.rm = TRUE))
scraped_last  <- format(max(scraped, na.rm = TRUE))
# How each listing was found (dictionary field "source")
source_counts <- table(ifelse(is.na(listings$source) | listings$source == "", "(blank)", listings$source))
source_text   <- paste(sprintf("%s: %s", names(source_counts),
                               format(as.integer(source_counts), big.mark = ",")),
                       collapse = "; ")
# Listings with no price
n_no_price <- sum(is.na(listings$price) | listings$price == "")
# Data dictionary: newest sheet for the detailed listings file
dict_sheets  <- excel_sheets(dictionary_file)
detail_sheet <- "listings.csv detail v4.3"   # chosen by Kate on 18 Dec 2026; the publisher does not say which version applies
dict_raw     <- read_excel(dictionary_file, sheet = detail_sheet, col_names = FALSE,
                           .name_repair = "minimal", col_types = "text")
dict_version <- dict_raw[[2]][which(dict_raw[[1]] == "Version")[1]]
dict_intro   <- dict_raw[[2]][which(dict_raw[[1]] == "Date Introduced")[1]]
dict_intro   <- format(as.Date(as.numeric(dict_intro), origin = "1899-12-30"))
header_row   <- which(dict_raw[[1]] == "Field")[1]
dict_fields  <- na.omit(dict_raw[[1]][(header_row + 1):nrow(dict_raw)])
not_in_dict  <- setdiff(names(listings), dict_fields)
not_in_file  <- setdiff(dict_fields, names(listings))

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
  "## Provenance fields",
  "",
  "Each field gives what is recorded and the publisher's sentence that supports it, with the page address. Publisher pages were read on 18 December 2026. Anything the publisher's pages do not support is marked **not documented by the publisher** and listed under Known limits.",
  "",
  "| Field | What is recorded | Support (publisher's words and where) |",
  "|---|---|---|",
  # Source and publisher
  "| Source and publisher | **Data set:** Inside Airbnb, Paris, Île-de-France, France, \"Detailed Listings data\" (`listings.csv.gz`). **Publisher:** Inside Airbnb, a project stewarded by the not-for-profit Housing Justice Data Lab (HJDL). **Collected by:** Inside Airbnb. | Landing page lists \"Paris, Île-de-France, France\" with \"listings.csv.gz — Detailed Listings data\" (https://insideairbnb.com/get-the-data/). \"Inside Airbnb is an independent, mission-driven project that collects, processes and publishes data\" (https://insideairbnb.com/data-policies/). \"a not-for-profit named the Housing Justice Data Lab (HJDL) was founded to continue to steward the Inside Airbnb project\" (https://insideairbnb.com/about/). |",
  # Address and date
  sprintf("| Address and date | **Landing page:** %s. **File:** %s. **Data dictionary:** %s. **Downloaded:** %s (data file); %s (dictionary). | The file address is the link under \"Paris, Île-de-France, France\" on the landing page (https://insideairbnb.com/get-the-data/). The dictionary is the \"View the Data Dictionary\" link on the same page. Download times are recorded by this script. |",
          landing_page, data_url, dictionary_url, data_info$downloaded, dict_info$downloaded),
  # Version
  sprintf("| Version | **Release date shown by the publisher:** 16 September, 2026. **Scrape dates in the file:** %s to %s (`last_scraped`). **Data dictionary:** sheet \"%s\", version %s, introduced %s. | Landing page shows \"Paris, Île-de-France, France / 16 September, 2026\" (https://insideairbnb.com/get-the-data/). The file address contains `2026-09-16`. Dictionary: `last_scraped` = \"UTC. The date and time this listing was \\\"scraped\\\".\" Which dictionary version applies to this release is not stated by the publisher; Kate chose v4.3 on 18 Dec 2026. |",
          scraped_first, scraped_last, detail_sheet, dict_version, dict_intro),
  # License and citation
  "| License and citation | **License:** CC BY 4.0. **Terms:** \"Do not republish the data. We think this site provides the best context for the data.\" **Suggested citation (publisher's form, adapted to Paris as the publisher asks):** Inside Airbnb. (2026). *Paris Airbnb listings data, September 2026* [Data set]. Housing Justice Data Lab. https://insideairbnb.com/get-the-data/ **Short credit for charts:** Source: Inside Airbnb, Paris, September 2026. | \"Inside Airbnb's publicly downloadable datasets are currently made available under the Creative Commons Attribution 4.0 International (CC BY 4.0) licence.\" Template: \"Inside Airbnb. (2026). New York City Airbnb listings data, September 2026 [Data set]. Housing Justice Data Lab. https://insideairbnb.com/get-the-data/\" and \"Please adapt this citation to identify the location, collection date(s) and specific dataset(s) used\". Chart example: \"Source: Inside Airbnb, New York City, September 2026.\" (all https://insideairbnb.com/data-policies/) |",
  # How obtained
  "| How obtained | **Scripted download** by `scripts/01_download_data.R`; no click-through or sign-in was needed. The script downloads once and skips files already present with a matching checksum. The raw listings file is kept out of the Git repository because it contains personal information about hosts (names, profile text, profile links); anyone can download the identical file with this script. The processed data and the data dictionary are in the repository (Kate's decision, 18 Dec 2026). | \"If you are writing data analysis scripts, download the data once, not each time you run your analysis.\" and \"Do not republish the data.\" (https://insideairbnb.com/data-policies/) |",
  # File facts
  sprintf("| File facts | `listings.csv.gz`: %s bytes, SHA-256 `%s`, %s rows × %d columns as downloaded (all read as text; %d parse problems). `InsideAirbnbDataDictionary.xlsx`: %s bytes, SHA-256 `%s`. | Measured by this script; see the Files table above. |",
          fmt_size(data_file), data_info$sha256, format(n_rows, big.mark = ","), n_cols, n_problems,
          fmt_size(dictionary_file), dict_info$sha256),
  # What it covers
  sprintf("| What it covers | **One row:** one Airbnb listing. **Place:** Paris; each listing's neighbourhood is assigned from its coordinates. **Period:** a snapshot of listings at the time of the scrape (scrape dates %s to %s). **Population:** listings found by searching the city on Airbnb, plus listings seen in a scrape in the previous 65 days and confirmed still available. Values of `source` in this file: %s. What a blank `source` means: **not documented by the publisher** (Known limits 10). Whether this is every Paris listing on Airbnb: **not documented by the publisher** (Known limits 11). **How collected:** compiled from public information on the Airbnb website, then verified, cleansed, analysed and aggregated by Inside Airbnb. | Dictionary: `id` = \"Airbnb's unique identifier for the listing\"; `neighbourhood_cleansed` = \"The neighbourhood as geocoded using the latitude and longitude against neighborhoods as defined by open or public digital shapefiles.\"; `source` = \"\\\"neighbourhood search\\\" means that the listing was found by searching the city, while \\\"previous scrape\\\" means that the listing was seen in another scrape performed in the last 65 days, and the listing was confirmed to be still available on the Airbnb site.\" \"The data presented here is a snapshot of listings available at a particular time.\" \"The data utilizes public information compiled from the Airbnb web-site including the availability calendar for 365 days in the future, and the reviews for each listing. Data is verified, cleansed, analyzed and aggregated.\" (https://insideairbnb.com/data-assumptions/) |",
          scraped_first, scraped_last, source_text),
  # Known limits
  sprintf("| Known limits | (1) Locations are shifted up to 150 m from the real address. (2) Listings can be deleted, so the file is one point in time. (3) Booked and blocked nights are not told apart in calendars. (4) Some hosts do not keep calendars up to date. (5) Inside Airbnb does not take responsibility for the accuracy of what Airbnb shows. (6) `price` is in local currency (euros for Paris) and carries a stray \"$\" sign. (7) Definitions change over time: the dictionary has %d sheets for the detailed listings file (%s). (8) %d columns in this file are not listed in dictionary %s: %s. (9) %s of %s listings (%.1f%%) have no `price`; why is **not documented by the publisher**. (10) What a blank `source` means is **not documented by the publisher**: the dictionary lists only \"neighbourhood search\" and \"previous scrape\". (11) Whether the file holds every Paris listing on Airbnb is **not documented by the publisher**; Kate judged that full coverage is not needed for this analysis. | \"the location for a listing on the map, or in the data will be from 0-450 feet (150 metres) of the actual address.\" \"Listings can be deleted in the Airbnb platform.\" \"The Airbnb calendar for a listing does not differentiate between a booked night vs an unavailable night\". \"Some hosts might not keep their calendar updated\". \"Accuracy of the information compiled from the Airbnb site is not the responsibility of Inside Airbnb.\" (all https://insideairbnb.com/data-assumptions/). Dictionary: `price` = \"daily price in local currency. NOTE: the $ sign is a technical artifact of the export, please ignore it\". The publisher's Paris page shows prices in euros: \"€223 price/night\" (https://insideairbnb.com/paris/). |",
          sum(grepl("^listings.csv detail", dict_sheets)),
          paste(dict_sheets[grepl("^listings.csv detail", dict_sheets)], collapse = ", "),
          length(not_in_dict), dict_version, paste0("`", not_in_dict, "`", collapse = ", "),
          format(n_no_price, big.mark = ","), format(n_rows, big.mark = ","), 100 * n_no_price / n_rows),
  "",
  "## Row count check",
  "",
  "| Source | Rows |",
  "|---|---|",
  sprintf("| `%s` as read by this script | %s |", data_file, format(n_rows, big.mark = ",")),
  "| Stated on the publisher's landing page (https://insideairbnb.com/get-the-data/) | not stated |",
  "| Stated on the publisher's Paris \"Explore\" page (https://insideairbnb.com/paris/, linked from the landing page), read 18 Dec 2026 | 77,149 (\"out of 77,149 listings\") |",
  "",
  "## Fields the publisher does not document, and how they were settled",
  "",
  "| Item | Where to look to settle it | Status (18 Dec 2026) |",
  "|---|---|---|",
  "| Which data dictionary version applies to this 16 September 2026 release | Compare column names with each dictionary sheet; or ask Inside Airbnb (info@insideairbnb.com, listed at https://insideairbnb.com/about/). | Settled by decision: Kate chose dictionary sheet \"listings.csv detail v4.3\". Not confirmed by the publisher. |",
  "| Whether the file holds every Paris listing on Airbnb (completeness) | Ask Inside Airbnb; check reports in the Inside Airbnb Library (https://insideairbnb.com/). | Left open by decision: Kate judged that full coverage is not needed for this analysis. Not confirmed by the publisher. |",
  "| Why some listings have no price | The dictionary's `price` row and https://insideairbnb.com/data-assumptions/ say nothing on this; ask Inside Airbnb. | Not documented by the publisher: Kate also searched the publisher's pages and found no explanation. Listed under Known limits (9). |",
  "| What a blank `source` means (the dictionary lists only \"neighbourhood search\" and \"previous scrape\") | The `source` row of the data dictionary; ask Inside Airbnb. | Not documented by the publisher. Listed under Known limits (10). |",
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
    "| Rows stated on publisher's Paris page: 77,149 (landing page: not stated)\n")
cat("Provenance written to", provenance_path, "\n\n")
cat("First five rows (a few identifying columns; host details left out):\n")
print(as.data.frame(listings[1:5, c("id", "name", "neighbourhood_cleansed", "room_type",
                                    "accommodates", "bedrooms", "bathrooms_text", "price",
                                    "review_scores_rating", "last_scraped")]))
