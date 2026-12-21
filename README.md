# Paris AirBnB Analysis

**Author:** Kate Leach
**Course:** BUAN 314-370

An exploratory data analysis in R of Paris Airbnb listings (Inside Airbnb, snapshot of 16 September 2026), built so that anyone can reproduce every number, table and figure from the raw data with one script.

## Problem statements

| Type | Problem statement |
|---|---|
| Descriptive | For an international traveler wanting to find an Airbnb to stay in Paris, how does nightly price (in euros) differ across number of amenities, bedrooms, bathrooms, guest capacity, neighborhood and rating for Paris Airbnb listings from September 2026 (where each row is one listing), so that travelers know which features really come with higher prices and what is worth paying more for? |
| Predictive | For an international traveler looking at listing before booking an Airbnb for their stay in Paris, what is the predicted price per night (in euros) based on the number of amenities, bedrooms, bathrooms, guest capacity, neighborhood, and rating, using Paris Airbnb's listings from September 2026 (where each row is one listing). And does the listing cost more than the median for listings with the same guest count, neighborhood and room type, so that the traveler can avoid paying more than similar listings? |
| Prescriptive | For an international traveler looking to stay in Paris, which listing should they book to get the highest rating and most amenities per euro, staying within a set nightly budget (for example, 150 euros), their guest count, and their must-have amenities, using Paris Airbnb listings from September 2026 (where each row is one listing), so they get the most comfort for their money without overpaying? |

The full proposal and viability scorecard are in [documentation/proposal.md](documentation/proposal.md).

## Reports

| Deliverable | Link |
|---|---|
| Static report (PDF) | [report/report.pdf](report/report.pdf) |
| Interactive report | https://kateleach.github.io/buan314-final-project-leach/ |

## Data: source, license and how to get it

- **Source:** Inside Airbnb, Paris, Île-de-France, France, release of 16 September 2026 (listings scraped 17 to 24 September 2026). Landing page: https://insideairbnb.com/get-the-data/. File: `listings.csv.gz` (detailed listings, 77,149 rows). Data dictionary: Inside Airbnb's "Data Dictionary" Google Sheet.
- **License:** Creative Commons Attribution 4.0 International (CC BY 4.0), https://creativecommons.org/licenses/by/4.0/.
- **Citation:** Inside Airbnb. (2026). *Paris Airbnb listings data, September 2026* [Data set]. https://insideairbnb.com/get-the-data/
- **How to obtain it:** you don't need to download anything by hand. `scripts/01_download_data.R` (run by `run_all.R`) downloads the listings file and the data dictionary into `data/raw/` the first time, and on every run checks the file's SHA-256 fingerprint against the one recorded in [documentation/data_provenance.md](documentation/data_provenance.md).
- **What is stored in this repository:**
  - `data/raw/InsideAirbnbDataDictionary.xlsx`: the publisher's dictionary, unmodified.
  - `data/processed/listings_clean.csv` and `.rds`: the cleaned data (43,502 listings × 22 columns). They are **modified** from the original; every change is listed in [documentation/wrangling_log.md](documentation/wrangling_log.md). Same CC BY 4.0 license.
  - **The raw `listings.csv.gz` is not stored here** because it contains personal information about hosts (names, profile text and profile links). Get it by running the scripts as below.

## Software needed

| Software | Version used |
|---|---|
| R | 4.6.1 (2026-06-24) |
| RStudio | any recent version |
| R packages | digest 0.6.39, dplyr 1.2.1, farver 2.1.2, ggplot2 4.0.3, jsonlite 2.0.0, readr 2.2.0, readxl 1.5.0, scales 1.4.0, stringr 1.6.0, tibble 3.3.1, viridisLite 0.4.3 |

An internet connection is needed the first time, to download the raw data (about 40 MB).

The exact versions are recorded in [renv.lock](renv.lock) (written by `record_versions.R`), with a plain-text copy in [documentation/package_versions.txt](documentation/package_versions.txt). To install those exact versions instead of the newest ones, run `install.packages("renv")` and then `renv::restore(lockfile = "renv.lock")` from the project folder.

## How to run everything (5 steps)

1. **Download the project.** On the GitHub page, click the green **Code** button, then **Download ZIP**, and unzip it anywhere on your computer.
2. **Open it in RStudio.** In RStudio choose **File › Open File…** and open `run_all.R` from the unzipped folder. Then choose **Session › Set Working Directory › To Source File Location**.
3. **Install the packages (once).** Paste this into the RStudio Console and press Enter:
   ```r
   install.packages(c("digest", "dplyr", "farver", "ggplot2", "jsonlite", "readr", "readxl", "scales", "stringr", "tibble", "viridisLite"))
   ```
4. **Run it.** Click **Source** at the top right of the `run_all.R` tab. Each script is reported in the Console as it finishes; if one fails, the run stops and shows why.
5. **Check the results.** Open `output/run_report.md` for the run time and the list of files written. Tables are in `output/tables/`, figures in `output/figures/`, and the documentation in `documentation/`.

**Expected run time:** about 3 minutes in total, including the first download of the raw data (a fresh copy downloaded from GitHub ran in about 2 minutes on 20 Dec 2026). Every table is reproduced identically; only the PDF figures differ, because they record the time they were made.

## Folder map

```
buan314-final-project-leach/
├── README.md              this page
├── run_all.R              master script: runs every numbered script in order
├── record_versions.R      records R and package versions in renv.lock
├── renv.lock              exact package versions, for renv::restore()
├── CLAUDE.md              standing rules given to the AI assistant
├── data/
│   ├── raw/               files exactly as downloaded; never edited (listings file not on GitHub)
│   └── processed/         cleaned data written by scripts/03_clean_data.R
├── scripts/               numbered scripts 00 to 15 (see table below)
├── documentation/         proposal, provenance, audit, cleaning plan, codebook, logs,
│                          exploration plan, interpretations, model expectations, postmortem
├── output/
│   ├── tables/            summary tables and model results (CSV and TXT)
│   ├── figures/           figures as PDF (LaTeX report) and PNG (images)
│   ├── run_report.md      written by run_all.R: run time and files written
│   └── overleaf_report.zip  the LaTeX report as one ZIP to upload to Overleaf (not on GitHub)
├── report/report.pdf      the static report, compiled in Overleaf
├── report/static/         LaTeX source of the report: main.tex, sections/, appendices/, references.bib,
│                          generated/ (numbers and tables written by script 13), figure colours
├── presentation/          empty; the presentation is no longer required
└── docs/                  the interactive HTML report and its data file (report_data.json)
```

## Scripts

Built from each script's header and the files it reads and writes. `run_all.R` runs them in this order, each in a fresh R session.

| Script | What it does | Reads | Writes |
|---|---|---|---|
| `00_figure_style.R` | Defines the shared figure style and a fixed, colour-vision-safe colour for every category; loaded by every figure script | nothing | `report/static/figure_colors.json`, `report/static/figure_colors.css` |
| `01_download_data.R` | Downloads the raw listings file and the data dictionary (or checks their fingerprints if already present) and records where they came from | Inside Airbnb website | `data/raw/listings.csv.gz`, `data/raw/InsideAirbnbDataDictionary.xlsx`, `documentation/data_provenance.md` |
| `02_audit_data.R` | Read-only audit: profiles every raw column and lists problems; changes nothing | `data/raw/` | `documentation/data_audit.md` |
| `03_clean_data.R` | Applies only the cleaning steps Kate approved, checking the row count after each step and stopping if it differs from the plan | `data/raw/listings.csv.gz` | `data/processed/listings_clean.rds`, `.csv`, `documentation/wrangling_log.md` |
| `04_codebook.R` | Writes one codebook row per variable, quoting the publisher's dictionary | processed data, data dictionary | `documentation/codebook.md` |
| `05_validate_data.R` | Runs 23 checks on the processed data and stops if any fails; changes nothing | processed data, codebook, wrangling log | nothing (prints PASS/FAIL) |
| `06_explore.R` | Summary table and regression for each of the 11 sub-questions, plus the correlation matrix and heat map | processed data, raw file (for the before/after correlation check) | `output/tables/q01_*` to `q11_*`, `correlation_*.csv`, `output/figures/correlation_heatmap.png` |
| `07_check_figure_style.R` | Sample figure of every colour and a colour-vision-deficiency check of the palette | `00_figure_style.R` | `output/figures/figure_style_*`, `output/tables/figure_style_colour_vision_check.csv` |
| `08_figures.R` | Finished report figures (Q6 line and scatter) | processed data | `output/figures/q06_*`, `output/tables/q06_figure_data.csv` |
| `09_model_price.R` | Part 8 price model: ordinary linear regression of price on six predictors, using all rows | processed data | `output/tables/model_price_*`, `output/figures/model_price_*` |
| `10_model_above_median.R` | Part 8 yes/no model: linear probability model of "costs more than similar listings" on six predictors, using all rows | processed data | `output/tables/model_yes_*`, `output/figures/model_yes_*` |
| `11_model_cases.R` | Predictions from both models for six scenario cases, flagging any value outside the data | processed data | `output/tables/model_case_predictions.csv` |
| `12_report_figures.R` | The four remaining report figures: price histogram (Q1), price by guests and room type (Q4), slopes alone vs full model (Q9), neighbourhood gaps alone vs full model (Q11) | processed data, `output/tables/` | `output/figures/q01_*`, `q04_price_by_guests_room_type*`, `q09_*`, `q11_*`, `output/tables/q04_figure_data.csv` |
| `13_report_tables.R` | Writes every number the report quotes as a LaTeX command, and the report's tables | `output/tables/`, `documentation/codebook.md`, `documentation/wrangling_log.md` | `report/static/generated/numbers.tex`, `report/static/generated/tables/*.tex` |
| `14_build_overleaf_zip.R` | Assembles the self-contained Overleaf project (LaTeX, figures, replication package), checks every figure, input, citation and number exists, and zips it | `report/static/`, `output/figures/`, scripts, processed data | `output/overleaf_report.zip` |
| `15_html_report_data.R` | Builds exactly the data each view of the interactive report needs (summaries, or a 5,000-listing sample where a view shows listings), with codebook labels and no listing IDs or coordinates, and checks one number per view against `output/tables/` | processed data, codebook, `output/tables/`, figure colours, `report/static/generated/numbers.tex` | `docs/report_data.json`, the data block inside `docs/index.html`, `output/tables/html_data_checks.csv`, steps H1 to H11 in `documentation/wrangling_log.md` |

## AI-use statement

I used Claude, an AI assistant made by Anthropic, through the Claude Code desktop app throughout this project. Claude wrote and ran the R scripts, built the tables and figures, and drafted documentation and parts of the reports, including the executive summary, the recommendations and this statement, at my request. It worked under the standing rules in [CLAUDE.md](CLAUDE.md): R only, no change to the raw data, no cleaning step without my approval, and ordinary linear regression as the only model.

I made the analytical decisions. I wrote the problem statements, chose which cleaning steps to apply, set the sub-questions, chose the predictors for each model, and wrote my own interpretation of the results, which Claude checked against the estimates and edited for accuracy. Where Claude proposed options, I approved or changed them before anything was applied to the data, and I reviewed the figures and the sections of the reports.

Every reference was checked against its DOI or a public page before it was cited, and one reference whose DOI did not match was dropped ([documentation/reference_checks.md](documentation/reference_checks.md)). Every number in the reports is written by a script, so it can be traced to the code that produced it. Every prompt I gave, with a one-line summary of what Claude did and the files it changed, is recorded in [documentation/prompt_log.md](documentation/prompt_log.md), and a reflection on what worked and what did not is in [documentation/postmortem.md](documentation/postmortem.md).

## Other documentation

| Document | Link |
|---|---|
| Data provenance | [documentation/data_provenance.md](documentation/data_provenance.md) |
| Data audit | [documentation/data_audit.md](documentation/data_audit.md) |
| Cleaning plan and decisions | [documentation/cleaning_plan.md](documentation/cleaning_plan.md) |
| Wrangling log | [documentation/wrangling_log.md](documentation/wrangling_log.md) |
| Codebook | [documentation/codebook.md](documentation/codebook.md) |
| Exploration plan | [documentation/eda_plan.md](documentation/eda_plan.md) |
| Interactive report plan | [documentation/interactive_plan.md](documentation/interactive_plan.md) |
| Interpretations | [documentation/interpretations.md](documentation/interpretations.md) |
| Model expectations | [documentation/model_expectations.md](documentation/model_expectations.md) |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
