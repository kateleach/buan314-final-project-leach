# Run report

_Written by `run_all.R` on 2026-12-20 18:04 with R version 4.6.1 (2026-06-24 ucrt)._

Total run time: **118.8 seconds (2.0 minutes)**.

| Script | Seconds | Status |
|---|---|---|
| `00_figure_style.R` | 1.8 | done |
| `01_download_data.R` | 8.8 | done |
| `02_audit_data.R` | 38.5 | done |
| `03_clean_data.R` | 10.8 | done |
| `04_codebook.R` | 2.2 | done |
| `05_validate_data.R` | 1.2 | done |
| `06_explore.R` | 13.8 | done |
| `07_check_figure_style.R` | 5.4 | done |
| `08_figures.R` | 6.5 | done |
| `09_model_price.R` | 9.1 | done |
| `10_model_above_median.R` | 3.9 | done |
| `11_model_cases.R` | 2.0 | done |
| `12_report_figures.R` | 5.9 | done |
| `13_report_tables.R` | 2.4 | done |
| `14_build_overleaf_zip.R` | 1.2 | done |
| `15_html_report_data.R` | 5.3 | done |

## Files written or changed (80)

- `data/processed/listings_clean.csv`
- `data/processed/listings_clean.rds`
- `docs/index.html`
- `docs/report_data.json`
- `documentation/codebook.md`
- `documentation/data_audit.md`
- `documentation/data_provenance.md`
- `documentation/wrangling_log.md`
- `output/figures/correlation_heatmap.png`
- `output/figures/figure_style_colour_vision.pdf`
- `output/figures/figure_style_colour_vision.png`
- `output/figures/figure_style_sample.pdf`
- `output/figures/figure_style_sample.png`
- `output/figures/model_price_errors_vs_predicted.pdf`
- `output/figures/model_price_errors_vs_predicted.png`
- `output/figures/model_price_predicted_vs_actual.pdf`
- `output/figures/model_price_predicted_vs_actual.png`
- `output/figures/model_yes_predicted_probability.pdf`
- `output/figures/model_yes_predicted_probability.png`
- `output/figures/q01_price_histogram.pdf`
- `output/figures/q01_price_histogram.png`
- `output/figures/q04_price_by_guests_room_type.pdf`
- `output/figures/q04_price_by_guests_room_type.png`
- `output/figures/q06_price_by_rating_line.pdf`
- `output/figures/q06_price_by_rating_line.png`
- `output/figures/q06_price_by_rating_scatter.pdf`
- `output/figures/q06_price_by_rating_scatter.png`
- `output/figures/q09_slopes_alone_vs_full.pdf`
- `output/figures/q09_slopes_alone_vs_full.png`
- `output/figures/q11_neighbourhood_alone_vs_full.pdf`
- `output/figures/q11_neighbourhood_alone_vs_full.png`
- `output/overleaf_report.zip`
- `output/tables/correlation_changes_after_cleaning.csv`
- `output/tables/correlation_matrix.csv`
- `output/tables/correlation_matrix_rows_used.csv`
- `output/tables/correlation_pairs_0.2_or_more.csv`
- `output/tables/figure_style_colour_vision_check.csv`
- `output/tables/html_data_checks.csv`
- `output/tables/model_case_predictions.csv`
- `output/tables/model_price_equation.txt`
- `output/tables/model_price_estimates.csv`
- `output/tables/model_price_fit.csv`
- `output/tables/model_price_worked_examples.csv`
- `output/tables/model_yes_confusion.csv`
- `output/tables/model_yes_equation.txt`
- `output/tables/model_yes_estimates.csv`
- `output/tables/model_yes_fit.csv`
- `output/tables/model_yes_worked_examples.csv`
- `output/tables/q01_price_summary.csv`
- `output/tables/q02_price_by_beds.csv`
- `output/tables/q02_regression_beds.csv`
- `output/tables/q03_price_by_bathroom_shared.csv`
- `output/tables/q03_price_by_bathrooms.csv`
- `output/tables/q03_regression_bathrooms.csv`
- `output/tables/q04_figure_data.csv`
- `output/tables/q04_price_by_guests.csv`
- `output/tables/q04_regression_guests.csv`
- `output/tables/q05_price_by_amenities.csv`
- `output/tables/q05_regression_amenities.csv`
- `output/tables/q06_figure_data.csv`
- `output/tables/q06_price_by_rating.csv`
- `output/tables/q06_regression_rating.csv`
- `output/tables/q07_price_by_neighbourhood.csv`
- `output/tables/q07_regression_neighbourhood.csv`
- `output/tables/q08_regression_all_features.csv`
- `output/tables/q09_slopes_alone_vs_full.csv`
- `output/tables/q10_r_squared_alone_vs_full.csv`
- `output/tables/q11_neighbourhood_alone_vs_full.csv`
- `report/static/figure_colors.css`
- `report/static/figure_colors.json`
- `report/static/generated/numbers.tex`
- `report/static/generated/tables/tab_cases.tex`
- `report/static/generated/tables/tab_cleaning.tex`
- `report/static/generated/tables/tab_codebook.tex`
- `report/static/generated/tables/tab_confusion.tex`
- `report/static/generated/tables/tab_key_variables.tex`
- `report/static/generated/tables/tab_model_fit.tex`
- `report/static/generated/tables/tab_price_model.tex`
- `report/static/generated/tables/tab_wrangling.tex`
- `report/static/generated/tables/tab_yes_model.tex`
