# EDA Plan (Part 6)

_Proposed 18 Dec 2026. No analysis has been run. The last two columns are for Kate to fill in._

**Descriptive problem statement:** For an international traveler wanting to find an Airbnb to stay in Paris, how does nightly price (in euros) differ across number of amenities, bedrooms, bathrooms, guest capacity, neighborhood and rating for Paris Airbnb listings from September 2026 (where each row is one listing), so that travelers know which features really come with higher prices and what is worth paying more for?

**Data:** `data/processed/listings_clean.rds`, 43,533 listings (one row per listing). Variable names are as in `documentation/codebook.md`.

**Kinds of question:** 1V = one variable, 2V = two variables, 3V = three variables, Place = location.

| # | Kind | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | Part of the problem statement it serves | What I expect | What I found |
|---|---|---|---|---|---|---|---|---|
| 1 | 1V | How are nightly prices spread across Paris listings, and how many are unusually high? | `price` | Count, min, median, mean, max, quartiles; number of listings above a few price levels | Histogram of price (also on a log scale, since a few prices are very high) | "nightly price (in euros)" | | |
| 2 | 1V | How are the features spread: how many amenities, bedrooms, bathrooms and guests do listings have, and what ratings do they get? | `amenity_count`, `bedrooms`, `bathrooms`, `accommodates`, `review_scores_rating` | For each: count, missing, min, median, mean, max; counts of each value for bedrooms, bathrooms and guests | One histogram or bar chart per feature (small multiples) | "number of amenities, bedrooms, bathrooms, guest capacity … and rating" | | |
| 3 | 2V | Does price rise with the number of amenities? | `price`, `amenity_count` | Median price (with count) for amenity-count groups, e.g. 1–10, 11–20, …; correlation | Scatter plot with a trend line, or box plots by amenity group | "how does nightly price differ across number of amenities" | | |
| 4 | 2V | How does price change with each extra bedroom? | `price`, `bedrooms` | Median and mean price (with count) for 0, 1, 2, 3, 4, 5+ bedrooms | Box plots of price by bedrooms | "how does nightly price differ across … bedrooms" | | |
| 5 | 2V | How does price change with the number of bathrooms, and do shared bathrooms cost less? | `price`, `bathrooms`, `bathroom_shared` | Median price (with count) by bathrooms (0, 0.5, 1, 1.5, 2, 3+); median price shared vs private | Box plots by bathrooms; side-by-side bars for shared vs private | "how does nightly price differ across … bathrooms" | | |
| 6 | 2V | How does price change with guest capacity? | `price`, `accommodates` | Median price (with count) for each guest count 1–16; median price per guest | Box plots or a line of median price by guest count | "how does nightly price differ across … guest capacity" | | |
| 7 | 2V | Which neighbourhoods are the most and least expensive? | `price`, `neighbourhood_cleansed` | Median price and count for each of the 20 neighbourhoods, ranked | Sorted horizontal bar chart of median price | "how does nightly price differ across … neighborhood" | | |
| 8 | Place | Where in Paris are the expensive listings? | `price`, `latitude`, `longitude`, `neighbourhood_cleansed` | Median price by neighbourhood placed on a map; listing locations coloured by price group | Map (points or neighbourhoods shaded by median price) | "neighborhood" and "Paris" | | |
| 9 | 2V | Do higher-rated listings cost more? | `price`, `review_scores_rating` | Median price (with count) by rating group, e.g. below 4.5, 4.5–4.79, 4.8–4.89, 4.9–5; listings with no rating as their own group | Box plots by rating group | "how does nightly price differ across … rating" | | |
| 10 | 3V | Does the price difference between neighbourhoods stay once listing size is the same? | `price`, `neighbourhood_cleansed`, `accommodates` | Median price by neighbourhood for listings of the same guest count (e.g. 2 guests, 4 guests) | Grouped bar chart or heat map (neighbourhood × guest count) | "neighborhood", "guest capacity"; "which features really come with higher prices" | | |
| 11 | 3V | Do amenities still go with higher prices when comparing listings with the same number of bedrooms? | `price`, `amenity_count`, `bedrooms` | Median price by amenity group within each bedroom count | Scatter plots or box plots split into panels by bedrooms | "number of amenities", "bedrooms"; "which features really come with higher prices" | | |
| 12 | 2V | Which features are most closely linked to price, side by side? | `price`, `amenity_count`, `bedrooms`, `bathrooms`, `accommodates`, `review_scores_rating` | Correlation of each feature with price (with count of complete rows); price difference per extra unit of each feature | Bar chart of correlations, or a correlation table | "which features really come with higher prices and what is worth paying more for" | | |

## Checks

- **Every sub-question traces to the statement.** See the "Part of the problem statement it serves" column. Each feature named in the statement (number of amenities, bedrooms, bathrooms, guest capacity, neighborhood, rating) has its own two-variable question (3–7, 9). Question 1 covers "nightly price"; questions 10–12 cover "which features really come with higher prices and what is worth paying more for".
- **One, two and three variables:** one-variable (1–2), two-variable (3–7, 9, 12), three-variable (10–11).
- **Place:** question 8 uses latitude and longitude. The publisher moves each location up to 150 m from the real address, so the map shows areas, not exact addresses.
- **Time:** not included. All listings were collected between 17 and 24 September 2026 (`last_scraped`), and the statement covers one month, so there is no time trend to study.
- **Room type** (`room_type`) is not in the statement, so it has no question of its own.
