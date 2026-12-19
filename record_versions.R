# =============================================================================
# record_versions.R: record the R and package versions this project uses
# =============================================================================
# Run from the project folder after the analysis has run (it changes no data):
#   Rscript record_versions.R
# Writes:
#   renv.lock                            machine-readable record (renv lockfile) of R,
#                                        every package the scripts load, and the
#                                        packages those depend on; used to reinstall
#   documentation/package_versions.txt   plain-text copy of the same versions
#
# The list of packages is found by reading the scripts (library(), pkg::,
# requireNamespace()), not typed by hand, and the script stops if any package a
# script loads is missing from the record.
# =============================================================================

files <- c("run_all.R", sort(list.files("scripts", pattern = "\\.R$", full.names = TRUE)))
code <- unlist(lapply(files, readLines, warn = FALSE))
code <- sub("#.*$", "", code)                      # ignore comments
found <- c(
  regmatches(code, gregexpr("library\\(([A-Za-z0-9.]+)\\)", code)),
  regmatches(code, gregexpr("requireNamespace\\(\"([A-Za-z0-9.]+)\"", code)),
  regmatches(code, gregexpr("([A-Za-z][A-Za-z0-9.]*)::", code)))
found <- unique(gsub("library\\(|\\)|requireNamespace\\(\"|\"|::", "", unlist(found)))
# run_all.R lists its packages in a character vector checked with requireNamespace
needed_line <- paste(readLines("run_all.R"), collapse = " ")
needed <- regmatches(needed_line, regexpr("needed <- c\\([^)]*\\)", needed_line))
needed <- gsub("\"|\\s", "", strsplit(sub("needed <- c\\(", "", sub("\\)$", "", needed)), ",")[[1]])
base_pkgs <- rownames(installed.packages(priority = "base"))
direct <- sort(setdiff(unique(c(found, needed)), base_pkgs))

# Packages those depend on (needed to reinstall them), from the installed library
deps <- tools::package_dependencies(direct, db = installed.packages(),
                                    which = c("Depends", "Imports", "LinkingTo"), recursive = TRUE)
all_pkgs <- sort(setdiff(unique(c(direct, unlist(deps))), base_pkgs))

# ---- Machine-readable record: renv.lock --------------------------------------
renv::snapshot(project = ".", lockfile = "renv.lock", packages = all_pkgs, prompt = FALSE, force = TRUE)

# ---- Plain-text copy ------------------------------------------------------------
v <- function(p) as.character(packageVersion(p))
lock <- jsonlite::fromJSON("renv.lock", simplifyVector = FALSE)
in_lock <- names(lock$Packages)
missing <- setdiff(direct, in_lock)
txt <- c(
  "Package versions for the Paris AirBnB Analysis (BUAN 314-370, Kate Leach)",
  sprintf("Recorded %s by record_versions.R from the packages the scripts load.", format(Sys.Date())),
  "",
  sprintf("R: %s", R.version.string),
  sprintf("renv (used to restore): %s", v("renv")),
  "",
  "Packages the scripts load directly:",
  sprintf("  %-12s %s", direct, vapply(direct, v, "")),
  "",
  "Packages those depend on (installed automatically with them):",
  sprintf("  %-12s %s", setdiff(all_pkgs, direct), vapply(setdiff(all_pkgs, direct), v, "")),
  "",
  "How to restore these exact versions:",
  "  In R, from the project folder, run install.packages(\"renv\") and then renv::restore(lockfile = \"renv.lock\").",
  "  renv reads renv.lock and installs each package at the recorded version, so the scripts run with the same versions used here.",
  "",
  sprintf("Packages the scripts load that are missing from renv.lock: %s",
          if (length(missing) == 0) "none" else paste(missing, collapse = ", ")))
writeLines(txt, "documentation/package_versions.txt")
cat(txt, sep = "\n")
if (length(missing) > 0) stop("Missing from the record: ", paste(missing, collapse = ", "))
