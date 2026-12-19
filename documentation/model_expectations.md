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
| Days available in the next 30 (`availability_30`) | − ("less days available, more expensive") | No (19 Dec 2026, after fitting) | +10.53 per day | **No** | I expected listings with fewer open days to cost more: hosts who see high demand may raise their price, and popular listings may be able to charge more the more booked they are. The estimate shows the opposite, so a likely reason is that higher-priced listings are booked less often and therefore have more open days. |
| Room type: Private room (vs Entire home/apt) | − (a private room should cost less than an entire home, since the guest has only part of the property) | No (19 Dec 2026, after fitting) | +57.50 | **No** | The model compares listings with the same number of guests, bedrooms and bathrooms. A private room that matches an entire home on all of these is unusual, such as a room in a guesthouse, bed-and-breakfast or boutique property, and such listings may be priced more like hotel stays, which would explain why they come out higher once size is held fixed. |
| Room type: Hotel room (vs Entire home/apt) | + (a hotel room should cost more than an entire home, given hotel services and typically central locations) | No (19 Dec 2026, after fitting) | +129.48 | Yes | |
| Room type: Shared room (vs Entire home/apt) | − (a shared room should cost less than an entire home, since the guest shares the space with others) | No (19 Dec 2026, after fitting) | −131.13 | Yes | |
| Neighbourhood (vs Buttes-Montmartre) | Central areas higher (EDA plan Q7: "Yes") | Yes | −75.57 (Buttes-Chaumont) to +147.57 (Élysée); central areas (Élysée, Palais-Bourbon, Louvre, Luxembourg, Passy) are highest | Yes | |

## Yes/no model (probability of costing more than similar listings; 35,920 listings)

| Predictor | Expected direction (Kate) | Written before fitting? | Actual estimate | Same as expected? | Explanation if not (Kate) |
|---|---|---|---|---|---|
| Days available in the next 30 | − ("less days available, more expensive") | No (19 Dec 2026, after fitting) | +0.01299 per day | **No** | Each open day is associated with about 1.3 percentage points higher probability of costing more than similar listings. A likely reason is that listings priced above similar ones are less affordable, so guests book cheaper options first and the pricier listings stay available longer. |
| Minimum nights | + | No (19 Dec 2026, after fitting) | −0.00334 per night | **No** | The slope is small and negative (about 0.3 percentage points lower per extra minimum night). A likely reason is that pricier listings can accept short stays, while cheaper listings may require longer stays to make cleaning and turnover costs worthwhile. |
| Shared bathroom (yes vs no) | − ("would be less expensive") | No (19 Dec 2026, after fitting) | −0.17714 | Yes | |
| Rating | + | No (19 Dec 2026, after fitting) | +0.15263 per rating point | Yes | |
| Amenities | + | No (19 Dec 2026, after fitting) | +0.00549 per amenity | Yes | |
| Bathrooms | + (listings with more bathrooms should be more likely to cost more than similar listings) | No (19 Dec 2026, after fitting) | +0.04399 per bathroom | Yes | |
