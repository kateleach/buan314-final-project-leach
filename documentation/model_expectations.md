# Expected and actual slope directions for the Part 8 models

Room type and neighbourhood are categories, so each category gets its own expected direction compared with the comparison category (Entire home/apt; Buttes-Montmartre). For example: "Private room: − (cheaper than an entire home)".

**Kate fills in the "Expected direction" column** (+ = higher value goes with a higher price or probability, − = lower), then explains any slope that came out the other way. Where Kate already wrote an expectation before fitting, in `documentation/eda_plan.md` ("What I expect", 18 Dec 2026), it is quoted. Expectations added after the models were fitted are marked as such.

Actual values come from `output/tables/model_price_estimates.csv` and `output/tables/model_yes_estimates.csv`.

## Price model (price in euros per night; 43,449 listings)

| Predictor | Expected direction (Kate) | Written before fitting? | Actual estimate | Same as expected? | Explanation if not (Kate) |
|---|---|---|---|---|---|
| Guests (`accommodates`) | + (EDA plan Q4: "Yes") | Yes | +45.78 per guest | Yes | |
| Bathrooms | + (EDA plan Q3: "Yes") | Yes | +139.11 per bathroom | Yes | |
| Bedrooms | + | No (19 Dec 2026, after fitting) | +49.75 per bedroom | Yes | |
| Days available in the next 30 (`availability_30`) | − ("less days available, more expensive") | No (19 Dec 2026, after fitting) | +10.53 per day | **No** | I believed that as the number of days a listing is available decreases, the price will increase. I believe hosts will see the high demand for the property and potentially increase the price. Or, their listing may be popular, so they are able to price it highly the more booked out it is. |
| Room type: Private room (vs Entire home/apt) | | | +57.50 | | |
| Room type: Hotel room (vs Entire home/apt) | | | +129.48 | | |
| Room type: Shared room (vs Entire home/apt) | | | −131.13 | | |
| Neighbourhood (vs Buttes-Montmartre) | Central areas higher (EDA plan Q7: "Yes") | Yes | −75.57 (Buttes-Chaumont) to +147.57 (Élysée) | | |

## Yes/no model (probability of costing more than similar listings; 35,920 listings)

| Predictor | Expected direction (Kate) | Written before fitting? | Actual estimate | Same as expected? | Explanation if not (Kate) |
|---|---|---|---|---|---|
| Days available in the next 30 | − ("less days available, more expensive") | No (19 Dec 2026, after fitting) | +0.01299 per day | **No** | It is a small increase in price. My guess would be that because the listing has not been booked, it may be because it is less affordable. Guests may chose to book more inexpensive listings, so those with a higher price might still be available. |
| Minimum nights | + | No (19 Dec 2026, after fitting) | −0.00334 per night | **No** | There was a small negative slope. A more expensive booking may be able to accept guests for a shorter stay, whereas a less expensive booking may force a longer stay to make cleaning fees worthwhile, etc. |
| Shared bathroom (yes vs no) | − ("would be less expensive") | No (19 Dec 2026, after fitting) | −0.17714 | Yes | |
| Rating | + | No (19 Dec 2026, after fitting) | +0.15263 per rating point | Yes | |
| Amenities | + | No (19 Dec 2026, after fitting) | +0.00549 per amenity | Yes | |
| Bathrooms | | | +0.04399 per bathroom | | |
