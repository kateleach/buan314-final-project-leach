# Interpretations of the exploration results (Q1 to Q11)

Based on Kate's own findings (19 Dec 2026), expanded at her request into report-ready interpretations. Every number comes from the tables in `output/tables` named under each point, and the count behind each number is given. All results describe associations between listings in the September 2026 Paris data; they do not show that a feature causes a higher or lower price.

## 1. What a Paris listing costs per night (Q1)

The typical Paris Airbnb listing costs **€218 per night** (the median), and the middle half of listings cost between **€139 and €358.40**. The mean is higher, at **€322.91**, because a smaller number of very expensive listings pull the average up (the mean is €104.91 above the median). Prices run from €10.38 to €9,904.96. All figures use the 43,502 listings in the processed data.
*Source: `q01_price_summary.csv`.*

## 2. Beds (Q2)

Most listings are small: **74.8%** have one or two beds (44.75% with 1 bed, 30.05% with 2). Listings with more beds tend to cost more. The mean price rises from **€204.91** for 1 bed to €323.42 for 2, €482.72 for 3, €597.28 for 4 and **€785.88 for 5 beds**, about €115 to €190 more with each extra bed in this range. Above 5 beds the pattern is uneven (the mean dips at 6 and 8 beds), and groups above 8 beds have fewer than 30 listings each. In almost every group the mean is higher than the median, so a few expensive listings raise each group's average.

On its own, each additional bed is associated with about **€132.63 more per night** (41,787 listings; R² = 0.1211).
*Source: `q02_price_by_beds.csv`, `q02_regression_beds.csv`.*

## 3. Bathrooms (Q3)

**96.24%** of listings (41,868 of 43,502) have a private bathroom. Listings with a shared bathroom have a mean price of **€144.55**, compared with **€329.62** for listings with a private one, a difference of about **€185 per night** (43,460 listings with bathroom information).

Listings with more bathrooms generally cost more: the mean rises from €254.99 for one bathroom to €596.64 for two and €984.03 for three. On its own, each additional bathroom is associated with about **€293.57 more per night** (43,460 listings; R² = 0.1402). Groups with more than five bathrooms are very small, and their averages jump around.
*Source: `q03_price_by_bathroom_shared.csv`, `q03_price_by_bathrooms.csv`, `q03_regression_bathrooms.csv`.*

## 4. Guest capacity (Q4)

Listings that host more guests tend to cost more. The mean price climbs from **€116.86** for one guest to €337.03 for four, €577.87 for six and **€1,126.85 for eleven**. Beyond eleven guests the averages become irregular (for example, €1,122.11 for 12, €2,578.85 for 13 and €1,870.66 for 16), and the 13, 14 and 15-guest groups each have fewer than 30 listings, so those averages are less reliable. On its own, each additional guest is associated with about **€93.90 more per night** (43,502 listings). Guest capacity explains more of the spread in price than any other single feature (R² = 0.1491).
*Source: `q04_price_by_guests.csv`, `q04_regression_guests.csv`.*

## 5. Amenities (Q5)

The number of amenities has only a weak relationship with price. On its own, each additional amenity listed is associated with about **€2.79 more per night** (43,454 listings). Amenities explain less than 1% of the spread in price (R² = 0.007), compared with about 12–15% for beds, bedrooms, bathrooms or guests. Holding the other features fixed, the amount falls to **€1.15 per amenity** (Q8).
*Source: `q05_regression_amenities.csv`, `q08_regression_all_features.csv`, `q10_r_squared_alone_vs_full.csv`.*

## 6. Rating (Q6)

Higher-rated listings tend to cost a little more, mainly at the top of the scale. The mean price is about the same for listings rated below 4.8 (**€257 to €268**) and rises to **€288.94** for ratings of 4.8 to below 4.9 and **€322.49** for ratings of 4.9 to 5. On its own, each additional rating point is associated with about **€38.73 more per night** (36,088 rated listings), but rating explains almost none of the spread in price (R² = 0.0021). The 7,414 listings with no rating are not included.
*Source: `q06_price_by_rating.csv`, `q06_regression_rating.csv`.*

## 7. Neighbourhoods (Q7)

Élysée is the most expensive neighbourhood by both measures: its mean is **€519.89** and its median **€348.35** (1,854 listings). By median price, Louvre is second (€329.66, 1,330 listings); by mean, Passy is second (€466.98, 2,958 listings), because Passy has some very expensive listings. Ménilmontant is the most affordable by both measures, with a mean of **€198.13** and a median of **€148.33**; it holds **4.35%** of listings (1,891). Compared with Buttes-Montmartre, Élysée listings average €267.18 more and Ménilmontant listings €54.59 less (43,502 listings; R² = 0.0388).
*Source: `q07_price_by_neighbourhood.csv`, `q07_regression_neighbourhood.csv`.*

## 8. All features together (Q8)

With bedrooms, beds, bathrooms, shared bathroom, guests, amenities, rating and neighbourhood in one model (34,818 listings), each amount shows the price difference for one feature **holding the others fixed**. Holding the others fixed, each additional bathroom is associated with **€115.29** more per night, each additional guest with **€48.58**, each bedroom with **€39.95**, each rating point with **€29.25** and each amenity with **€1.15**; a shared bathroom is associated with **€20.20** less.

The amount for beds is **−€5.02** per bed. This does not contradict Q2. On its own, a bed is associated with €132.63 more because listings with more beds also have more bedrooms, bathrooms and guest capacity. Once those are held fixed, an extra bed adds almost nothing, and a listing with more beds for the same number of guests and rooms is slightly cheaper.

The intercept (**−€274.11**) is the model's starting point: the predicted price for a listing with zero of every number feature, a rating of 0, a private bathroom, in Buttes-Montmartre. No real listing looks like that (every listing has at least one guest and one amenity), so the intercept has no practical meaning on its own; it only anchors the equation.
*Source: `q08_regression_all_features.csv`.*

## 9. How each feature's amount changes in the full model (Q9)

Every feature's amount shrinks once the other features are held fixed. Bathrooms fall from €293.57 to €115.29 per bathroom, bedrooms from €182.69 to €39.95, guests from €93.90 to €48.58, rating from €38.73 to €29.25 and amenities from €2.79 to €1.15. Beds changes direction, from €132.63 to −€5.02. The price gap for a shared bathroom narrows from €185.07 to €20.20 less. This happens because these features go together: larger listings tend to have more beds, bedrooms, bathrooms and guest capacity at once, so each feature's amount on its own also carries part of the others.
*Source: `q09_slopes_alone_vs_full.csv` (alone: 36,088 to 43,502 listings; full model: 34,818).*

## 10. How much of the spread in price the features account for (Q10)

Together, bedrooms, beds, bathrooms, shared bathroom, guests, amenities, rating and neighbourhood account for about **32%** of the spread in nightly price across these listings (R² = 0.3195, 34,818 listings). Guest capacity alone accounts for 14.9%, bathrooms 14.0%, bedrooms 13.8% and beds 12.1%; neighbourhood alone 3.9%, amenities 0.7%, shared bathroom 0.6% and rating 0.2%. This measures how well the model fits these listings, not how well it would predict listings it has not seen.
*Source: `q10_r_squared_alone_vs_full.csv`.*

## 11. Neighbourhood differences once features are matched (Q11)

Comparing listings with the same features (holding the other predictors fixed), a listing in Élysée costs about **€166 more per night** than one in Buttes-Montmartre (€166.34, 34,818 listings), down from €267.18 when neighbourhood is used alone (43,502 listings). Most expensive neighbourhoods' gaps shrink in the same way: Passy falls from €214.27 to €96.81, Bourse from €156.64 to €88.12 and Opéra from €140.64 to €84.48. Part of what makes these areas look expensive is the kind of listings there, which tend to be larger. Even with features matched, the central neighbourhoods remain the most expensive (Élysée €166.34, Louvre €147.32, Palais-Bourbon €133.09 more than Buttes-Montmartre). The cheapest neighbourhoods change little: Buttes-Chaumont stays about €47 below Buttes-Montmartre (−€46.81 alone, −€47.80 with features), and Ménilmontant moves from €54.59 to €42.93 below.
*Source: `q11_neighbourhood_alone_vs_full.csv`.*

## 12. Price model (Part 8)

The price model predicts the nightly price of a listing in euros from the number of guests it accommodates, bathrooms, bedrooms, neighbourhood, room type and days available in the next 30 days, using 43,449 listings (53 were left out for a missing bathroom or bedroom count). Each slope describes the difference in price associated with one predictor while holding the other predictors fixed. For example, each additional bathroom is associated with about €139.11 more per night and each additional guest with about €45.78 more, and an Élysée listing is predicted at about €147.57 more than a comparable Buttes-Montmartre listing. These are associations, not causes. The model accounts for about 26% of the variation in nightly price (R² = 0.2604), and its typical prediction error is €391.45 (RMSE), which is larger than the median price of €218, so its predictions are limited. Both measures were calculated on the same listings the model was fitted on, so they describe how well it fits these listings, not how well it would predict new ones. The model also gives 509 listings a predicted price below €0.

## 13. Yes/no model (Part 8)

The yes/no model is a linear probability model that predicts the probability that a listing costs more than the median of similar listings (same guest count, neighbourhood and room type), using 35,920 listings (7,582 were left out, mostly for having no rating). Holding the other predictors fixed, a shared bathroom is associated with a probability about 17.7 percentage points lower, and each additional open day in the next 30 days with about 1.3 percentage points higher. Calling a prediction of 0.5 or more a "yes", the model classifies 64.53% of listings correctly, compared with 51.85% from always guessing "no", the more common outcome. Its R² is 0.1090. These figures were measured on the same listings the model was fitted on. As is usual for a linear probability model, some predictions fall outside 0 to 1: 286 below 0 (0.80%) and 46 above 1 (0.13%).