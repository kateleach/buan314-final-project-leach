# Expected and actual slope directions for the Part 8 models

**Kate fills in the "Expected direction" column** (+ = higher value goes with a higher price or probability, − = lower), then explains any slope that came out the other way. Where Kate already wrote an expectation before fitting, in `documentation/eda_plan.md` ("What I expect", 18 Dec 2026), it is quoted. Expectations added after the models were fitted are marked as such.

Actual values come from `output/tables/model_price_estimates.csv` and `output/tables/model_yes_estimates.csv`.

## Price model (price in euros per night; 43,449 listings)

| Predictor | Expected direction (Kate) | Written before fitting? | Actual estimate | Same as expected? | Explanation if not (Kate) |
|---|---|---|---|---|---|
| Guests (`accommodates`) | + (EDA plan Q4: "Yes") | Yes | +45.78 per guest | | |
| Bathrooms | + (EDA plan Q3: "Yes") | Yes | +139.11 per bathroom | | |
| Bedrooms | | | +49.75 per bedroom | | |
| Days available in the next 30 (`availability_30`) | | | +10.53 per day | | |
| Room type: Private room (vs Entire home/apt) | | | +57.50 | | |
| Room type: Hotel room (vs Entire home/apt) | | | +129.48 | | |
| Room type: Shared room (vs Entire home/apt) | | | −131.13 | | |
| Neighbourhood (vs Buttes-Montmartre) | Central areas higher (EDA plan Q7: "Yes") | Yes | −75.57 (Buttes-Chaumont) to +147.57 (Élysée) | | |

## Yes/no model (probability of costing more than similar listings; 35,920 listings)

| Predictor | Expected direction (Kate) | Written before fitting? | Actual estimate | Same as expected? | Explanation if not (Kate) |
|---|---|---|---|---|---|
| Days available in the next 30 | | | +0.01299 per day | | |
| Minimum nights | | | −0.00334 per night | | |
| Shared bathroom (yes vs no) | | | −0.17714 | | |
| Rating | | | +0.15263 per rating point | | |
| Amenities | | | +0.00549 per amenity | | |
| Bathrooms | | | +0.04399 per bathroom | | |
