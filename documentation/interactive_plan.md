# Interactive plan for the HTML report

Written 18 Dec 2026 at Kate's request. **Plan only: nothing here is built yet.**

The HTML report is one hand-written file with its own CSS and JavaScript (no libraries from the web, no image files). Every figure in the LaTeX report is rebuilt in the page. Colours come from `report/static/figure_colors.json` / `.css` (written by `scripts/00_figure_style.R`), so a category has the same colour in both reports.

**Decision rule (Kate's):** a figure is made interactive only if it meets the course standards *and* the interaction adds value for the viewer.

**Data limit:** each view uses at most about 5,000 data points. The processed data has 43,502 listings, so most views use a summary table computed in R from the processed data (`data/processed/listings_clean.rds`) and written out for the page. Where a view needs individual listings, it uses a sample, and the table says what is lost.

**Which figures are in the report.** The report's figures are not all built yet. The table lists every figure that exists (marked *built*) and every chart named in `documentation/eda_plan.md` (marked *planned*), so nothing that could end up in the report is missing. Not every planned figure has to be made: the course minimum is six figures with at least four chart forms, two of them showing three or more variables. A suggested set of six is at the end.

## Figures

| Fig. | Sub-question it serves | Chart form | Status | In the page | What the reader can do | What changes on screen | Data it needs (from the processed data) | Points drawn | Reason for the interaction (one sentence) | Could it be shown as well without the interaction? |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Q1. What does a typical Paris listing cost per night, and how wide is the range? | Histogram (log price axis) | planned | Static | Read it | Nothing | Counts of listings in about 40 price bins on a log scale, all 43,502 listings; plus mean, median, 25th and 75th percentile (from `output/tables/q01_price_summary.csv`) | about 40 bars + 4 lines | (none) | Static |
| 2 | Q2. Does price rise with the number of beds? | Dots per bed count with fitted line | planned | Static | Read it | Nothing | Per bed count (20 values): listings (count), median and 25th/75th percentile of price (from `output/tables/q02_price_by_beds.csv`); regression intercept and slope (from `q02_regression_beds.csv`); 41,787 listings with a bed count | 20 dots + 1 line | (none) | Static |
| 3a | Q3. Does price rise with bathrooms? | Dots per bathroom count with fitted line | planned | Static | Read it | Nothing | Per bathroom count (19 values): count, median and quartiles of price (`q03_price_by_bathrooms.csv`); regression line (`q03_regression_bathrooms.csv`); 43,460 listings | 19 dots + 1 line | (none) | Static |
| 3b | Q3. Do shared bathrooms cost less? | Bar chart (shared vs not shared) | planned | Static | Read it | Nothing | Mean and median price and count for shared / not shared (`q03_price_by_bathroom_shared.csv`) | 2 bars | (none) | Static |
| 4 | Q4. Does price rise with guest capacity? **Proposed change:** colour by room type, so this becomes a three-variable figure | Dots and lines per guest count, one colour per room type | planned | **Interactive** | Click a room type in the legend to hide or show it; hover over a dot | Lines for hidden room types disappear and the price axis rescales; hover shows guests, room type, median price, middle 50% and count | Per guest count × room type (39 combinations): count, median, 25th and 75th percentile of price; all 43,502 listings. 17 combinations have fewer than 30 listings and are marked | 39 dots | Entire homes (38,102 listings) dominate the price range, so switching them off lets the reader compare the small room types on their own scale. | Partly: a static version with four panels could show the same, at a larger page size |
| 5 | Q5. Does price rise with the number of amenities? | Dots per amenity group of 10 with fitted line | planned | Static | Read it | Nothing | Per group of 10 amenities: count, median and quartiles (`q05_price_by_amenities.csv`); regression line (`q05_regression_amenities.csv`); 43,454 listings | about 11 dots + 1 line | (none) | Static |
| 6a | Q6. Does price rise with the rating? | Line (group means on a true rating scale) | **built** (`q06_price_by_rating_line`) | Static | Read it | Nothing | The 5 rating groups: count, mean rating, mean and median price, range covered (`output/tables/q06_figure_data.csv`); 36,088 listings with a rating | 5 dots + 5 bars | (none) | Static: every number is already printed on the figure |
| 6b | Q6. Does price rise with the rating? (trial; Kate has not yet chosen whether to keep it) | Scatter with regression line and group means | **built** (`q06_price_by_rating_scatter`) | **Interactive** | (1) Hover over the regression line, a group dot or a listing dot. (2) Drag a box to zoom (e.g. ratings 4.5 to 5); double-click to zoom out. (3) Click a legend name to hide or show the listings, the regression line or the group means | Hover shows the predicted price at that rating / a group's mean and count / a listing's rating, price, room type, guests and neighbourhood; zoom redraws the axes for the chosen area; the legend hides or shows a layer | **Sample:** 5,000 of the 36,088 rated listings, drawn at random with a fixed seed (314), with rating, price, room type, guests and neighbourhood. **Full data, summarised in R:** regression line at 501 ratings (0.00 to 5.00) from all 36,088 listings; the 5 group means (as in 6a) | 5,000 dots + 501-point line + 5 dots | Zooming into the crowded 4.5 to 5 region shows whether the higher mean at the top comes from the whole group or from a handful of expensive listings, which the static figure cannot show because the dots pile up. | **Flag:** hover on the line and on the group dots repeats numbers that a static figure can print; the zoom is the part that adds value. **Lost by sampling:** 31,088 dots (86%) are not drawn, so a single unusual listing may be missing and dense areas look lighter; the line and group means still use every listing |
| 7 | Q7. Which neighbourhoods are more expensive than Buttes-Montmartre? | Sorted bar chart | planned | Static | Read it | Nothing | The 19 neighbourhood differences from Buttes-Montmartre and the count per neighbourhood (`q07_regression_neighbourhood.csv`, `q07_price_by_neighbourhood.csv`) | 19 bars | (none) | Static |
| 8 | Q8. How do the features predict price together? | Coefficient chart (one dot per feature) | planned | Static | Read it | Nothing | Coefficients, standard errors, R² and listings used (34,818) from `q08_regression_all_features.csv` (7 features; neighbourhoods shown in fig. 11) | 7 dots with error bars | (none) | Static |
| 9 | Q9. Does each feature's slope change once the others are included? (three variables: feature, slope, model) | Paired dot chart (alone vs full model), colour = model | planned | Static | Read it | Nothing | `q09_slopes_alone_vs_full.csv` (7 features × 2 slopes, with listings used) | 14 dots | (none) | Static |
| 10 | Q10. Which single feature explains price best, and how much do they explain together? | Bar chart of R² | planned | Static | Read it | Nothing | `q10_r_squared_alone_vs_full.csv` (9 R² values with listings used) | 9 bars | (none) | Static |
| 11 | Q11. Do neighbourhood differences shrink once the features are included? (three variables: neighbourhood, difference, model) | Paired bar chart by neighbourhood, colour = model | planned | **Interactive** | Sort the neighbourhoods (by difference alone, by difference with all features, or by name); hover over a bar | Bars re-order; hover shows the neighbourhood, both differences in euros, the change and its listing count | `q11_neighbourhood_alone_vs_full.csv` (19 neighbourhoods × 2 differences, with counts) | 38 bars | Re-sorting lets the reader see which neighbourhoods move most once size and quality are accounted for, which one fixed order cannot show for both measures at once. | **Flag:** a static version sorted by the change would show the biggest movers almost as well; hover only repeats numbers that could be printed |
| 12 | Part 6 correlation check (supports Q2–Q10 and the 0.2 rule for both targets) | Heat map | **built** (`correlation_heatmap`) | **Interactive** | Hover over a cell | Hover shows the two variables, the correlation and the number of listings behind that pair | `output/tables/correlation_matrix.csv` and `correlation_matrix_rows_used.csv` (15 × 15) | 225 cells | Hover shows how many listings each pair is based on (34,877 to 43,502), which does not fit in the printed cells. | **Flag:** the correlations themselves are already printed; only the counts are new, and a footnote could give their range instead |

Not report figures: `figure_style_sample` and `figure_style_colour_vision` (they check the colour palette) are left out of the report.

## Explorer

| Part | Plan |
|---|---|
| Sub-question it serves | Q1 and Q7, and the prescriptive statement: what a traveller pays in a given neighbourhood and type of listing |
| Control 1 | **Neighbourhood**: drop-down with "All neighbourhoods" and the 20 neighbourhoods in arrondissement order. **Starting value:** All neighbourhoods |
| Control 2 | **Room type**: buttons for All, Entire home/apt, Private room, Hotel room, Shared room (in their project colours). **Starting value:** Entire home/apt |
| Chart that updates | Histogram of nightly price (log scale) for the listings that match both controls, with the median marked |
| Summary that updates | A small table: listings (count), median price, mean price, 25th and 75th percentile, and the share of listings that cost more than similar listings (`above_similar_median`, with its count). If fewer than 30 listings match, the table says "Fewer than 30 listings: treat with care" |
| Data it needs | Computed in R from all 43,502 listings, for each of the 21 × 5 = 105 combinations of the two controls: counts in 25 log-price bins, plus the summary numbers above. 36 neighbourhood × room-type combinations have fewer than 30 listings, and some have none |
| Points drawn | At most 25 bars; the whole data file is about 105 × 25 = 2,625 bin counts + 105 summary rows |
| What is lost | Individual listings: the reader sees bins and summary numbers, not single prices. The bins are fixed, so very fine detail inside a bin is hidden |
| Reason for the interaction | Each traveller cares about one neighbourhood and one kind of stay, and there are 105 combinations, too many to print as separate figures. |

## Checks

- **Every report figure is in the plan:** the three built figures (6a, 6b, 12) and every chart named in the EDA plan (1, 2, 3a, 3b, 4, 5, 7, 8, 9, 10, 11) each have a row.
- **At least three interactive figures:** 4, 6b, 11 and 12 are interactive (four). Figures 11 and 12 are flagged as ones a static version could show nearly as well, so 4 and 6b, plus the explorer, are the strongest.
- **Explorer:** two controls (neighbourhood, room type) change a chart (histogram) and a summary table.
- **5,000-point limit:** only 6b needs individual listings, and it uses a 5,000-listing sample. Every other view uses a summary of at most 225 points (the explorer's file has 2,625 bin counts, but at most 25 are drawn at once).

## Suggested set of six for the course minimum (for Kate to decide)

1. Fig. 1, histogram (Q1)
2. Fig. 4, guests by room type (Q4), **three variables**, interactive
3. Fig. 6a or 6b (Q6), line or scatter, 6b interactive
4. Fig. 9, paired dots (Q9), **three variables**
5. Fig. 11, paired bars by neighbourhood (Q11), **three variables**, interactive
6. Fig. 12, correlation heat map (required)

That is five chart forms (histogram, dots and lines, line or scatter, paired dots/bars, heat map), three figures with three or more variables, and three or four interactive figures.

## Chosen set (picked 18 Dec 2026 at Kate's request: "pick the figures you think are best, while still meeting the requirements")

| Order in report | Fig. | Sub-question | Chart form | Variables shown | In the page |
|---|---|---|---|---|---|
| 1 | 1 | Q1 typical price and range | Histogram | 1 (price) | Static |
| 2 | 4 | Q4 guests, coloured by room type | Dots and lines per group | **3** (price, guests, room type) | Interactive: room types on/off, hover |
| 3 | 6a | Q6 rating, group means | Line on a true rating scale | 2 | Static |
| 4 | 6b | Q6 rating, every listing | Scatter with regression line | 2 (plus the group means as a layer) | Interactive: zoom, hover, layers on/off |
| 5 | 9 | Q9 slopes alone vs together | Paired dot chart | **3** (feature, slope, model) | Static |
| 6 | 11 | Q11 neighbourhoods alone vs together | Paired bar chart | **3** (neighbourhood, difference, model) | Interactive: re-sort, hover |
| 7 | 12 | Correlation check (Part 6) | Heat map | 15 variables | Interactive: hover shows listings per pair |
| (explorer) | – | Q1, Q7 and the prescriptive statement | Histogram + summary table | price, neighbourhood, room type | Two controls |

**Why these:** they cover the price itself (Q1), one size feature with room type (Q4), quality (Q6, both views), the full model (Q9) and place (Q11), and the heat map is required. Q2, Q3, Q5, Q7, Q8 and Q10 are left out because their story is already carried by fig. 4 (size), fig. 9 (all slopes) and fig. 11 (neighbourhoods); their tables stay in `output/tables`.

**Requirements met:** 7 figures (minimum 6); 7 chart forms (histogram, grouped dots and lines, line, scatter, paired dots, paired bars, heat map; minimum 4); 3 figures with three or more variables shown through colour (minimum 2); the heat map is included; 4 interactive figures in the page (minimum 3), of which 4 and 6b have the strongest reasons; the explorer has two controls that change a chart and a summary table.
