# Wrangling Log

_Written by `scripts/01_download_data.R` (step 0) and `scripts/03_clean_data.R` (steps 1 to 16). Step numbers match `documentation/cleaning_plan.md`. Re-run `03_clean_data.R` to rebuild this file._

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 0 | Raw data downloaded into data/raw; nothing changed (no rows or columns dropped, filled or recoded) | Starting point for all later cleaning steps | 77,149 | 77,149 | scripts/01_download_data.R |
| 1 | Kept 17 columns: id, price, room_type, property_type, accommodates, bedrooms, beds, bathrooms_text, amenities, neighbourhood_cleansed, review_scores_rating, number_of_reviews, minimum_nights, maximum_nights, latitude, longitude, last_scraped. Dropped the other 73 (incl. 13 empty and the personal/host columns). | Keeps every variable in the problem statements plus a few for checking; keeps personal details out of the processed file (decision 1A; revised 18 Dec 2026 at Kate's request to add maximum_nights, latitude and longitude) | 77,149 | 77,149 | scripts/03_clean_data.R |
| 2 | No change: original column names kept | Kate's decision 2B | 77,149 | 77,149 | scripts/03_clean_data.R |
| 3 | Converted price from text (e.g. "$1,234.00") to a number in euros: 43,537 values converted, 33,612 missing. Numeric columns (accommodates, bedrooms, beds, review_scores_rating, number_of_reviews, minimum_nights, maximum_nights, latitude, longitude) set to numbers and last_scraped to a date; no values changed. | Price must be a number to compare or model it; the $ sign is an export artifact per the data dictionary (decision 3A) | 77,149 | 77,149 | scripts/03_clean_data.R |
| 4 | Dropped 33,612 listings with no price | Price is the outcome in every problem statement, so rows without it cannot be used (decision 4B) | 77,149 | 43,537 | scripts/03_clean_data.R |
| 5 | No change: 31 listings priced above 10,000 kept, price as listed | Kate's decision 5A | 43,537 | 43,537 | scripts/03_clean_data.R |
| 6 | Created bathrooms (number) from bathrooms_text: number in the text; any half-bath = 0.5; "No bathroom" = 0; blank = missing (42 missing) | The numeric bathrooms column in the raw file is empty; the problem statement uses number of bathrooms (decision 6A) | 43,537 | 43,537 | scripts/03_clean_data.R |
| 7 | Created bathroom_shared (TRUE/FALSE): TRUE when bathrooms_text contains "shared" (1,594 TRUE, 41,901 FALSE, 42 missing) | Keeps whether the bathroom is shared, which matters to a traveller (decision 7A) | 43,537 | 43,537 | scripts/03_clean_data.R |
| 8 | No change: 2 listings with more than 10 bathrooms kept, count as listed | Kate's decision 8A | 43,537 | 43,537 | scripts/03_clean_data.R |
| 9 | No change: listings with more bedrooms than guests (59) or more than 10 bedrooms (5) kept, count as listed | Kate's decision 9A | 43,537 | 43,537 | scripts/03_clean_data.R |
| 11-13 | Created amenity_count = number of items in the amenities list, counted as listed (median 30, max 110); the 48 empty lists set to missing | Problem statement uses number of amenities; an empty list is more likely not filled in than a real 0 (decisions 11A, 12A, 13B) | 43,537 | 43,537 | scripts/03_clean_data.R |
| 14 | No change: 7,433 listings with no rating kept, rating left missing (all have 0 reviews) | Kate's decision 14A | 43,537 | 43,537 | scripts/03_clean_data.R |
| 16 | Stored room_type (4 categories) and neighbourhood_cleansed (20) as categories; comparison groups Entire home/apt and Buttes-Montmartre (most common after step 4: Entire home/apt; Buttes-Montmartre) | Lets averages and regressions compare categories against a fixed group (decision 16A) | 43,537 | 43,537 | scripts/03_clean_data.R |
| save | Saved data/processed/listings_clean.rds and data/processed/listings_clean.csv (43,537 rows x 20 columns) | Processed data for analysis | 43,537 | 43,537 | scripts/03_clean_data.R |
