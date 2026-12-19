# Interpretations (Kate's own words)

Kate's interpretations of the exploration and model results, copied exactly as she wrote them on 19 Dec 2026. Claude checked them against the estimates in `output/tables` (see prompt log entry 76) but did not rewrite them. Sentence 12 was added at Kate's request, with the corrected number she approved.

The estimates for both models are in output/tables. My interpretation is:

1. This is a summary of the average nightly price of airbnb listings in Paris.
2. More than half the listings have 1-2 beds. As the number of beds increases, the average nightly price increases by about 100 to 200 euros a night, depending on the number of beds. The mean tends to be larger than the median. Each additional bed is about 132 euros more per night
3. 96% of listings do not have a shared bathroom. If they do, their average nightly price is about 200 euros less than those without a shared bathroom. As the number of bathrooms increases, the mean nightly price increases.
4. As the number of guests increases, the mean nightly price goes up, until about 11 guests, where after that it levels off.
5. The number of amenities does not impact price as significantly as other factors, since the slope is 2.787. Each additional amenity adds about 2 euros more per night on average.
6. As the rating score goes up, the average nightly price increases. Each additional point in review score rating is tied to about 38 more euros per night.
7. Élysée and Louvre are the most expensive neighborhoods to stay. Ménilmontant is most affordabe, but only about 4.35% of the listings are in that neighborhood.
8. In my price regression using all features, I am confused on the interpretation of the intercept for number of beds being -5. From Q2, shouldn't additional beds increase price? Additonally, why is the intercept for the regression equation -274. What does that mean in interpretation? A listing with nothing is -274 euros?
9. The impact of overall guest rating, number of amenities listed, maximum number of guests, number of bathrooms, number of beds, number of bedrooms on price goes down when used in the full regression model to predict price. Having a share bathroom saves less in the full regression with other predictors than it does independently predicting price
10. Using bedrooms, beds, bathrooms, shared bathroom, maximum number of guests, amenity count, review score rating, and neighborhood, we are able to predict about 31% of the spread in price
11. I am having trouble interpreting the results from question 11.
12. A listing in Élysée costs about €166 more per night than a listing in Buttes-Montmartre with the same features (holding the other predictors fixed). (Q11: €166.34 with all features, 34,818 listings; €267.18 with neighbourhood alone, 43,502 listings.)
