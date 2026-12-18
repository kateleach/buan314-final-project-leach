# Data Provenance

_This file is written by `scripts/01_download_data.R`. Do not edit it by hand; re-run the script._

## Files

| File | Downloaded from | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns |
|---|---|---|---|---|---|---|
| `data/raw/listings.csv.gz` | https://data.insideairbnb.com/france/ile-de-france/paris/2026-09-16/data/listings.csv.gz | 2026-12-18 13:58:42 PST (2026-12-18 21:58:42 UTC) | 40,346,610 | `3285e5096c1869a684d5e65eb38526f07aa16bdc41cd76686feba8a2b78bd019` | 77,149 | 90 |
| `data/raw/InsideAirbnbDataDictionary.xlsx` | https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/export?format=xlsx | 2026-12-18 13:58:44 PST (2026-12-18 21:58:44 UTC) | 33,452 | `4597f112b160d8a48fffcce8cf4ac0559830f3a98b8d9d9e0cbfc5ab7ba70f78` | n/a | n/a |

## Provenance fields

Each field gives what is recorded and the publisher's sentence that supports it, with the page address. Publisher pages were read on 18 December 2026. Anything the publisher's pages do not support is marked **UNVERIFIED**.

| Field | What is recorded | Support (publisher's words and where) |
|---|---|---|
| Source and publisher | **Data set:** Inside Airbnb, Paris, Île-de-France, France, "Detailed Listings data" (`listings.csv.gz`). **Publisher:** Inside Airbnb, a project stewarded by the not-for-profit Housing Justice Data Lab (HJDL). **Collected by:** Inside Airbnb. | Landing page lists "Paris, Île-de-France, France" with "listings.csv.gz — Detailed Listings data" (https://insideairbnb.com/get-the-data/). "Inside Airbnb is an independent, mission-driven project that collects, processes and publishes data" (https://insideairbnb.com/data-policies/). "a not-for-profit named the Housing Justice Data Lab (HJDL) was founded to continue to steward the Inside Airbnb project" (https://insideairbnb.com/about/). |
| Address and date | **Landing page:** https://insideairbnb.com/get-the-data/. **File:** https://data.insideairbnb.com/france/ile-de-france/paris/2026-09-16/data/listings.csv.gz. **Data dictionary:** https://docs.google.com/spreadsheets/d/1iWCNJcSutYqpULSQHlNyGInUvHg2BoUGoNRIGa6Szc4/edit?gid=1322284596#gid=1322284596. **Downloaded:** 2026-12-18 13:58:42 PST (2026-12-18 21:58:42 UTC) (data file); 2026-12-18 13:58:44 PST (2026-12-18 21:58:44 UTC) (dictionary). | The file address is the link under "Paris, Île-de-France, France" on the landing page (https://insideairbnb.com/get-the-data/). The dictionary is the "View the Data Dictionary" link on the same page. Download times are recorded by this script. |
| Version | **Release date shown by the publisher:** 16 September, 2026. **Scrape dates in the file:** 2026-09-17 to 2026-09-24 (`last_scraped`). **Data dictionary:** sheet "listings.csv detail v4.7", version 4.7, introduced 2026-03-01. | Landing page shows "Paris, Île-de-France, France / 16 September, 2026" (https://insideairbnb.com/get-the-data/). The file address contains `2026-09-16`. Dictionary: `last_scraped` = "UTC. The date and time this listing was \"scraped\"." Which dictionary version applies to this release: **UNVERIFIED** (the dictionary does not say). |
| License and citation | **License:** CC BY 4.0. **Terms:** "Do not republish the data. We think this site provides the best context for the data." **Suggested citation (publisher's form, adapted to Paris as the publisher asks):** Inside Airbnb. (2026). *Paris Airbnb listings data, September 2026* [Data set]. Housing Justice Data Lab. https://insideairbnb.com/get-the-data/ **Short credit for charts:** Source: Inside Airbnb, Paris, September 2026. | "Inside Airbnb's publicly downloadable datasets are currently made available under the Creative Commons Attribution 4.0 International (CC BY 4.0) licence." Template: "Inside Airbnb. (2026). New York City Airbnb listings data, September 2026 [Data set]. Housing Justice Data Lab. https://insideairbnb.com/get-the-data/" and "Please adapt this citation to identify the location, collection date(s) and specific dataset(s) used". Chart example: "Source: Inside Airbnb, New York City, September 2026." (all https://insideairbnb.com/data-policies/) |
| How obtained | **Scripted download** by `scripts/01_download_data.R`; no click-through or sign-in was needed. The script downloads once and skips files already present with a matching checksum. Raw files are kept out of the Git repository. | "If you are writing data analysis scripts, download the data once, not each time you run your analysis." and "Do not republish the data." (https://insideairbnb.com/data-policies/) |
| File facts | `listings.csv.gz`: 40,346,610 bytes, SHA-256 `3285e5096c1869a684d5e65eb38526f07aa16bdc41cd76686feba8a2b78bd019`, 77,149 rows × 90 columns as downloaded (all read as text; 0 parse problems). `InsideAirbnbDataDictionary.xlsx`: 33,452 bytes, SHA-256 `4597f112b160d8a48fffcce8cf4ac0559830f3a98b8d9d9e0cbfc5ab7ba70f78`. | Measured by this script; see the Files table above. |
| What it covers | **One row:** one Airbnb listing. **Place:** Paris; each listing's neighbourhood is assigned from its coordinates. **Period:** a snapshot of listings at the time of the scrape (scrape dates 2026-09-17 to 2026-09-24). **Population:** listings found by searching the city on Airbnb, plus listings seen in a scrape in the previous 65 days and confirmed still available. Values of `source` in this file: (blank): 44,105; previous scrape: 33,044. What a blank `source` means: **UNVERIFIED**. Whether this is every Paris listing on Airbnb: **UNVERIFIED**. **How collected:** compiled from public information on the Airbnb website, then verified, cleansed, analysed and aggregated by Inside Airbnb. | Dictionary: `id` = "Airbnb's unique identifier for the listing"; `neighbourhood_cleansed` = "The neighbourhood as geocoded using the latitude and longitude against neighborhoods as defined by open or public digital shapefiles."; `source` = "\"neighbourhood search\" means that the listing was found by searching the city, while \"previous scrape\" means that the listing was seen in another scrape performed in the last 65 days, and the listing was confirmed to be still available on the Airbnb site." "The data presented here is a snapshot of listings available at a particular time." "The data utilizes public information compiled from the Airbnb web-site including the availability calendar for 365 days in the future, and the reviews for each listing. Data is verified, cleansed, analyzed and aggregated." (https://insideairbnb.com/data-assumptions/) |
| Known limits | (1) Locations are shifted up to 150 m from the real address. (2) Listings can be deleted, so the file is one point in time. (3) Booked and blocked nights are not told apart in calendars. (4) Some hosts do not keep calendars up to date. (5) Inside Airbnb does not take responsibility for the accuracy of what Airbnb shows. (6) `price` is in local currency (euros for Paris) and carries a stray "$" sign. (7) Definitions change over time: the dictionary has 4 sheets for the detailed listings file (listings.csv detail v4.7, listings.csv detail v4.3, listings.csv detail v4, listings.csv detail v3). (8) 15 columns in this file are not listed in dictionary 4.7: `host_profile_id`, `host_profile_url`, `hosts_time_as_user_years`, `hosts_time_as_user_months`, `hosts_time_as_host_years`, `hosts_time_as_host_months`, `price_quote_checkin_date`, `price_quote_checkout_date`, `price_quote_total_price`, `price_quote_price_per_night`, `price_quote_raw`, `availability_eoy`, `number_of_reviews_ly`, `estimated_occupancy_l365d`, `estimated_revenue_l365d`. (9) 33,612 of 77,149 listings (43.6%) have no `price`; the publisher does not explain why: **UNVERIFIED**. | "the location for a listing on the map, or in the data will be from 0-450 feet (150 metres) of the actual address." "Listings can be deleted in the Airbnb platform." "The Airbnb calendar for a listing does not differentiate between a booked night vs an unavailable night". "Some hosts might not keep their calendar updated". "Accuracy of the information compiled from the Airbnb site is not the responsibility of Inside Airbnb." (all https://insideairbnb.com/data-assumptions/). Dictionary: `price` = "daily price in local currency. NOTE: the $ sign is a technical artifact of the export, please ignore it". The publisher's Paris page shows prices in euros: "€223 price/night" (https://insideairbnb.com/paris/). |

## Row count check

| Source | Rows |
|---|---|
| `data/raw/listings.csv.gz` as read by this script | 77,149 |
| Stated on the publisher's landing page (https://insideairbnb.com/get-the-data/) | not stated |
| Stated on the publisher's Paris "Explore" page (https://insideairbnb.com/paris/, linked from the landing page), read 18 Dec 2026 | 77,149 ("out of 77,149 listings") |

## Fields marked UNVERIFIED

| Item | Where to look to settle it |
|---|---|
| Which data dictionary version applies to this 16 September 2026 release | Compare column names with each dictionary sheet; or ask Inside Airbnb (info@insideairbnb.com, listed at https://insideairbnb.com/about/). |
| Whether the file holds every Paris listing on Airbnb (completeness) | Ask Inside Airbnb; check reports in the Inside Airbnb Library (https://insideairbnb.com/). |
| Why some listings have no price | The dictionary's `price` row and https://insideairbnb.com/data-assumptions/ say nothing on this; ask Inside Airbnb. |
| What a blank `source` means (the dictionary lists only "neighbourhood search" and "previous scrape") | The `source` row of the data dictionary; ask Inside Airbnb. |

## Manual steps

None. Both files are downloaded by the script without a click-through or sign-in.

## Notes

- The data dictionary is a Google Sheet. The script saves Google's .xlsx export of it under the name Google gives the download. Because Google builds the export when asked, a fresh download can have a different checksum even if the content is unchanged; the copy recorded above is the one used.
- Parse problems reported when reading the data file: 0.
