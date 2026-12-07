# Bank Customer Churn Analysis

I analyzed 10,000 bank customer records to answer two questions. Which groups accounted for the most departures? How many of the customers who left could a model identify? Overall, **2,037 customers left the bank (20.37%)**. Inactive customers with one product accounted for 924 of those departures.

## Preparing the data

I checked the 14 columns in Excel for missing values, duplicate customer IDs, invalid values, and inconsistent labels. All 10,000 customers had a unique ID, and the audit found no missing values. [Raw data](data/raw/Churn_Modelling.csv) · [Audit results](data/Churn_Modelling%28Data_Audit%29.csv)

I loaded the CSV into PostgreSQL as `bank.customers_raw`. To make the cleaning repeatable, I wrote SQL to trim text, convert blank text to nulls, and standardize country and gender labels. I exported the resulting `bank.customers_cleaned` table for use in Python. It retained all 10,000 records. [SQL scripts](sql/) · [Cleaned data](data/processed/Churn_Modelling_cleaned.csv)

## Where customers were leaving

I calculated churn as the share of customers in each group with `exited = 1`. I started with country and age in SQL, then used Python to compare customers by age within each country and by activity status and product count. [Exploratory analysis notebook](notebooks/01_eda_bank_churn.ipynb)

| Comparison | What I found |
| --- | --- |
| Country and age | Germany had the highest churn rate in each of the four age groups. Among German customers aged 50+, 245 of 400 left (61.25%). |
| Activity among one-product customers | 924 of 2,521 inactive customers left (36.65%), compared with 485 of 2,563 active customers (18.92%). The 924 departures represented **45.4% of everyone who left**. |
| Number of products | All 60 four-product customers left. The one-product group accounted for the most departures, with 1,409 among 5,084 customers. |

## What the customer segments showed

I standardized age, tenure, balance, and product count, and tested K-means with two through six clusters. I chose four clusters after comparing their profiles and silhouette scores (0.283 for four clusters and 0.281 for five). I then used the observed churn labels to see how many customers had left each segment. [Segmentation notebook](notebooks/02_customer_segmentation.ipynb)

| Segment | Customers | Departures | Churn rate |
| --- | ---: | ---: | ---: |
| Customers with a balance and one product | 3,471 | **713** | 20.54% |
| Highest median age (57 years) | 1,318 | 605 | **45.90%** |
| Customers with a balance and about two products on average | 1,992 | 410 | 20.58% |
| Mostly zero-balance customers | 3,219 | 309 | 9.60% |

The segment with the highest median age had the highest proportion of customers leave. The larger, one-product segment with a balance accounted for **35.0% of all departures**.

## How well the model detected churn

I set aside 2,000 customers for the final test. I used 6,400 to train a majority-class baseline, Logistic Regression, and Random Forest, and 1,600 to compare them. Random Forest had the highest validation average precision (0.691, compared with 0.449 for Logistic Regression and 0.204 for the baseline), so I refit it on all 8,000 training customers. [Prediction notebook](notebooks/03_churn_prediction.ipynb)

| Random Forest on the test set | Result |
| --- | ---: |
| Accuracy | 86.95% |
| Churn precision | 83.18% |
| Churn recall | 44.96% |
| Average precision | 0.690 |

Of the **220 customers the model flagged**, 183 actually left. Of the **407 customers who actually left**, the model found those same 183 and missed 224.

## What I would recommend to the bank

1. **Pilot a service check-in with inactive, one-product customers.** This group made up 25.2% of customers (2,521 of 10,000) and accounted for 45.4% of departures (924 of 2,037). I would ask what made the account difficult or less useful to use, record the reasons customers give, and offer help with the issue they identify. To evaluate the pilot, randomly assign eligible customers to a check-in or usual service. Compare churn over the same follow-up period and calculate the cost per additional customer retained.

2. **Investigate the customer experience in Germany.** Germany recorded 814 departures among 2,509 customers, almost the same number as France's 810 among 5,014. Within Germany, customers aged 50+ had the highest churn rate (61.25%), while the 40–49 group had more departures (334 versus 245). I would review exit feedback and support cases from both age groups to see whether a recurring service issue warrants a targeted trial.

3. **Choose whom to contact based on the team's capacity.** At its current threshold, Random Forest missed more customers who left (224) than it detected (183). If the team can call 100 customers, I would rank the validation customers by predicted churn risk for each model and count actual departures among the top 100. That comparison would help choose between Random Forest and Logistic Regression for a limited call list. The outreach pilot would then show whether those calls actually improve retention.

## Power BI report

I built four pages to show the overall results, compare churn rates alongside group sizes, explore the four customer segments, and explain the predictions. The report opens in Power BI Desktop. [Download the report](powerbi/Bank_Churn_Portfolio.pbix)

![Bank Churn Overview with customer counts and churn rates by country, age, activity, and product count](powerbi/Image/Bank%20Churn%20Overview.png)

View the other pages on GitHub: [Churn Patterns](powerbi/Image/Churn%20Patterns.png) · [Customer Segments](powerbi/Image/Customer%20Segments.png) · [Churn Prediction](powerbi/Image/Churn%20Prediction.png)

## How to run the analysis

**Python in Google Colab.** Upload the included cleaned CSV to `My Drive/Project/Churn_Modelling_cleaned.csv`. Open the notebooks in order (01 exploration, 02 segmentation, 03 prediction), connect Google Drive when prompted, and run all cells in each notebook. Each reads the same CSV independently. For local Jupyter, replace the Drive setup in the first code cell with the following when running from the `notebooks/` folder. The notebooks use pandas, NumPy, Matplotlib, and scikit-learn.

```python
import pandas as pd

df = pd.read_csv("../data/processed/Churn_Modelling_cleaned.csv")
```

**PostgreSQL from the raw CSV.** To rebuild the clean table, create an empty database named `bank_churn_rebuild`. From the project root, run the command below using your PostgreSQL account.

```powershell
psql -h localhost -U postgres -d bank_churn_rebuild -f sql/run_pipeline.psql
```

The script imports the raw CSV, builds the clean table, runs the analysis queries, and **overwrites the cleaned CSV**. To reproduce the published clusters and test metrics, use the included CSV in its original row order. Run the SQL rebuild in a separate copy to keep that file. The export sorts the same records by `row_number`, which changes cluster fitting and which customers enter the seeded train/test split.
