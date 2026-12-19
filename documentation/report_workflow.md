# Proposed workflow: LaTeX research report for Overleaf

_Proposed 19 Dec 2026. Nothing in this plan has been built yet. Decisions marked **Kate decides** need your answer before or during the build._

## 1. Goal and the deliverable

The goal is one self-contained ZIP file, `overleaf_report.zip`. You upload it to Overleaf (New Project → Upload Project), and it compiles to the PDF report with no changes. The ZIP holds:

- the LaTeX source (`main.tex` and one file per section);
- the bibliography (`references.bib`), every entry checked by DOI or a public web address;
- every figure and table, made by the numbered R scripts (no screenshots, nothing typed by hand);
- a replication package: the R code, the processed data, `renv.lock` and a short README, so a reader can re-create every number.

## 2. Guiding principles

1. **No number is typed by hand.** A new script writes every number the text uses into `numbers.tex` as a LaTeX command (for example `\PriceRsq` prints 0.2604). It also writes every table as a `.tex` file. If the data or a model changes, re-running `run_all.R` updates the report.
2. **Figures come from the scripts.** The report uses the files in `output/figures/` (the CLAUDE.md rule). The report folder gets copies, made by a script.
3. **Kate's voice and decisions.** I draft sections from documentation you have already approved (`proposal.md`, `cleaning_plan.md`, `interpretations.md`, `model_expectations.md`). The executive summary, findings and recommendations depend on your conclusions, so I write them only from what you have stated, then you review them. I won't invent a conclusion.
4. **Every reference is checked before it goes in.** No reference is cited from memory alone.
5. **The ZIP must compile on Overleaf's free plan.** That means standard packages only, pdfLaTeX, and figures small enough to compile within the time limit.

## 3. Folder layout (inside the repository)

```
report/static/
├── main.tex                 title page, preamble, \input of each section, appendices
├── sections/                01_business_problem.tex … 08_next_steps.tex, exec_summary.tex
├── appendices/              A_codebook.tex, B_wrangling_log.tex, C_ai_use.tex
├── generated/               written by scripts, never edited by hand:
│   ├── numbers.tex          one \newcommand per number quoted in the text
│   └── tables/*.tex         key variables, cleaning steps, model estimates, confusion table, cases
├── figures/                 copies of the output/figures PDFs/PNGs the report uses
├── references.bib
└── replication/             scripts/, run_all.R, renv.lock, processed .rds, README
```

## 4. New scripts (added to `run_all.R`)

| Script | What it will do |
|---|---|
| `12_report_figures.R` | Builds the four figures from the chosen set that don't exist yet (Q1 histogram, Q4 guests by room type, Q9 slopes alone vs together, Q11 neighbourhoods alone vs together), in the project style. |
| `13_report_tables.R` | Writes `numbers.tex` and the LaTeX tables, reading only the saved tables in `output/tables/` and the processed data. Tables are written as plain `tabular`/`booktabs` code, so no extra R package is needed. |
| `14_build_overleaf_zip.R` | Copies the figures, tables, LaTeX source and replication files into one folder, checks that every `\includegraphics`, `\input` and `\cite` points to something that exists, and zips it to `output/overleaf_report.zip`. |

## 5. Section-by-section plan (your course outline)

| Section | Content and source | Figures / tables |
|---|---|---|
| Title page | Title, Kate Leach, BUAN 314-370, date, GitHub address, interactive report address (placeholder until built). **No recording line**, since the recording is no longer required. | |
| Executive summary (≤ 250 words) | Problem, data, three main findings with numbers, what the models can and cannot predict, recommendation. A word count check is built in. **Kate decides** the three findings and the recommendation. | |
| 1. Business problem | Setting, decision-maker (international traveller), all three statements from `proposal.md`, and which two the report takes up. | |
| 2. Data | Provenance paragraph (Inside Airbnb, 16 Sep 2026, CC BY 4.0), one row = one listing, 77,149 raw → 43,502 processed, coverage (20 arrondissements). | Table 1: key variables (from the codebook) |
| 3. Preparing the data | The cleaning steps that matter, each with its reason and row effect (no price −33,612; over €10,000 −31; maximum nights −4). | Table 2: cleaning steps and row counts |
| 4. Exploratory analysis | Organized by sub-question (Q1–Q11), using the chosen figure set; each figure numbered, captioned, referred to in the text and followed by what it shows with numbers. Ends with the correlation heat map. | Figures: Q1, Q4, Q6 line, Q6 scatter, Q9, Q11, heat map |
| 5. Predictive models | 5.1 Price regression; 5.2 linear probability model. For each: target, predictors and why, fitted equation (typeset as a formula), what each slope means, fit (R², RMSE / share correct), scenario predictions. For the yes/no model: classification table and share outside 0–1. | Estimates tables, confusion table, scenario table, the 3 model figures |
| 6. Findings and recommendations | Answer to the descriptive statement, what the models add, what the traveller should do or look at next. **Kate decides** the recommendations. | |
| 7. Limitations | Coverage (one snapshot, listings without a price dropped), who is missing (7,414 unrated listings), measurement (amenity counts, calendar snapshot), description is not cause, both models judged on the rows used to fit them. | |
| 8. Next steps | Testing on held-out data in BUAN 381; the prescriptive statement restated as decision / objective / constraint / data needed. | |
| References | Data citation, literature, software (R, packages). | |
| Appendices | A: codebook (from `codebook.md`); B: wrangling log; C: AI-use statement. | Long tables |

### Formulas

Both fitted equations are typeset from `numbers.tex`, along with the general model forms:

- price: $\widehat{\text{price}} = \beta_0 + \beta_1\,\text{guests} + \dots + \sum_k \gamma_k\,\text{neighbourhood}_k + \sum_j \delta_j\,\text{room type}_j$
- linear probability model: $\widehat{P}(\text{above similar median}=1) = \alpha_0 + \alpha_1\,\text{days available} + \dots$
- the fit measures (R², RMSE, share classified correctly).

## 6. Literature review and reference checks

The literature review will be a short subsection in Section 1 (about 4 to 6 paragraphs). It covers hedonic pricing (price as the sum of what a listing's features are worth), what earlier studies found about Airbnb prices (size, location, ratings, host features), and why a linear probability model is a reasonable first pass for a yes/no target.

**How each reference is checked:**
1. Look up the DOI at doi.org / Crossref, and confirm the title, authors, year, journal, volume and pages.
2. If there is no DOI (books, software, the data), confirm a public page: the publisher's page, CRAN or the Inside Airbnb page.
3. Record the check in `documentation/reference_checks.md`: reference, DOI or URL, date checked, what was confirmed.
4. Drop anything that can't be confirmed. Nothing goes into `references.bib` until step 3 is done.

**Candidates to check** (from my knowledge; none confirmed yet):
- Rosen (1974), hedonic prices, *Journal of Political Economy*
- Wang & Nicolau (2017), price determinants of Airbnb listings in 33 cities, *International Journal of Hospitality Management*
- Gibbs et al. (2018), hedonic pricing model for Airbnb listings, *Journal of Travel & Tourism Marketing*
- Teubner, Hawlitschek & Dann (2017), price determinants on Airbnb
- Machado, Oliveira & Fernandes (2009), colour-vision simulation (used for the palette check)
- Okabe & Ito, colour-universal design palette
- Wooldridge, *Introductory Econometrics* (linear probability model)
- R Core Team; Wickham, *ggplot2*; Inside Airbnb (data); Ushey & Wickham, renv

## 7. Replication package

- **Included:** `scripts/`, `run_all.R`, `record_versions.R`, `renv.lock`, `data/processed/listings_clean.rds` (2.9 MB), the data dictionary, a README.
- **Not included:** the raw `listings.csv.gz`, because it has host personal information and the publisher asks not to republish it (the scripts download it); and `listings_clean.csv` (29.6 MB), because the `.rds` holds the same data at a tenth of the size. **Kate decides** whether to add the CSV anyway.
- LaTeX ignores the `replication/` folder, so it doesn't slow the compile.

## 8. Build order

1. You approve this plan and the decisions below.
2. Build the four missing figures (`12_report_figures.R`); you review them using the same four-question check as Figure 6.
3. Write `13_report_tables.R` (numbers and tables).
4. Check references and write the literature review; save `reference_checks.md`.
5. Draft Sections 1–5 and 7–8 and the appendices from the approved documentation.
6. You give your three main findings and recommendations; I draft the executive summary and Section 6 from them, and you review them.
7. Build the ZIP (`14_build_overleaf_zip.R`) and test-compile it (see Section 9).
8. You upload it to Overleaf and confirm it compiles; then commit and push.

## 9. How the compile is checked before you upload

There's no LaTeX program on your laptop yet (`pdflatex` isn't installed; the R package `tinytex` is installed, but the TeX program it manages isn't). Two options:
- **A (recommended):** I install TinyTeX (about 250 MB, through `tinytex::install_tinytex()`) so I can compile the ZIP on your laptop and find every error before you upload. **This needs your approval** (CLAUDE.md: ask before installing software).
- **B:** skip the local compile; you upload to Overleaf, and send me any errors it shows.

Either way, before you upload, `14_build_overleaf_zip.R` checks that every figure, table and citation the text uses is in the ZIP.

## 10. Overleaf limits to respect

- **Compile time:** the free plan has a short compile time limit. Three figures (the two price-model plots and the Q6 scatter) are 1.3 to 1.6 MB PDFs, because they draw tens of thousands of points. In the report they'll use the 300-dpi PNG versions, which compile much faster and look the same in print.
- **Size:** the ZIP should stay well under Overleaf's upload limits; expected size is 5 to 8 MB.
- **Packages:** only standard ones that Overleaf has: `graphicx`, `booktabs`, `amsmath`, `hyperref`, `natbib` (or `biblatex`), `longtable`, `geometry`, `caption`, `float`, `siunitx`.

## 11. Decisions for Kate

1. **Which two problem statements does the report take up?** Recommended: **descriptive and predictive** (the analysis and both models answer those; the prescriptive one goes in Next steps).
2. **Local compile check:** install TinyTeX (A) or not (B)?
3. **Replication data:** `.rds` only (recommended) or the CSV too?
4. **Citation style:** APA author-year (recommended for business courses) or numbered?
5. **Later, during the build:** your three main findings and your recommendations.

## 12. Decisions made (19 Dec 2026)

1. The report takes up the **descriptive and predictive** problem statements; the prescriptive one goes in Next steps.
2. Replication data: the processed **.rds only** (not the 29.6 MB CSV).
3. Citation style: **APA author-year**.
4. No local LaTeX install: **Kate uploads the ZIP to Overleaf** and sends any compile errors.
