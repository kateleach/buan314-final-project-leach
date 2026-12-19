# Paris AirBnB Analysis

**Author:** Kate Leach
**Course:** BUAN 314-370

An exploratory data analysis in R of Paris Airbnb listings (Inside Airbnb, September 2026 snapshot), built to be fully reproducible.

## Deliverables

| Deliverable | Link |
|---|---|
| Interactive report | _[link to come]_ |
| Static report (PDF) | _[link to come]_ |
| Presentation slides | _[link to come]_ |
| Presentation recording (video) | _[link to come]_ |
| Proposal and viability scorecard | [documentation/proposal.md](documentation/proposal.md) |
| Data provenance | [documentation/data_provenance.md](documentation/data_provenance.md) |
| Data audit | [documentation/data_audit.md](documentation/data_audit.md) |
| Codebook | [documentation/codebook.md](documentation/codebook.md) |
| Wrangling log | [documentation/wrangling_log.md](documentation/wrangling_log.md) |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md) |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |

## How to run it

_[Instructions to come once the scripts are written.]_

## Folder layout

```
buan314-final-project-leach/
├── README.md              this page
├── CLAUDE.md              standing rules for Claude Code
├── data/
│   ├── raw/               files exactly as downloaded; never edited
│   └── processed/         analysis-ready files written by the scripts
├── documentation/         proposal, provenance, audit, codebook, logs, postmortem
├── scripts/               numbered scripts, run in order by one master script
├── output/
│   ├── tables/            summary tables
│   └── figures/           figures for the reports
├── report/static/         LaTeX source for Overleaf, and the compiled PDF
├── presentation/          slides and the link to the recording
└── docs/index.html        the interactive report (served by GitHub Pages)
```

## Data and license

Data: Inside Airbnb, Paris, Île-de-France, France (https://insideairbnb.com/get-the-data/), licensed CC BY 4.0.

Citation: Inside Airbnb. (2026). *Paris Airbnb listings data, September 2026* [Data set]. Housing Justice Data Lab. https://insideairbnb.com/get-the-data/

- `data/processed/listings_clean.csv` and `.rds` are shared here so the cleaned data can be inspected directly. They are **modified** from the original: see [documentation/wrangling_log.md](documentation/wrangling_log.md) for every change. License: CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/).
- `data/raw/InsideAirbnbDataDictionary.xlsx` is the publisher's data dictionary, unmodified.
- **The raw listings file is not stored here because it contains personal information about hosts** (names, profile text and profile links). It is available only from Inside Airbnb: run `scripts/01_download_data.R` to download it, and its checksum in [documentation/data_provenance.md](documentation/data_provenance.md) confirms it is the same file.
