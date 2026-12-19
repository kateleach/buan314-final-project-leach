# EDA Plan (Part 6)

_Proposed 18 Dec 2026, slimmed to 12 sub-questions and reworded so no question assumes price rises, at Kate's request (earlier drafts are in the Git history). No analysis has been run. The last two columns are for Kate to fill in._

**Descriptive problem statement:** For an international traveler wanting to find an Airbnb to stay in Paris, how does nightly price (in euros) differ across number of amenities, bedrooms, bathrooms, guest capacity, neighborhood and rating for Paris Airbnb listings from September 2026 (where each row is one listing), so that travelers know which features really come with higher prices and what is worth paying more for?

**Data:** `data/processed/listings_clean.rds`, 43,533 listings (one row per listing). Variable names are as in `documentation/codebook.md`.

**How the questions are built:**

1. **The outcome on its own (Q1).** What a typical Paris listing costs, before comparing anything.
2. **One feature at a time (Q2–Q7).** A simple regression of price on one feature. The slope shows whether price goes up, down or stays flat with one more bedroom (or amenity, or guest…), and by how much. The questions are worded so they do not assume price rises. These match the statement's "how does nightly price differ across …".
3. **Place (Q8).** Where in Paris the higher prices are.
4. **All features together (Q9).** One multiple regression with every feature at once. Each slope shows how price changes with one more bedroom (if at all) for listings that are otherwise the same.
5. **Comparing the two (Q10–Q12).** If a feature's slope changes from Q2–Q7 to Q9, part of its link to price was really another feature. This answers "which features really come with higher prices and what is worth paying more for".

Every model is an ordinary linear regression (as the project rules require), with no data split and no automatic choice of variables.

**Kinds of question:** 1V = one variable, 2V = two variables, 3V+ = three or more variables, Place = location.

| # | Kind | Sub-question | Variables involved | Summary or comparison that would answer it | Chart form | Part of the problem statement it serves | What I expect | What I found |
|---|---|---|---|---|---|---|---|---|
| 1 | 1V | What does a typical Paris listing cost per night, and how wide is the range of prices? | `price` | Count, median, mean, middle 50% (25th to 75th percentile), min and max of price; how far the mean sits from the median | Histogram of price (also on a log scale, so the long tail of high prices does not squash the rest) | "nightly price (in euros)" | | |
| 2 | 2V | Does price rise with the number of bedrooms? | `price`, `bedrooms` | `price ~ bedrooms`: slope (euros per bedroom), R², number of listings used | Scatter plot with the fitted line | "how does nightly price differ across … bedrooms" | | |
| 3 | 2V | Does price change with the number of bathrooms, and does it differ when the bathroom is shared? | `price`, `bathrooms`, `bathroom_shared` | `price ~ bathrooms` (slope in euros per bathroom) and `price ~ bathroom_shared` (average difference, shared vs private); R² and number of listings for each | Scatter plot with the fitted line; bar chart of average price, shared vs private | "bathrooms" | | |
| 4 | 2V | Does price rise with guest capacity? | `price`, `accommodates` | `price ~ accommodates`: slope (euros per guest), R², number of listings used | Scatter plot with the fitted line | "guest capacity" | | |
| 5 | 2V | Does price rise with the number of amenities? | `price`, `amenity_count` | `price ~ amenity_count`: slope (euros per amenity), R², number of listings used | Scatter plot with the fitted line | "number of amenities" | | |
| 6 | 2V | Does price rise with the rating? | `price`, `review_scores_rating` | `price ~ review_scores_rating`: slope (euros per point), R², number of listings used | Scatter plot with the fitted line | "rating" | | |
| 7 | 2V | Does price differ between neighbourhoods (each compared with Buttes-Montmartre)? | `price`, `neighbourhood_cleansed` | `price ~ neighbourhood_cleansed`: one coefficient per neighbourhood = its average difference from Buttes-Montmartre in euros; R², count per neighbourhood | Sorted bar chart of the 19 differences | "neighborhood" | | |
| 8 | Place | Where in Paris are listing prices higher or lower? | `price`, `latitude`, `longitude`, `neighbourhood_cleansed` | Median price (with count) for each neighbourhood, placed on a map | Map with neighbourhoods shaded by median price | "neighborhood" and "Paris" | | |
| 9 | 3V+ | When all features are in one model, which ones are still linked to price, holding the others the same? | `price`, `bedrooms`, `beds`, `bathrooms`, `bathroom_shared`, `accommodates`, `amenity_count`, `review_scores_rating`, `neighbourhood_cleansed` | `price ~` all of these: each coefficient, R², number of listings used | Coefficient chart (one dot per feature) | "which features really come with higher prices" | | |
| 10 | 3V+ | Does each feature's link to price change once the other features are held the same? | Same as Q9 | Table: each feature's slope alone (Q2–Q7) next to its slope in Q9, and the change | Paired dot chart (alone vs together) for each feature | "which features really come with higher prices" | | |
| 11 | 3V+ | Which single feature explains the most of the differences in price, and do all of them together explain more? | Same as Q9 | R² of each simple model (Q2–Q7) next to the R² of Q9 | Bar chart of R² values | "what is worth paying more for" | | |
| 12 | 3V+ and place | Do the price differences between neighbourhoods stay once listing size, amenities and rating are the same? | `price`, `neighbourhood_cleansed` plus the Q9 features | Each neighbourhood's coefficient in Q7 (alone) next to its coefficient in Q9 (with all features) | Paired bar chart by neighbourhood | "neighborhood"; "which features really come with higher prices" | | |

## Checks

- **Every sub-question traces to the statement.** See the "Part of the problem statement it serves" column. Each feature the statement names (number of amenities, bedrooms, bathrooms, guest capacity, neighborhood, rating) has its own question (Q2–Q7). Q1 covers "nightly price". Q9–Q12 cover "which features really come with higher prices and what is worth paying more for".
- **One, two and three or more variables:** one variable (Q1), two variables (Q2–Q7), three or more (Q9–Q12).
- **Place:** Q8 and Q12. The publisher moves each location up to 150 m from the real address, so the map shows areas, not exact addresses.
- **Time:** not included. All listings were collected between 17 and 24 September 2026 (`last_scraped`), so there is no change over time to study.
- **Room type** (`room_type`) is not in the statement, so it has no question of its own.
- **Beds** (`beds`) has no question of its own; it is in the full model (Q9) as a second measure of size.

## Decisions Kate will need to make before these are run

- **Missing values.** Each model can only use listings that have every value it needs. For example, 7,433 listings have no rating, so Q6 and Q9 would leave them out. The project rules say models use all rows, so there is a choice: run on the complete rows and report how many were used, or keep those listings in with a "no rating" yes/no added to the model.
- **Very high prices.** You kept the 31 listings priced above €10,000. A few very large prices can pull a regression line a lot. One option is to also look at price on a log scale, where slopes mean "percent more" instead of "euros more".
- **Beds and bedrooms together.** Both measure size, so in Q9 they share the credit. That is part of what Q10 shows.
