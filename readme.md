# Food Delivery Analysis

An end-to-end data analysis of 15,000 food delivery orders covering **order trends, delivery times, cancellations and customer ratings**, using **Python** and **SQL**.

## Tools
Python (pandas, matplotlib, seaborn), SQL (SQLite), Power BI, Jupyter Notebook


## Project structure
- `notebooks/analysis.ipynb`: data checks, SQL analysis, charts and insights
- `sql/queries.sql`: all SQL queries used
- `images/`: charts
- `images/dashboard.png`: Power BI dashboard screenshot

## How to run
1. Download the dataset from the Kaggle link above and place the CSV in a `data/` folder.
2. Install the libraries: `pip install pandas numpy matplotlib seaborn jupyter`
3. Open `notebooks/analysis.ipynb` and update the CSV file name in the first cell if needed.
4. Run all cells. The notebook builds a SQLite database and runs the SQL queries.

## Data cleaning
- No duplicate rows or order IDs.
- Missing values only in `customer_rating`, `delivery_partner_rating` and `tip_amount` (1% each), left as-is.
- Cancelled orders still contain delivery times and ratings, so delivery time and rating analysis uses non-cancelled orders only.

## Key findings
1. **Demand is evenly spread** across hours and months, with no clear peaks.
2. **Distance drives delivery time:** 56 min for 0-10 km up to 131 min for 30-40 km (about 25 extra minutes per 10 km).
3. **Traffic and weather drive cancellations:** the rate rises from about 10% in the lowest group to 16-17% in the highest group for both factors (overall 13.35%).
4. **Delays are costly:** delayed orders are refunded 12.6% of the time vs 3.2% for on-time orders.
5. **Ratings don't depend on delivery speed** (about 3.99 for both on-time and delayed orders).

## Dashboard
![Power BI Dashboard](images/dashboard.png)

An interactive one-page dashboard built in Power BI with DAX measures (total orders, cancellation rate, average delivery time, refund rate) and filters for city tier and month. The `.pbix` file is not included because it embeds the Kaggle dataset.

## Charts
![Orders by hour](images/orders_by_hour.png)
![Delivery time by distance](images/delivery_time_by_distance.png)
![Cancellation by traffic](images/cancel_by_traffic_level_score.png)
![Cancellation by weather](images/cancel_by_weather_severity_score.png)
![Rating on-time vs delayed](images/rating_ontime_vs_delayed.png)

## Recommendations
- Send proactive updates or rider incentives during high-traffic and bad-weather conditions.
- Review the delivery radius, since about half of delivered orders come from beyond 20 km.
- Track refund costs on delayed orders.

## Author
J. Srineeja