# =============================================================================
# run_all.R: reproduce the whole project from a clean session
# =============================================================================
# How to run (from the project folder, the one that holds README.md):
#   * In RStudio: open the project folder, open this file and click "Source".
#   * In a terminal: Rscript run_all.R
#
# What it does:
#   1. Checks that every R package the scripts use is installed. If any is
#      missing it stops and prints the one line to install them.
#   2. Runs every numbered script in scripts/ (00_ to 15_) in order. Each
#      script runs in its own fresh R session, so nothing left over from one
#      script can affect the next.
#   3. Reports each step as it finishes, with its run time, and stops at the
#      first script that fails.
#   4. Lists every file the run wrote or changed, and saves the same report in
#      output/run_report.md.
#
# The raw listings file is not stored on GitHub (it contains host personal
# information). scripts/01_download_data.R downloads it from Inside Airbnb the
# first time and checks its fingerprint (SHA-256) on every later run.
# =============================================================================

if (!file.exists("README.md") || !dir.exists("scripts")) {
  stop("Run this from the project folder (the one that holds README.md and scripts/).")
}

# ---- 1. Packages ---------------------------------------------------------------
needed <- c("digest", "dplyr", "farver", "ggplot2", "jsonlite", "readr", "readxl",
            "scales", "stringr", "tibble", "viridisLite")
missing <- needed[!vapply(needed, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing) > 0) {
  stop("These R packages are missing: ", paste(missing, collapse = ", "), "\n",
       "Install them once with:\n  install.packages(c(",
       paste0('"', missing, '"', collapse = ", "), "))\n", call. = FALSE)
}

# ---- 2. Files before the run ------------------------------------------------------
snapshot <- function() {
  f <- list.files(".", recursive = TRUE, all.files = FALSE, full.names = FALSE)
  f <- f[!grepl("^(scratch|\\.git)/", f)]
  i <- file.info(f)
  data.frame(file = f, mtime = as.numeric(i$mtime), size = i$size, stringsAsFactors = FALSE)
}
before <- snapshot()

# ---- 3. Run every numbered script in order -----------------------------------------
scripts <- sort(list.files("scripts", pattern = "^[0-9]{2}_.*\\.R$", full.names = TRUE))
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
cat(sprintf("Running %d scripts with %s\n\n", length(scripts), R.version.string))

t_all <- Sys.time()
steps <- data.frame(script = character(), seconds = numeric(), status = character())
for (s in scripts) {
  cat(sprintf("[%s] %s ... ", format(Sys.time(), "%H:%M:%S"), basename(s)))
  t0 <- Sys.time()
  out <- suppressWarnings(system2(rscript, c("--vanilla", shQuote(s)), stdout = TRUE, stderr = TRUE))
  code <- attr(out, "status"); if (is.null(code)) code <- 0
  secs <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  steps <- rbind(steps, data.frame(script = basename(s), seconds = round(secs, 1),
                                   status = if (code == 0) "done" else "FAILED"))
  if (code != 0) {
    cat(sprintf("FAILED after %.1f s\n\nLast lines of its output:\n", secs))
    cat(tail(out, 25), sep = "\n")
    stop("Stopped at ", basename(s), ". Fix the problem above and run again.", call. = FALSE)
  }
  cat(sprintf("done in %.1f s\n", secs))
}
total <- as.numeric(difftime(Sys.time(), t_all, units = "secs"))

# ---- 4. Files written or changed -----------------------------------------------------
after <- snapshot()
m <- merge(after, before, by = "file", all.x = TRUE, suffixes = c("", "_before"))
written <- m[is.na(m$mtime_before) | m$mtime != m$mtime_before | m$size != m$size_before, ]
written <- written[written$file != "output/run_report.md", ]
written <- written[order(written$file), ]

cat(sprintf("\nAll %d scripts finished in %.1f seconds (%.1f minutes).\n", nrow(steps), total, total / 60))
cat(sprintf("Files written or changed: %d\n", nrow(written)))
cat(paste0("  ", written$file), sep = "\n")

report <- c(
  "# Run report",
  "",
  sprintf("_Written by `run_all.R` on %s with %s._", format(Sys.time(), "%Y-%m-%d %H:%M"), R.version.string),
  "",
  sprintf("Total run time: **%.1f seconds (%.1f minutes)**.", total, total / 60),
  "",
  "| Script | Seconds | Status |", "|---|---|---|",
  sprintf("| `%s` | %.1f | %s |", steps$script, steps$seconds, steps$status),
  "",
  sprintf("## Files written or changed (%d)", nrow(written)),
  "",
  paste0("- `", written$file, "`"))
dir.create("output", showWarnings = FALSE)
writeLines(report, "output/run_report.md")
cat("\nReport saved to output/run_report.md\n")
