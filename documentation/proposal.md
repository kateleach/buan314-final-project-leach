# Proposal: Problem Statements and Viability Scorecard

**Data source:** Inside Airbnb, Paris, Île-de-France, France — detailed listings file `listings.csv.gz` (release dated 16 September 2026; listings scraped 17–24 September 2026). 77,149 rows × 90 columns.

## Problem statements

| Type | Problem statement | Target / outcome | Unit of analysis (one row) |
|---|---|---|---|
| Descriptive | For an international traveler wanting to find an Airbnb to stay in Paris, how does nightly price (in euros) differ across number of amenities, bedrooms, bathrooms, guest capacity, neighborhood and rating for Paris Airbnb listings from September 2026 (where each row is one listing), so that travelers know which features really come with higher prices and what is worth paying more for? | Nightly price (`price`) | One listing (`id`) |
| Predictive | For an international traveler looking at listing before booking an Airbnb for their stay in Paris, what is the predicted price per night (in euros) based on the number of amenities, bedrooms, bathrooms, guest capacity, neighborhood, and rating, using Paris Airbnb's listings from September 2026 (where each row is one listing). And does the listing cost more than the median for listings with the same guest count, neighborhood and room type, so that the traveler can avoid paying more than similar listings? | Numeric: nightly price (`price`). Yes/no: listing costs more than the median for the same `accommodates` × `neighbourhood_cleansed` × `room_type`, built as `above_similar_median` in cleaning step 22 (18 Dec 2026). | One listing (`id`) |
| Prescriptive | For an international traveler looking to stay in Paris, which listing should they book to get the highest rating and most amenities per euro, staying within a set nightly budget (for example, 150 euros), their guest count, and their must-have amenities, using Paris Airbnb listings from September 2026 (where each row is one listing), so they get the most comfort for their money without overpaying? | Rating and amenities per euro, within budget, guest count and must-have amenities | One listing (`id`) |

> Note: all three statements now say "September 2026" to match the data (prescriptive updated 18 Dec 2026 at Kate's request).

## Data source shortlist (searched 30 Nov 2026)

| Rank | Name | Original publisher | Page opened | Format | One row = | License | Data dictionary | What it lacks |
|---|---|---|---|---|---|---|---|---|
| 1 (chosen) | Inside Airbnb, Paris detailed listings | Inside Airbnb (Housing Justice Data Lab) | https://insideairbnb.com/get-the-data/ | CSV, compressed (`listings.csv.gz`) | One listing | CC BY 4.0 | Yes (Google Sheet linked from the page) | Square footage; only the last 12 months are free |
| 2 | Airbnb prices in European cities (Paris weekdays/weekends) | Kristóf Gyódi and Łukasz Nawaro, University of Warsaw, on Zenodo | https://zenodo.org/record/4446043 | CSV | One Airbnb offer (not stated outright) | CC BY 4.0 | Yes (descriptions on the page) | Bathrooms, amenities and neighbourhood names; price is the total for 2 people for 2 nights, not nightly |

Left out: Hugging Face "kraina/airbnb" (a re-upload of the Zenodo files), the Apur February 2021 page (a PDF map only), and the Maven Analytics Paris project (a write-up with no download).

## Viability scorecard

| # | Criterion | Score (pass / concern / fail) | Evidence | What would resolve it |
|---|---|---|---|---|
| 1 | Access | Pass | Free download from https://insideairbnb.com/get-the-data/ with no sign-in or payment. Downloaded by Kate on 30 Nov 2026. | — |
| 2 | License | Pass | "Inside Airbnb's publicly downloadable datasets are currently made available under the Creative Commons Attribution 4.0 International (CC BY 4.0) licence." The same page says: "Do not republish the data." (https://insideairbnb.com/data-policies/) | Repository carries a download script instead of the raw file (Part 4). |
| 3 | Relevance | Pass | Outcome and numeric target: `price`. Yes/no target: costs more than the median for similar listings, derivable from `price`, `accommodates`, `neighbourhood_cleansed`, `room_type`. Drivers: `amenities`, `bedrooms`, `bathrooms_text`, `accommodates`, `review_scores_rating`, `minimum_nights`, `room_type`, `neighbourhood_cleansed`. All rows scraped 17–24 Sept 2026, matching the "September 2026" wording. | — |
| 4 | Granularity | Pass | One row = one listing. `id` = "Airbnb's unique identifier for the listing". 0 duplicated ids in 77,149 rows. | — |
| 5 | Size | Pass | 77,149 listings (43,537 with a price). File is 40 MB compressed and opens in R on a laptop. Of 515 comparison groups (guest count × neighborhood × room type), 86 hold one listing and 192 hold four or fewer (388 listings, 0.9%). | — |
| 6 | Variable mix | Pass | Numeric: price, bedrooms, accommodates, review_scores_rating, minimum_nights (plus amenity count and bathrooms, which must be derived from text). Categorical: `room_type` (4 values), `neighbourhood_cleansed` (20). Two-category: costs more than the median for similar listings (yes/no), or existing columns such as `host_is_superhost` (17,494 TRUE / 59,655 FALSE). | — |
| 7 | Correlation | Pass | Price: `accommodates` r = 0.23 (n = 43,537), bathrooms 0.22, bedrooms 0.22. Costs more than the median for similar listings (yes/no): `availability_30` r = 0.22 (n = 43,537). `price_quote_price_per_night` (r = 1.00) excluded as an exact copy of price. | — |
| 8 | Documentation | Concern | Publisher data dictionary exists, but `review_scores_rating` and `amenities` have no description, and 15 file columns are not listed in the dictionary sheet v4.3. | Done: `review_scores_rating` and `amenities` have a definition based on the observed values, approved by Kate and marked as Kate's in `documentation/codebook.md`. None of the 15 unlisted columns is in the processed data. |
| 9 | Provenance | Pass | Inside Airbnb, founded 2015 by Murray Cox, now stewarded by the not-for-profit Housing Justice Data Lab (https://insideairbnb.com/about/). "The data utilizes public information compiled from the Airbnb web-site" (https://insideairbnb.com/data-assumptions/). Downloaded from the original publisher. | — |
| 10 | Privacy and ethics | Pass (after dropping the host columns) | The raw file contains `host_name` (10,754 distinct names), `host_about`, `host_location`, host and picture URLs, and `latitude`/`longitude`. Cleaning step 1 (`scripts/03_clean_data.R`) keeps 18 columns and drops the other 72, including every host column, so no host identifier is in the processed data. `latitude`/`longitude` are kept; the publisher shifts them by up to 150 m from the real address. Scored "Fail as downloaded" before cleaning; re-scored Pass on 20 Dec 2026. | Resolved: host columns dropped in cleaning step 1. Instructor confirmed on 7 Dec 2026 that the data source is acceptable. |
| 11 | Room to grow | Pass | Traveler controls budget (`price`), guest count (`accommodates`), must-have amenities (`amenities`) and which listing to book (`id`). Date-specific availability could be joined from `calendar.csv.gz` by `id`. | — |

## Recommendation

**Go**, with two conditions: exclude host identifiers on import, and define the columns the dictionary leaves blank. Both are done (cleaning step 1 and the codebook). Instructor approved the data source on 7 Dec 2026.
