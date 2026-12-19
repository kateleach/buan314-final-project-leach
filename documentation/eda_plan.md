# EDA Plan (Part 6)

_Proposed 18 Dec 2026, slimmed to 12 sub-questions, reworded so no question assumes price rises, and the map question removed (leaving 11), at Kate's request (earlier drafts are in the Git history). No analysis has been run. The last two columns are for Kate to fill in._

**Descriptive problem statement:** For an international traveler wanting to find an Airbnb to stay in Paris, how does nightly price (in euros) differ across number of amenities, bedrooms, bathrooms, guest capacity, neighborhood and rating for Paris Airbnb listings from September 2026 (where each row is one listing), so that travelers know which features really come with higher prices and what is worth paying more for?

**Data:** `data/processed/listings_clean.rds`, 43,533 listings (one row per listing). Variable names are as in `documentation/codebook.md`.

_"What I expect" was written by Kate on 18 Dec 2026, before she read the exploration tables._

**How the questions are built:**

1. **The outcome on its own (Q1).** What a typical Paris listing costs, before comparing anything.
2. **One feature at a time (Q2–Q7).** A simple regression of price on one feature. The slope shows whether price goes up, down or stays flat with one more bed (or amenity, or guest…), and by how much. The questions are worded so they do not assume price rises. These match the statement's "how does nightly price differ across …".
3. **All features together (Q8).** One multiple regression with every feature at once. Each slope shows how price changes with one more bedroom (if at all) for listings that are otherwise the same.
4. **Comparing the two (Q9–Q11).** If a feature's slope changes from Q2–Q7 to Q8, part of its link to price was really another feature. This answers "which features really come with higher prices and what is worth paying more for".

Every model is an ordinary linear regression (as the project rules require), with no data split and no automatic choice of variables.

**Kinds of question:** 1V = one variable, 2V = two variables, 3V+ = three or more variables, Place = location.

| # | Kind | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | Part of the problem statement it serves | What I expect | What I found |
|---|---|---|---|---|---|---|---|---|
| 1 | 1V | What does a typical Paris listing cost per night, and how wide is the range of prices? | `price` | Count, median, mean, middle 50% (25th to 75th percentile), min and max of price; how far the mean sits from the median | Histogram of price (also on a log scale, so the long tail of high prices does not squash the rest) | "nightly price (in euros)" | About 350 per night; range about 4,500 | |
| 2 | 2V | Does price rise with the number of beds? | `price`, `beds` | `price ~ beds`: slope (euros per bed), R², number of listings used | Scatter plot with the fitted line | "how does nightly price differ across … bedrooms" (beds as the measure of sleeping space; switched from bedrooms by Kate, 18 Dec 2026) | Yes | |
| 3 | 2V | Does price change with the number of bathrooms, and does it differ when the bathroom is shared? | `price`, `bathrooms`, `bathroom_shared` | `price ~ bathrooms` (slope in euros per bathroom) and `price ~ bathroom_shared` (average difference, shared vs private); R² and number of listings for each | Scatter plot with the fitted line; bar chart of average price, shared vs private | "bathrooms" | Yes | |
| 4 | 2V | Does price rise with guest capacity? | `price`, `accommodates` | `price ~ accommodates`: slope (euros per guest), R², number of listings used | Scatter plot with the fitted line | "guest capacity" | Yes | |
| 5 | 2V | Does price rise with the number of amenities? | `price`, `amenity_count` | `price ~ amenity_count`: slope (euros per amenity), R², number of listings used | Scatter plot with the fitted line | "number of amenities" | Yes | |
| 6 | 2V | Does price rise with the rating? | `price`, `review_scores_rating` | `price ~ review_scores_rating`: slope (euros per point), R², number of listings used | Scatter plot with the fitted line | "rating" | Yes, very small | |
| 7 | 2V | Does price differ between neighbourhoods (each compared with Buttes-Montmartre)? | `price`, `neighbourhood_cleansed` | `price ~ neighbourhood_cleansed`: one coefficient per neighbourhood = its average difference from Buttes-Montmartre in euros; R², count per neighbourhood | Sorted bar chart of the 19 differences | "neighborhood" | Yes | |
| 8 | 3V+ | When all features are in one model, which ones are still linked to price, holding the others the same? | `price`, `bedrooms`, `beds`, `bathrooms`, `bathroom_shared`, `accommodates`, `amenity_count`, `review_scores_rating`, `neighbourhood_cleansed` | `price ~` all of these: each coefficient, R², number of listings used | Coefficient chart (one dot per feature) | "which features really come with higher prices" | Guest capacity, neighborhood, rating | |
| 9 | 3V+ | Does each feature's link to price change once the other features are held the same? | Same as Q8 | Table: each feature's slope alone (Q2–Q7) next to its slope in Q8, and the change | Paired dot chart (alone vs together) for each feature | "which features really come with higher prices" | Yes | |
| 10 | 3V+ | Which single feature explains the most of the differences in price, and do all of them together explain more? | Same as Q8 | R² of each simple model (Q2–Q7) next to the R² of Q8 | Bar chart of R² values | "what is worth paying more for" | Guest capacity and neighborhood explain it most | |
| 11 | 3V+ and place | Do the price differences between neighbourhoods stay once listing size, amenities and rating are the same? | `price`, `neighbourhood_cleansed` plus the Q8 features | Each neighbourhood's coefficient in Q7 (alone) next to its coefficient in Q8 (with all features) | Paired bar chart by neighbourhood | "neighborhood"; "which features really come with higher prices" | Yes | |

## Checks

- **Every sub-question traces to the statement.** See the "Part of the problem statement it serves" column. Each feature the statement names has its own question (Q2–Q7); for "bedrooms", Q2 uses the number of beds (Kate's choice). Q1 covers "nightly price". Q8–Q11 cover "which features really come with higher prices and what is worth paying more for".
- **One, two and three or more variables:** one variable (Q1), two variables (Q2–Q7), three or more (Q8–Q11).
- **Place:** Q11 compares neighbourhoods. The map question (old Q8) was removed by Kate on 18 Dec 2026, so `latitude` and `longitude` are not used in this plan.
- **Time:** not included. All listings were collected between 17 and 24 September 2026 (`last_scraped`), so there is no change over time to study.
- **Room type** (`room_type`) is not in the statement, so it has no question of its own.
- **Bedrooms** (`bedrooms`) no longer has a question of its own (Kate switched Q2 to beds); it stays in the full model (Q8), and Q9 still compares its slope alone and in the full model.

## Decisions made by Kate (18 Dec 2026)

- **Missing values.** Each model uses the listings that have every value it needs, and reports how many were used. For Q6 and Q8 that means only listings with a rating: 7,432 listings with no rating are left out of those models.
- **Very high prices.** First decided: run every regression twice, with all prices and with prices under €10,000. Revised 18 Dec 2026: the 31 listings priced over €10,000 were dropped in cleaning (step 5, decision 5B), so every regression is run once, on 43,502 listings.
- **Beds and bedrooms together.** Both stay in the full model (Q8). Kate's reason: a listing can have, for example, 4 beds in 1 bedroom (two sets of bunk beds), and those cases should not be ignored.- **Correlation matrix (18 Dec 2026):** each pair uses every listing where both values are present (pairwise), and the number of rows behind each pair is saved in output/tables/correlation_matrix_rows_used.csv.
