# Data Audit (raw data before cleaning)

_Written by `scripts/02_audit_data.R`. Read-only: nothing was fixed, dropped or saved as a new data file. Re-run the script to rebuild this file._

**File:** `data/raw/listings.csv.gz`, 77,149 rows × 90 columns. **Definitions from:** data dictionary sheet "listings.csv detail v4.3". **One row:** one listing (`id`).

"Missing" counts empty cells. "Row" in the examples is the line number in the file, counting the header as line 1. Values of personal or identifying columns (host details, listing names and descriptions, URLs, licence numbers, coordinates) are not written here.

## Problems found

| # | Category | Problem | Count |
|---|---|---|---|
| 1 | Duplicated identifiers | `id` appears more than once | 0 |
| 2 | Duplicated identifiers | Different `id`s with identical property_type, room_type, bedrooms, beds, amenities and price | 3,548 |
| 3 | Impossible or implausible values | `amenities` list is empty (`[]`) | 120 |
| 4 | Impossible or implausible values | `price` is 0 or below | 0 |
| 5 | Impossible or implausible values | `price` above 10,000 per night (threshold proposed for you to judge) | 31 |
| 6 | Impossible or implausible values | `accommodates` is 0 | 0 |
| 7 | Impossible or implausible values | More bedrooms than guests (`bedrooms` > `accommodates`) | 179 |
| 8 | Impossible or implausible values | `beds` is 0 | 0 |
| 9 | Impossible or implausible values | `minimum_nights` above 365 (more than a year) | 14 |
| 10 | Impossible or implausible values | `minimum_nights` greater than `maximum_nights` | 2 |
| 11 | Impossible or implausible values | A `review_scores_*` value outside 0 to 5 | 0 |
| 12 | Impossible or implausible values | `review_scores_rating` is exactly 0 (lowest possible) | 3 |
| 13 | Impossible or implausible values | An availability count outside its window (e.g. `availability_30` above 30) | 0 |
| 14 | Impossible or implausible values | More reviews in the last 12 months than in total | 0 |
| 15 | Impossible or implausible values | More than 10 bathrooms in `bathrooms_text` | 8 |
| 16 | Categories spelled more than one way | Checked 24 category columns (ignoring capitals, accents, spaces and punctuation): no value spelled more than one way. Columns checked: `last_scraped`, `source`, `host_since`, `host_response_time`, `host_response_rate`, `host_acceptance_rate`, `host_is_superhost`, `host_total_listings_count`, `host_verifications`, `host_has_profile_pic`, `host_identity_verified`, `neighbourhood`, `neighbourhood_cleansed`, `neighbourhood_group_cleansed`, `property_type`, `room_type`, `bathrooms`, `bathrooms_text`, `price_quote_checkin_date`, `price_quote_checkout_date`, `calendar_updated`, `has_availability`, `calendar_last_scraped`, `instant_bookable` | 0 |
| 17 | Categories spelled more than one way | `amenities`: 1,015 of 8,126 distinct amenity names are variant spellings of another (different capitals, spaces or stray symbols), e.g. "Refrigerator" vs ". refrigerator" vs "? refrigerator"; "Shampoo" vs "- shampoo" vs ". shampoo"; "Oven" vs "- oven" vs ". oven"; "Body soap" vs ". body soap" vs "- body soap" | 2,118 |
| 18 | Dates outside the stated period | `last_scraped` outside September 2026 (16 to 30 Sep) | 0 |
| 19 | Dates outside the stated period | `last_scraped` later than the release date shown by the publisher (16 Sep 2026) | 77,149 |
| 20 | Dates outside the stated period | `host_since` later than the listing's own `last_scraped` | 0 |
| 21 | Dates outside the stated period | `first_review` later than the listing's own `last_scraped` | 0 |
| 22 | Dates outside the stated period | `last_review` later than the listing's own `last_scraped` | 0 |
| 23 | Dates outside the stated period | `first_review` later than `last_review` | 0 |
| 24 | Columns stored as the wrong type | `price` is text with a "$" sign and commas (should be a number) | 43,537 |
| 25 | Columns stored as the wrong type | 13 columns are completely empty in every row: `neighborhood_overview`, `host_since`, `host_response_time`, `host_response_rate`, `host_acceptance_rate`, `host_thumbnail_url`, `host_neighbourhood`, `host_total_listings_count`, `neighbourhood`, `neighbourhood_group_cleansed`, `bathrooms`, `calendar_updated`, `instant_bookable` | 13 |
| 26 | Columns stored as the wrong type | 4 yes/no columns stored as the letters "t"/"f": `host_is_superhost`, `host_has_profile_pic`, `host_identity_verified`, `has_availability` | 4 |
| 27 | Columns stored as the wrong type | `amenities` is one text field holding a list (count of amenities must be derived) | 77,149 |
| 28 | Columns stored as the wrong type | `bathrooms_text` holds the number of bathrooms as words (e.g. "1.5 baths") | 77,100 |
| 29 | Columns the dictionary does not explain | 15 columns are not in dictionary sheet "listings.csv detail v4.3": `host_profile_id`, `host_profile_url`, `hosts_time_as_user_years`, `hosts_time_as_user_months`, `hosts_time_as_host_years`, `hosts_time_as_host_months`, `price_quote_checkin_date`, `price_quote_checkout_date`, `price_quote_total_price`, `price_quote_price_per_night`, `price_quote_raw`, `availability_eoy`, `number_of_reviews_ly`, `estimated_occupancy_l365d`, `estimated_revenue_l365d` | 15 |
| 30 | Columns the dictionary does not explain | 22 columns are listed with no description: `listing_url`, `source`, `host_response_time`, `host_response_rate`, `host_is_superhost`, `host_thumbnail_url`, `host_picture_url`, `host_neighbourhood`, `host_verifications`, `host_has_profile_pic`, `host_identity_verified`, `neighbourhood`, `amenities`, `calendar_updated`, `calendar_last_scraped`, `review_scores_rating`, `review_scores_accuracy`, `review_scores_cleanliness`, `review_scores_checkin`, `review_scores_communication`, `review_scores_location`, `review_scores_value` | 22 |

Thresholds such as "above 10,000 per night" or "more than 10 bathrooms" are proposals for you to judge, not rules from the publisher.

## Column profile

| Variable | Type as read | % missing (count) | Distinct values | Numeric: min / median / mean / max | Most common values (count) | Dictionary definition |
|---|---|---|---|---|---|---|
| `id` | numeric | 0.0% (0) | 77,149 | min 3,109.00 / median 944,672,188,473,011,328.00 / mean 782,548,052,784,185,088.00 / max 1,775,503,305,421,490,944.00 |  | Airbnb's unique identifier for the listing |
| `listing_url` | character | 0.0% (0) | 77,149 |  | not shown (personal or identifying text) | UNDOCUMENTED (listed, no description) |
| `scrape_id` | numeric | 0.0% (0) | 1 | min 20,260,916,052,215.00 / median 20,260,916,052,215.00 / mean 20,260,916,052,215.00 / max 20,260,916,052,215.00 |  | Inside Airbnb "Scrape" this was part of |
| `last_scraped` | Date | 0.0% (0) | 8 |  | 2026-09-18 (26,223); 2026-09-21 (15,554); 2026-09-20 (12,107); 2026-09-22 (10,580); 2026-09-19 (9,725) | UTC. The date and time this listing was "scraped". |
| `source` | character | 57.2% (44,105) | 1 |  | previous scrape (33,044) | One of "neighbourhood search" or "previous scrape". "neig... |
| `name` | character | 0.0% (0) | 72,300 |  | not shown (personal or identifying text) | Name of the listing |
| `description` | character | 0.4% (273) | 72,243 |  | not shown (personal or identifying text) | Detailed description of the listing |
| `neighborhood_overview` | logical | 100.0% (77,149) | 0 |  | not shown (personal or identifying text) | Host's description of the neighbourhood |
| `picture_url` | character | 0.0% (2) | 76,516 |  | not shown (personal or identifying text) | URL to the Airbnb hosted regular sized image for the listing |
| `host_id` | numeric | 0.0% (0) | 54,481 | not shown (location / identifier) |  | Airbnb's unique identifier for the host/user |
| `host_url` | character | 0.0% (0) | 54,481 |  | not shown (personal or identifying text) | The Airbnb page for the host |
| `host_profile_id` | numeric | 0.0% (0) | 54,481 | not shown (location / identifier) |  | UNDOCUMENTED (not in dictionary) |
| `host_profile_url` | character | 0.0% (0) | 54,481 |  | not shown (personal or identifying text) | UNDOCUMENTED (not in dictionary) |
| `host_name` | character | 0.0% (0) | 10,754 |  | not shown (personal or identifying text) | Name of the host. Usually just the first name(s). |
| `host_since` | logical | 100.0% (77,149) | 0 |  |  | The date the host/user was created. For hosts that are Ai... |
| `hosts_time_as_user_years` | numeric | 0.0% (2) | 19 | min 0.00 / median 10.00 / mean 8.35 / max 18.00 |  | UNDOCUMENTED (not in dictionary) |
| `hosts_time_as_user_months` | numeric | 0.0% (2) | 12 | min 0.00 / median 5.00 / mean 5.18 / max 11.00 |  | UNDOCUMENTED (not in dictionary) |
| `hosts_time_as_host_years` | numeric | 0.0% (2) | 16 | min 0.00 / median 5.00 / mean 5.91 / max 15.00 |  | UNDOCUMENTED (not in dictionary) |
| `hosts_time_as_host_months` | numeric | 0.0% (2) | 12 | min 0.00 / median 5.00 / mean 5.15 / max 11.00 |  | UNDOCUMENTED (not in dictionary) |
| `host_location` | character | 21.4% (16,472) | 1,800 |  | not shown (personal or identifying text) | The host's self reported location |
| `host_about` | character | 54.2% (41,813) | 20,063 |  | not shown (personal or identifying text) | Description about the host |
| `host_response_time` | logical | 100.0% (77,149) | 0 |  |  | UNDOCUMENTED (listed, no description) |
| `host_response_rate` | logical | 100.0% (77,149) | 0 |  |  | UNDOCUMENTED (listed, no description) |
| `host_acceptance_rate` | logical | 100.0% (77,149) | 0 |  |  | That rate at which a host accepts booking requests. |
| `host_is_superhost` | logical | 0.0% (0) | 2 |  | f (59,655); t (17,494) | UNDOCUMENTED (listed, no description) |
| `host_thumbnail_url` | logical | 100.0% (77,149) | 0 |  | not shown (personal or identifying text) | UNDOCUMENTED (listed, no description) |
| `host_picture_url` | character | 0.0% (0) | 52,446 |  | not shown (personal or identifying text) | UNDOCUMENTED (listed, no description) |
| `host_neighbourhood` | logical | 100.0% (77,149) | 0 |  | not shown (personal or identifying text) | UNDOCUMENTED (listed, no description) |
| `host_listings_count` | numeric | 0.0% (0) | 156 | min 1.00 / median 1.00 / mean 27.11 / max 3,290.00 |  | The number of listings the host has (per Airbnb unknown c... |
| `host_total_listings_count` | logical | 100.0% (77,149) | 0 |  |  | The number of listings the host has (per Airbnb unknown c... |
| `host_verifications` | character | 0.0% (0) | 1 |  | None (77,149) | UNDOCUMENTED (listed, no description) |
| `host_has_profile_pic` | logical | 0.0% (0) | 2 |  | t (74,720); f (2,429) | UNDOCUMENTED (listed, no description) |
| `host_identity_verified` | logical | 0.0% (0) | 2 |  | t (76,595); f (554) | UNDOCUMENTED (listed, no description) |
| `neighbourhood` | logical | 100.0% (77,149) | 0 |  |  | UNDOCUMENTED (listed, no description) |
| `neighbourhood_cleansed` | character | 0.0% (0) | 20 |  | Buttes-Montmartre (8,064); Popincourt (6,898); Vaugirard (6,163); Entrepôt (5,291); Batignolles-Monceau (5,075) | The neighbourhood as geocoded using the latitude and long... |
| `neighbourhood_group_cleansed` | logical | 100.0% (77,149) | 0 |  |  | The neighbourhood group as geocoded using the latitude an... |
| `latitude` | numeric | 0.0% (0) | 25,954 | not shown (location / identifier) |  | Uses the World Geodetic System (WGS84) projection for lat... |
| `longitude` | numeric | 0.0% (0) | 32,105 | not shown (location / identifier) |  | Uses the World Geodetic System (WGS84) projection for lat... |
| `property_type` | character | 0.0% (0) | 60 |  | Entire rental unit (64,222); Private room in rental unit (4,986); Entire condo (2,057); Room in hotel (1,801); Entire loft (832) | Self selected property type. Hotels and Bed and Breakfast... |
| `room_type` | character | 0.0% (0) | 4 |  | Entire home/apt (68,333); Private room (8,280); Hotel room (386); Shared room (150) | [Entire home/apt/Private room/Shared room/Hotel] All home... |
| `accommodates` | numeric | 0.0% (0) | 16 | min 1.00 / median 2.00 / mean 3.23 / max 16.00 |  | The maximum capacity of the listing |
| `bathrooms` | logical | 100.0% (77,149) | 0 |  |  | The number of bathrooms in the listing |
| `bathrooms_text` | character | 0.1% (49) | 36 |  | 1 bath (55,438); 2 baths (5,547); 1.5 baths (5,299); 1 private bath (4,032); 1 shared bath (2,556) | The number of bathrooms in the listing.  On the Airbnb we... |
| `bedrooms` | numeric | 0.0% (25) | 16 | min 0.00 / median 1.00 / mean 1.26 / max 41.00 |  | The number of bedrooms |
| `beds` | numeric | 3.2% (2,456) | 19 | min 1.00 / median 1.00 / mean 1.81 / max 32.00 |  | The number of bed(s) |
| `amenities` | character | 0.0% (0) | 68,891 |  | ["Kitchen", "Wifi", "Washer", "TV"] (282); ["Smoke alarm", "TV", "Wifi", "Washer", "Kitchen"] (268); ["Kitchen", "Wifi", "Washer"] (160); ["Kitchen", "Wifi", "Smoke alarm", "Washer"] (141); [] (120) | UNDOCUMENTED (listed, no description) |
| `price` | character | 43.6% (33,612) | 13,625 |  | $200.00 (140); $160.00 (135); $120.00 (119); $137.00 (119); $142.00 (115) | daily price in local currency. NOTE: the $ sign is a tech... |
| `price_quote_checkin_date` | Date | 37.7% (29,078) | 367 |  | 2026-09-21 (3,196); 2026-09-22 (2,764); 2026-09-20 (2,651); 2026-09-27 (2,062); 2026-09-23 (1,569) | UNDOCUMENTED (not in dictionary) |
| `price_quote_checkout_date` | Date | 37.7% (29,078) | 370 |  | 2026-09-22 (2,175); 2026-09-23 (2,112); 2026-09-21 (1,702); 2026-09-24 (1,637); 2026-09-28 (1,626) | UNDOCUMENTED (not in dictionary) |
| `price_quote_total_price` | numeric | 44.3% (34,143) | 12,643 | min 12.00 / median 617.25 / mean 2,213.70 / max 2,621,186.67 |  | UNDOCUMENTED (not in dictionary) |
| `price_quote_price_per_night` | numeric | 44.3% (34,143) | 13,494 | min 10.38 / median 218.10 / mean 338.49 / max 100,666.10 |  | UNDOCUMENTED (not in dictionary) |
| `price_quote_raw` | character | 37.7% (29,078) | 42,747 |  | {"quote": {"taxes": null, "currency": null, "date_match":... (320); {"quote": {"taxes": null, "currency": null, "date_match":... (286); {"quote": {"taxes": null, "currency": null, "date_match":... (281); {"quote": {"taxes": null, "currency": null, "date_match":... (256); {"quote": {"taxes": null, "currency": null, "date_match":... (202) | UNDOCUMENTED (not in dictionary) |
| `minimum_nights` | numeric | 0.2% (118) | 115 | min 1.00 / median 3.00 / mean 36.69 / max 1,000.00 |  | minimum number of night stay for the listing (calendar ru... |
| `maximum_nights` | numeric | 0.2% (118) | 281 | min 1.00 / median 365.00 / mean 84,132.53 / max 2,147,483,647.00 |  | maximum number of night stay for the listing (calendar ru... |
| `minimum_minimum_nights` | numeric | 0.2% (118) | 115 | min 1.00 / median 3.00 / mean 36.69 / max 1,000.00 |  | the smallest minimum_night value from the calender (looki... |
| `maximum_minimum_nights` | numeric | 0.2% (118) | 116 | min 1.00 / median 3.00 / mean 44.65 / max 1,000.00 |  | the largest minimum_night value from the calender (lookin... |
| `minimum_maximum_nights` | numeric | 0.2% (118) | 293 | min 1.00 / median 365.00 / mean 84,098.52 / max 2,147,483,647.00 |  | the smallest maximum_night value from the calender (looki... |
| `maximum_maximum_nights` | numeric | 0.2% (118) | 281 | min 1.00 / median 365.00 / mean 84,132.53 / max 2,147,483,647.00 |  | the largest maximum_night value from the calender (lookin... |
| `minimum_nights_avg_ntm` | numeric | 0.0% (0) | 600 | min 1.00 / median 3.00 / mean 39.25 / max 1,000.00 |  | the average minimum_night value from the calender (lookin... |
| `maximum_nights_avg_ntm` | numeric | 0.0% (0) | 2,011 | min 1.00 / median 365.00 / mean 83,986.90 / max 2,147,483,647.00 |  | the average maximum_night value from the calender (lookin... |
| `calendar_updated` | logical | 100.0% (77,149) | 0 |  |  | UNDOCUMENTED (listed, no description) |
| `has_availability` | logical | 1.7% (1,349) | 2 |  | t (74,808); f (992) | [t=true; f=false] |
| `availability_30` | numeric | 0.0% (0) | 31 | min 0.00 / median 0.00 / mean 6.11 / max 30.00 |  | avaliability_x. The availability of the listing x days in... |
| `availability_60` | numeric | 0.0% (0) | 61 | min 0.00 / median 4.00 / mean 16.54 / max 60.00 |  | avaliability_x. The availability of the listing x days in... |
| `availability_90` | numeric | 0.0% (0) | 91 | min 0.00 / median 8.00 / mean 28.30 / max 90.00 |  | avaliability_x. The availability of the listing x days in... |
| `availability_365` | numeric | 0.0% (0) | 366 | min 0.00 / median 83.00 / mean 134.48 / max 365.00 |  | avaliability_x. The availability of the listing x days in... |
| `calendar_last_scraped` | Date | 0.0% (0) | 8 |  | 2026-09-18 (26,225); 2026-09-21 (15,572); 2026-09-20 (12,110); 2026-09-22 (10,570); 2026-09-19 (9,728) | UNDOCUMENTED (listed, no description) |
| `number_of_reviews` | numeric | 0.0% (0) | 660 | min 0.00 / median 10.00 / mean 32.46 / max 4,760.00 |  | The number of reviews the listing has |
| `number_of_reviews_ltm` | numeric | 0.0% (0) | 160 | min 0.00 / median 1.00 / mean 7.32 / max 711.00 |  | The number of reviews the listing has (in the last 12 mon... |
| `number_of_reviews_l30d` | numeric | 0.0% (0) | 35 | min 0.00 / median 0.00 / mean 0.56 / max 55.00 |  | The number of reviews the listing has (in the last 30 days) |
| `availability_eoy` | numeric | 0.0% (0) | 107 | min 0.00 / median 12.00 / mean 33.03 / max 106.00 |  | UNDOCUMENTED (not in dictionary) |
| `number_of_reviews_ly` | numeric | 0.0% (0) | 150 | min 0.00 / median 0.00 / mean 6.38 / max 786.00 |  | UNDOCUMENTED (not in dictionary) |
| `estimated_occupancy_l365d` | numeric | 0.0% (0) | 102 | min 0.00 / median 10.00 / mean 64.18 / max 255.00 |  | UNDOCUMENTED (not in dictionary) |
| `estimated_revenue_l365d` | numeric | 43.6% (33,612) | 17,869 | min 0.00 / median 11,224.00 / mean 25,602.34 / max 3,966,435.00 |  | UNDOCUMENTED (not in dictionary) |
| `first_review` | Date | 20.0% (15,396) | 4,984 |  | 2024-01-01 (154); 2024-08-04 (153); 2024-05-12 (145); 2024-08-11 (133); 2023-09-10 (122) | The date of the first/oldest review |
| `last_review` | Date | 20.0% (15,396) | 3,704 |  | 2026-09-13 (1,526); 2026-09-06 (1,224); 2026-09-14 (983); 2026-09-18 (913); 2026-09-17 (850) | The date of the last/newest review |
| `review_scores_rating` | numeric | 20.0% (15,396) | 163 | min 0.00 / median 4.85 / mean 4.74 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_accuracy` | numeric | 20.0% (15,401) | 164 | min 0.00 / median 4.88 / mean 4.78 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_cleanliness` | numeric | 20.0% (15,400) | 195 | min 0.00 / median 4.80 / mean 4.68 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_checkin` | numeric | 20.0% (15,406) | 161 | min 0.00 / median 4.92 / mean 4.82 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_communication` | numeric | 20.0% (15,402) | 150 | min 0.00 / median 4.95 / mean 4.84 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_location` | numeric | 20.0% (15,405) | 163 | min 0.00 / median 4.92 / mean 4.83 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `review_scores_value` | numeric | 20.0% (15,406) | 180 | min 0.00 / median 4.73 / mean 4.64 / max 5.00 |  | UNDOCUMENTED (listed, no description) |
| `license` | character | 20.5% (15,779) | 50,178 |  | not shown (personal or identifying text) | The licence/permit/registration number |
| `instant_bookable` | logical | 100.0% (77,149) | 0 |  |  | [t=true; f=false]. Whether the guest can automatically bo... |
| `calculated_host_listings_count` | numeric | 0.0% (0) | 101 | min 1.00 / median 1.00 / mean 20.22 / max 583.00 |  | The number of listings the host has in the current scrape... |
| `calculated_host_listings_count_entire_homes` | numeric | 0.0% (0) | 101 | min 0.00 / median 1.00 / mean 18.76 / max 583.00 |  | The number of Entire home/apt listings the host has in th... |
| `calculated_host_listings_count_private_rooms` | numeric | 0.0% (0) | 23 | min 0.00 / median 0.00 / mean 1.36 / max 165.00 |  | The number of Private room listings the host has in the c... |
| `calculated_host_listings_count_shared_rooms` | numeric | 0.0% (0) | 10 | min 0.00 / median 0.00 / mean 0.02 / max 11.00 |  | The number of Shared room listings the host has in the cu... |
| `reviews_per_month` | numeric | 20.0% (15,396) | 902 | min 0.01 / median 0.57 / mean 1.06 / max 51.76 |  | The average number of reviews per month the listing has o... |

## Problem details with example rows

### 1. `id` appears more than once

**Category:** Duplicated identifiers. **Count:** 0.

_No rows to show._

### 2. Different `id`s with identical property_type, room_type, bedrooms, beds, amenities and price

**Category:** Duplicated identifiers. **Count:** 3,548. These columns describe a listing; they are not a unique key. Matches may be separate units in the same building or repeat listings. 3,040 of the 3,548 rows have no price. The example rows below all match each other (their amenities lists are identical too).

| row | id | property_type | room_type | bedrooms | beds | price | neighbourhood_cleansed |
|---|---|---|---|---|---|---|---|
| 34,792 | 873085004338369478 | Room in hotel | Private room | 1 | 2 | $8,000.00 | Opéra |
| 34,794 | 873092040262080399 | Room in hotel | Private room | 1 | 2 | $8,000.00 | Buttes-Montmartre |
| 34,801 | 873096428975278206 | Room in hotel | Private room | 1 | 2 | $8,000.00 | Buttes-Montmartre |

### 3. `amenities` list is empty (`[]`)

**Category:** Impossible or implausible values. **Count:** 120.

| row | id | room_type | accommodates | amenities |
|---|---|---|---|---|
| 684 | 402413 | Entire home/apt | 5 | [] |
| 1,788 | 3666224 | Private room | 1 | [] |
| 1,903 | 809624 | Entire home/apt | 4 | [] |

### 4. `price` is 0 or below

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 5. `price` above 10,000 per night (threshold proposed for you to judge)

**Category:** Impossible or implausible values. **Count:** 31.

| row | id | room_type | accommodates | bedrooms | price |
|---|---|---|---|---|---|
| 44,191 | 1073735761485091887 | Entire home/apt | 7 | 4 | $100,666.10 |
| 52,038 | 1140015032188028758 | Entire home/apt | 6 | 3 | $70,080.00 |
| 29,874 | 608065383770041323 | Entire home/apt | 2 | 1 | $46,789.00 |

### 6. `accommodates` is 0

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 7. More bedrooms than guests (`bedrooms` > `accommodates`)

**Category:** Impossible or implausible values. **Count:** 179.

| row | id | room_type | accommodates | bedrooms | beds |
|---|---|---|---|---|---|
| 57 | 29853 | Private room | 1 | 4 | 1 |
| 947 | 3000376 | Private room | 1 | 2 | 1 |
| 1,241 | 3263516 | Entire home/apt | 3 | 6 | 2 |

### 8. `beds` is 0

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 9. `minimum_nights` above 365 (more than a year)

**Category:** Impossible or implausible values. **Count:** 14.

| row | id | room_type | minimum_nights | maximum_nights |
|---|---|---|---|---|
| 649 | 2695746 | Entire home/apt | 1000 | 1100 |
| 19,222 | 34028716 | Entire home/apt | 1000 | 1125 |
| 23,668 | 44206907 | Entire home/apt | 999 | 1000 |

### 10. `minimum_nights` greater than `maximum_nights`

**Category:** Impossible or implausible values. **Count:** 2.

| row | id | minimum_nights | maximum_nights |
|---|---|---|---|
| 1,080 | 3134143 | 365 | 30 |
| 29,817 | 606951550060711749 | 365 | 90 |

### 11. A `review_scores_*` value outside 0 to 5

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 12. `review_scores_rating` is exactly 0 (lowest possible)

**Category:** Impossible or implausible values. **Count:** 3.

| row | id | number_of_reviews | review_scores_rating |
|---|---|---|---|
| 395 | 216546 | 1 | 0.0 |
| 797 | 452992 | 1 | 0.0 |
| 1,375 | 652621 | 1 | 0.0 |

### 13. An availability count outside its window (e.g. `availability_30` above 30)

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 14. More reviews in the last 12 months than in total

**Category:** Impossible or implausible values. **Count:** 0.

_No rows to show._

### 15. More than 10 bathrooms in `bathrooms_text`

**Category:** Impossible or implausible values. **Count:** 8.

| row | id | room_type | accommodates | bedrooms | bathrooms_text |
|---|---|---|---|---|---|
| 55,392 | 1207869038224969936 | Private room | 2 | 33 | 42 baths |
| 35,645 | 913477855231933260 | Private room | 16 | 41 | 41 baths |
| 63,807 | 1447720906652577178 | Private room | 4 | 2 | 33.5 baths |

### 16. Checked 24 category columns (ignoring capitals, accents, spaces and punctuation): no value spelled more than one way. Columns checked: `last_scraped`, `source`, `host_since`, `host_response_time`, `host_response_rate`, `host_acceptance_rate`, `host_is_superhost`, `host_total_listings_count`, `host_verifications`, `host_has_profile_pic`, `host_identity_verified`, `neighbourhood`, `neighbourhood_cleansed`, `neighbourhood_group_cleansed`, `property_type`, `room_type`, `bathrooms`, `bathrooms_text`, `price_quote_checkin_date`, `price_quote_checkout_date`, `calendar_updated`, `has_availability`, `calendar_last_scraped`, `instant_bookable`

**Category:** Categories spelled more than one way. **Count:** 0.

_No rows to show._

### 17. `amenities`: 1,015 of 8,126 distinct amenity names are variant spellings of another (different capitals, spaces or stray symbols), e.g. "Refrigerator" vs ". refrigerator" vs "? refrigerator"; "Shampoo" vs "- shampoo" vs ". shampoo"; "Oven" vs "- oven" vs ". oven"; "Body soap" vs ". body soap" vs "- body soap"

**Category:** Categories spelled more than one way. **Count:** 2,118. Count is the number of listings that use at least one variant spelling. This matters for counting amenities.

| row | id | amenities | variant spelling in this listing |
|---|---|---|---|
| 16 | 1930624 | ["Clothing storage: closet", "Hot water", "Wifi", "Dedica... | Schneider oven |
| 40 | 1960114 | ["Le Petit Marseillais shampoo", "Outdoor furniture", "Ho... | Le Petit Marseillais  body soap |
| 82 | 39666 | ["Outdoor furniture", "Dedicated workspace", "Kitchen", "... | SONOS Bluetooth sound system |

### 18. `last_scraped` outside September 2026 (16 to 30 Sep)

**Category:** Dates outside the stated period. **Count:** 0.

_No rows to show._

### 19. `last_scraped` later than the release date shown by the publisher (16 Sep 2026)

**Category:** Dates outside the stated period. **Count:** 77,149. Every scrape date falls 1 to 8 days after the date on the landing page.

| row | id | last_scraped | calendar_last_scraped |
|---|---|---|---|
| 2 | 3109 | 2026-09-19 | 2026-09-19 |
| 3 | 7397 | 2026-09-22 | 2026-09-22 |
| 4 | 9952 | 2026-09-21 | 2026-09-21 |

### 20. `host_since` later than the listing's own `last_scraped`

**Category:** Dates outside the stated period. **Count:** 0.

_No rows to show._

### 21. `first_review` later than the listing's own `last_scraped`

**Category:** Dates outside the stated period. **Count:** 0.

_No rows to show._

### 22. `last_review` later than the listing's own `last_scraped`

**Category:** Dates outside the stated period. **Count:** 0.

_No rows to show._

### 23. `first_review` later than `last_review`

**Category:** Dates outside the stated period. **Count:** 0.

_No rows to show._

### 24. `price` is text with a "$" sign and commas (should be a number)

**Category:** Columns stored as the wrong type. **Count:** 43,537. The dictionary says the $ sign is "a technical artifact of the export"; the price is in local currency.

| row | id | price |
|---|---|---|
| 2 | 3109 | $272.50 |
| 3 | 7397 | $149.40 |
| 4 | 9952 | $177.75 |

### 25. 13 columns are completely empty in every row: `neighborhood_overview`, `host_since`, `host_response_time`, `host_response_rate`, `host_acceptance_rate`, `host_thumbnail_url`, `host_neighbourhood`, `host_total_listings_count`, `neighbourhood`, `neighbourhood_group_cleansed`, `bathrooms`, `calendar_updated`, `instant_bookable`

**Category:** Columns stored as the wrong type. **Count:** 13. Count is the number of columns. readr reads an all-empty column as "logical".

| row | id | host_since | host_response_time | host_response_rate |
|---|---|---|---|---|
| 2 | 3109 |  |  |  |
| 3 | 7397 |  |  |  |
| 4 | 9952 |  |  |  |

### 26. 4 yes/no columns stored as the letters "t"/"f": `host_is_superhost`, `host_has_profile_pic`, `host_identity_verified`, `has_availability`

**Category:** Columns stored as the wrong type. **Count:** 4. Count is the number of columns.

| row | id | host_is_superhost | host_has_profile_pic | host_identity_verified |
|---|---|---|---|---|
| 2 | 3109 | f | t | t |
| 3 | 7397 | f | t | t |
| 4 | 9952 | f | t | t |

### 27. `amenities` is one text field holding a list (count of amenities must be derived)

**Category:** Columns stored as the wrong type. **Count:** 77,149.

| row | id | amenities |
|---|---|---|
| 2 | 3109 | ["Iron", "Children\u2019s books and toys", "Smoke alarm",... |
| 3 | 7397 | ["Free washer \u2013 In unit", "Hot water", "Refrigerator... |
| 4 | 9952 | ["Hot water", "Refrigerator", "Wifi", "Dedicated workspac... |

### 28. `bathrooms_text` holds the number of bathrooms as words (e.g. "1.5 baths")

**Category:** Columns stored as the wrong type. **Count:** 77,100. The numeric `bathrooms` column is 100.0% empty.

| row | id | bathrooms | bathrooms_text |
|---|---|---|---|
| 2 | 3109 |  | 1 bath |
| 3 | 7397 |  | 1 bath |
| 4 | 9952 |  | 1 bath |

### 29. 15 columns are not in dictionary sheet "listings.csv detail v4.3": `host_profile_id`, `host_profile_url`, `hosts_time_as_user_years`, `hosts_time_as_user_months`, `hosts_time_as_host_years`, `hosts_time_as_host_months`, `price_quote_checkin_date`, `price_quote_checkout_date`, `price_quote_total_price`, `price_quote_price_per_night`, `price_quote_raw`, `availability_eoy`, `number_of_reviews_ly`, `estimated_occupancy_l365d`, `estimated_revenue_l365d`

**Category:** Columns the dictionary does not explain. **Count:** 15. Count is the number of columns.

| row | id | hosts_time_as_user_years | hosts_time_as_user_months | hosts_time_as_host_years |
|---|---|---|---|---|
| 2 | 3109 | 17 | 11 | 13 |
| 3 | 7397 | 18 | 0 | 15 |
| 4 | 9952 | 17 | 0 | 15 |

### 30. 22 columns are listed with no description: `listing_url`, `source`, `host_response_time`, `host_response_rate`, `host_is_superhost`, `host_thumbnail_url`, `host_picture_url`, `host_neighbourhood`, `host_verifications`, `host_has_profile_pic`, `host_identity_verified`, `neighbourhood`, `amenities`, `calendar_updated`, `calendar_last_scraped`, `review_scores_rating`, `review_scores_accuracy`, `review_scores_cleanliness`, `review_scores_checkin`, `review_scores_communication`, `review_scores_location`, `review_scores_value`

**Category:** Columns the dictionary does not explain. **Count:** 22. Count is the number of columns.

| row | id | source | host_response_time | host_response_rate |
|---|---|---|---|---|
| 2 | 3109 |  |  |  |
| 3 | 7397 |  |  |  |
| 4 | 9952 |  |  |  |

