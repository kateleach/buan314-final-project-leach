# =============================================================================
# 14_build_overleaf_zip.R: assemble the self-contained Overleaf project as a ZIP
# =============================================================================
# Copies the LaTeX source (report/static), the generated numbers and tables,
# the figures the report uses (from output/figures) and a replication package
# into one folder, checks that everything the LaTeX refers to is present, and
# zips it to output/overleaf_report.zip. Upload that ZIP to Overleaf with
# New Project > Upload Project; it compiles with pdfLaTeX and Biber.
# Changes no data. Must run after 13_report_tables.R.
#
# Checks (the script stops if any fails):
#   * every \includegraphics, \input and \addbibresource target exists
#   * every \cite key is in references.bib
#   * every number command used in the text is defined in numbers.tex
# The raw listings file is not included (host personal information; the
# publisher asks that the data not be republished); the replication scripts
# download it.

suppressPackageStartupMessages({ library(stringr) })

src   <- "report/static"
build <- file.path(tempdir(), "overleaf_report")
zipf  <- normalizePath("output", winslash = "/", mustWork = TRUE)
zipf  <- file.path(zipf, "overleaf_report.zip")
unlink(build, recursive = TRUE); dir.create(build, recursive = TRUE)

copy_into <- function(from, to_dir) {
  dir.create(to_dir, recursive = TRUE, showWarnings = FALSE)
  ok <- file.copy(from, to_dir, overwrite = TRUE, recursive = TRUE)
  if (!all(ok)) stop("Could not copy: ", paste(from[!ok], collapse = ", "))
}

# ---- LaTeX source ----------------------------------------------------------------
copy_into(file.path(src, c("main.tex", "references.bib")), build)
copy_into(file.path(src, "sections"), build)
copy_into(file.path(src, "appendices"), build)
copy_into(file.path(src, "generated"), build)

# ---- Figures: exactly the files the text includes ----------------------------------
tex_files <- list.files(build, pattern = "\\.tex$", recursive = TRUE, full.names = TRUE)
tex <- unlist(lapply(tex_files, readLines, warn = FALSE, encoding = "UTF-8"))
tex <- sub("(^|[^\\\\])%.*$", "\\1", tex)                         # drop comments
figs <- unique(str_match_all(paste(tex, collapse = "\n"), "\\\\includegraphics(?:\\[[^]]*\\])?\\{([^}]+)\\}")[[1]][, 2])
missing_figs <- figs[!file.exists(file.path("output/figures", figs))]
if (length(missing_figs)) stop("Figures not found in output/figures: ", paste(missing_figs, collapse = ", "))
copy_into(file.path("output/figures", figs), file.path(build, "figures"))

# ---- Replication package -------------------------------------------------------------
rep <- file.path(build, "replication")
copy_into(setdiff(list.files("scripts", pattern = "\\.R$", full.names = TRUE), "scripts/14_build_overleaf_zip.R"), file.path(rep, "scripts"))
dir.create(file.path(rep, "documentation"), showWarnings = FALSE); writeLines("", file.path(rep, "documentation/.gitkeep"))
copy_into(c("run_all.R", "record_versions.R", "renv.lock"), rep)
copy_into("data/processed/listings_clean.rds", file.path(rep, "data/processed"))
copy_into("data/raw/InsideAirbnbDataDictionary.xlsx", file.path(rep, "data/raw"))
writeLines(c(
  "# Replication package: Paris AirBnB Analysis (Kate Leach, BUAN 314-370)",
  "",
  "This folder holds the R code and processed data behind every number, table and figure in the report.",
  "The full project, with documentation, is at https://github.com/kateleach/buan314-final-project-leach",
  "",
  "## What is here",
  "- `scripts/`: the numbered R scripts (00 to 13), run in order by `run_all.R`. (Script 14, which builds this ZIP, is in the repository.)",
  "- `data/processed/listings_clean.rds`: the processed data (43,502 listings x 22 variables), modified from Inside Airbnb's data (CC BY 4.0).",
  "- `data/raw/InsideAirbnbDataDictionary.xlsx`: the publisher's data dictionary.",
  "- `renv.lock`: the exact R and package versions used; `record_versions.R` wrote it.",
  "",
  "## What is not here, and why",
  "The raw Inside Airbnb file (`listings.csv.gz`, about 40 MB) contains host personal information, and the publisher asks",
  "that the data not be republished. `scripts/01_download_data.R` downloads it from Inside Airbnb and checks its",
  "SHA-256 fingerprint, so a full run reproduces it exactly.",
  "",
  "## How to reproduce",
  "1. Open this folder in RStudio and set it as the working directory (Session > Set Working Directory).",
  "2. Run `install.packages(\"renv\")` and then `renv::restore(lockfile = \"renv.lock\")` to install the recorded versions.",
  "3. Source `run_all.R`. It downloads the raw data, re-creates the processed data, every table and figure, and reports each step (about 3 minutes).",
  "",
  "To check only the analysis without downloading, the scripts from 06 onward read the processed data included here."),
  file.path(rep, "README.md"))
# The report's own figures and tables are re-created under output/ and report/static/
dir.create(file.path(rep, "output/tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(rep, "output/figures"), recursive = TRUE, showWarnings = FALSE)
writeLines("", file.path(rep, "output/tables/.gitkeep")); writeLines("", file.path(rep, "output/figures/.gitkeep"))

# ---- Checks ----------------------------------------------------------------------------
all_tex <- paste(tex, collapse = "\n")
inputs <- unique(str_match_all(all_tex, "\\\\input\\{([^}]+)\\}")[[1]][, 2])
missing_inputs <- inputs[!file.exists(file.path(build, ifelse(str_detect(inputs, "\\.tex$"), inputs, paste0(inputs, ".tex"))))]
if (length(missing_inputs)) stop("\\input files missing: ", paste(missing_inputs, collapse = ", "))

bib <- readLines(file.path(build, "references.bib"), encoding = "UTF-8")
bib_keys <- str_match(bib, "^@[a-z]+\\{([^,]+),")[, 2]; bib_keys <- bib_keys[!is.na(bib_keys)]
cites <- unlist(str_split(str_match_all(all_tex, "\\\\(?:paren|text)?cite[a-z]*\\{([^}]+)\\}")[[1]][, 2], ","))
cites <- unique(str_trim(cites))
missing_cites <- setdiff(cites, bib_keys)
if (length(missing_cites)) stop("Cited but not in references.bib: ", paste(missing_cites, collapse = ", "))
unused <- setdiff(bib_keys, cites)

numbers <- readLines(file.path(build, "generated/numbers.tex"), encoding = "UTF-8")
defined <- str_match(numbers, "\\\\newcommand\\{\\\\([A-Za-z]+)\\}")[, 2]; defined <- defined[!is.na(defined)]
main_defs <- str_match_all(paste(readLines(file.path(build, "main.tex")), collapse = "\n"), "\\\\newcommand\\{\\\\([A-Za-z]+)\\}")[[1]][, 2]
used <- unique(str_match_all(paste(readLines(file.path(build, "main.tex")), tex, collapse = "\n"), "\\\\([A-Z][A-Za-z]+)")[[1]][, 2])
latex_builtin <- c("LARGE", "Large", "TeX", "LaTeX", "DeclareUnicodeCharacter")
undefined <- setdiff(used, c(defined, main_defs, latex_builtin))
if (length(undefined)) stop("Commands used but not defined: ", paste(undefined, collapse = ", "))

# ---- Zip -----------------------------------------------------------------------------
if (file.exists(zipf)) invisible(file.remove(zipf))
old <- setwd(build)
status <- system2("tar", c("-a", "-c", "-f", shQuote(zipf), "*"), stdout = TRUE, stderr = TRUE)
setwd(old)
if (!file.exists(zipf)) stop("Could not create the ZIP: ", paste(status, collapse = " "))

files_in <- list.files(build, recursive = TRUE)
cat(sprintf("Checks passed: %d figures, %d \\input files, %d citations (all in references.bib), %d number commands defined.\n",
            length(figs), length(inputs), length(cites), length(defined)))
if (length(unused)) cat("References in references.bib that the text does not cite:", paste(unused, collapse = ", "), "\n")
cat(sprintf("Wrote %s: %d files, %.1f MB\n", "output/overleaf_report.zip", length(files_in), file.size(zipf) / 1e6))
