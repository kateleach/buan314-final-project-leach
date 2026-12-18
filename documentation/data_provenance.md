# Data Provenance

_This file is written by `scripts/01_download_data.R`. Do not edit it by hand; re-run the script._

## Files

| File | Downloaded from | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns |
|---|---|---|---|---|---|---|
| `data/raw/listings.csv.gz` | https://data.insideairbnb.com/france/ile-de-france/paris/2026-09-16/data/listings.csv.gz | 2026-12-18 13:58:42 PST (2026-12-18 21:58:42 UTC) | 40,346,610 | `3285e5096c1869a684d5e65eb38526f07aa16bdc41cd76686feba8a2b78bd019` | 77,149 | 90 |
| `data/raw/InsideAirbnbDataDictionary.xlsx` | https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/export?format=xlsx | 2026-12-18 13:58:44 PST (2026-12-18 21:58:44 UTC) | 33,452 | `4597f112b160d8a48fffcce8cf4ac0559830f3a98b8d9d9e0cbfc5ab7ba70f78` | n/a | n/a |

## Source

| Item | Detail |
|---|---|
| Data set | Inside Airbnb, Paris, Île-de-France, France — detailed listings (`listings.csv.gz`) |
| Publisher | Inside Airbnb, stewarded by the not-for-profit Housing Justice Data Lab (https://insideairbnb.com/about/) |
| Collected by | Inside Airbnb, founded in 2015 by Murray Cox (https://insideairbnb.com/about/) |
| How collected | "The data utilizes public information compiled from the Airbnb web-site" (https://insideairbnb.com/data-assumptions/) |
| Landing page | https://insideairbnb.com/get-the-data/ |
| Snapshot date on landing page | 16 September, 2026 |
| Data dictionary (as published) | https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/edit?gid=1322284596#gid=1322284596 |
| License | Creative Commons Attribution 4.0 International (CC BY 4.0) (https://insideairbnb.com/data-policies/) |
| Redistribution | The publisher asks: "Do not republish the data." Raw files are therefore not stored in the Git repository; this script downloads them. |
| Citation | Inside Airbnb. Paris, Île-de-France, France: listings.csv.gz, 16 September 2026. https://insideairbnb.com/get-the-data/ (CC BY 4.0). |

## Row count check

| Source | Rows |
|---|---|
| `data/raw/listings.csv.gz` as read by this script | 77,149 |
| Stated on the publisher's landing page | not stated |

## Manual steps

None. Both files are downloaded by the script without a click-through or sign-in.

## Notes

- The data dictionary is a Google Sheet. The script saves Google's .xlsx export of it under the name Google gives the download. Because Google builds the export when asked, a fresh download can have a different checksum even if the content is unchanged; the copy recorded above is the one used.
- Parse problems reported when reading the data file: 0.
