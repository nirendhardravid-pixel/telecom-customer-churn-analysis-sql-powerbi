CREATE TABLE telco_churn (
    customerID VARCHAR(30),
    gender VARCHAR(10),
    SeniorCitizen INT,
    Partner VARCHAR(10),
    Dependents VARCHAR(10),
    tenure INT,
    PhoneService VARCHAR(10),
    MultipleLines VARCHAR(30),
    InternetService VARCHAR(30),
    OnlineSecurity VARCHAR(30),
    OnlineBackup VARCHAR(30),
    DeviceProtection VARCHAR(30),
    TechSupport VARCHAR(30),
    StreamingTV VARCHAR(30),
    StreamingMovies VARCHAR(30),
    Contract VARCHAR(30),
    PaperlessBilling VARCHAR(10),
    PaymentMethod VARCHAR(50),
    MonthlyCharges DECIMAL(10,2),
    TotalCharges VARCHAR(30),
    Churn VARCHAR(10)
);

drop table telco_churn;

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/dravi/Downloads/telco_churn.csv.csv'
INTO TABLE telco_churn
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

STEP 1:

select * from telco_churn;


STEP 2: Understand Your Dataset
Your dataset contains 21 columns and 7,043 records.

First, check all records.

SELECT * 
FROM telco_churn;

Check total number of customers:

SELECT COUNT(*) AS total_customers
FROM telco_churn;

Check columns:

DESCRIBE telco_churn;

Check unique customers:

SELECT COUNT(DISTINCT customerID) AS unique_customers
FROM telco_churn;


STEP 3: Data Cleaning
Before performing analysis, we need to check data quality.
3.1 Check duplicate customers

SELECT customerID, COUNT(*) AS duplicate_count
FROM telco_churn
GROUP BY customerID
HAVING COUNT(*) > 1;

3.2 Check NULL values

SELECT
    COUNT(*) AS total_records,
    SUM(customerID IS NULL) AS null_customerID,
    SUM(gender IS NULL) AS null_gender,
    SUM(tenure IS NULL) AS null_tenure,
    SUM(Churn IS NULL) AS null_churn
FROM telco_churn;

3.3 Check blank values in TotalCharges
Your uploaded dataset has 11 blank values in TotalCharges.

SELECT *
FROM telco_churn
WHERE TRIM(TotalCharges) = '';

3.4 Convert TotalCharges into numeric format
Currently, TotalCharges is stored as VARCHAR.

For analysis, it should be numeric.

First, create a cleaned table:

drop  table telco_churn_clean;

SELECT *,
  CASE
    WHEN tenure <= 12 THEN '0-12 Months'
    WHEN tenure <= 24 THEN '13-24 Months'
    WHEN tenure <= 48 THEN '25-48 Months'
    ELSE '49+ Months'
  END AS tenure_group,
  CASE
    WHEN tenure <= 12 THEN 1
    WHEN tenure <= 24 THEN 2
    WHEN tenure <= 48 THEN 3
    ELSE 4
  END AS tenure_sort
FROM telco_churn;


CREATE TABLE telco_churn_clean AS
SELECT
    customerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents,
    tenure,
    PhoneService,
    MultipleLines,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,
    CAST(NULLIF(TRIM(TotalCharges), '') AS DECIMAL(10,2))
        AS TotalCharges,
    Churn
FROM telco_churn;

Now check:

DESCRIBE telco_churn_clean;

Why are we doing this?

Because we cannot correctly perform SUM, AVG and other numerical calculations on VARCHAR data.


STEP 4: Basic SQL Analysis
Business Question 1: What is the total number of customers?

SELECT COUNT(*) AS total_customers
FROM telco_churn_clean;

Business Question 2: How many customers have churned?

SELECT COUNT(*) AS churned_customers
FROM telco_churn_clean
WHERE Churn = 'Yes';

Business Question 3: How many customers are retained?

SELECT COUNT(*) AS retained_customers
FROM telco_churn_clean
WHERE Churn = 'No';

Business Question 4: What are the different contract types?

SELECT DISTINCT Contract
FROM telco_churn_clean;

Business Question 5: What are the different payment methods?

SELECT DISTINCT PaymentMethod
FROM telco_churn_clean;



STEP 5: Aggregate Functions
Company-level analysis-ku aggregate functions romba important.
5.1 Total customers

SELECT COUNT(*) AS total_customers
FROM telco_churn_clean;

5.2 Average monthly charges

SELECT ROUND(AVG(MonthlyCharges),2) AS avg_monthly_charges
FROM telco_churn_clean;

5.3 Maximum monthly charges

SELECT MAX(MonthlyCharges) AS highest_monthly_charge
FROM telco_churn_clean;

5.4 Minimum monthly charges

SELECT MIN(MonthlyCharges) AS lowest_monthly_charge
FROM telco_churn_clean;

5.5 Total revenue

SELECT SUM(MonthlyCharges) AS total_monthly_revenue
FROM telco_churn_clean;



STEP 6: GROUP BY Analysis

6.1 Gender-wise customer count

SELECT
    gender,
    COUNT(*) AS total_customers
FROM telco_churn_clean
GROUP BY gender;

6.2 Contract-wise customer count

SELECT
    Contract,
    COUNT(*) AS total_customers
FROM telco_churn_clean
GROUP BY Contract;

6.3 Payment method-wise customer count

SELECT
    PaymentMethod,
    COUNT(*) AS total_customers
FROM telco_churn_clean
GROUP BY PaymentMethod;

6.4 Internet service-wise churn count

SELECT
    InternetService,
    COUNT(*) AS total_customers
FROM telco_churn_clean
WHERE Churn = 'Yes'
GROUP BY InternetService;

6.5 Contract-wise churn analysis

SELECT
    Contract,
    Churn,
    COUNT(*) AS customer_count
FROM telco_churn_clean
GROUP BY Contract, Churn
ORDER BY Contract;

STEP 7: HAVING Clause

- WHERE filters individual records.
- HAVING filters aggregated results.
Example:

Find contract types having more than 1,000 customers.

SELECT
    Contract,
    COUNT(*) AS total_customers
FROM telco_churn_clean
GROUP BY Contract
HAVING COUNT(*) > 1000;

Find payment methods with average monthly charges above 60.

SELECT
    PaymentMethod,
    ROUND(AVG(MonthlyCharges),2) AS avg_charges
FROM telco_churn_clean
GROUP BY PaymentMethod
HAVING AVG(MonthlyCharges) > 60;

CREATE TABLE customers (
    customerID VARCHAR(30) PRIMARY KEY,
    gender VARCHAR(10),
    SeniorCitizen INT,
    Partner VARCHAR(10),
    Dependents VARCHAR(10)
);

drop table customers;

DROP TABLE customer_billing;

DROP TABLE customers;

RENAME TABLE customers TO customer_details;

INSERT INTO customers
SELECT
    customerID,
    gender,
    SeniorCitizen,
    Partner,
    Dependents
FROM telco_churn_clean;

CREATE TABLE customer_billing (
    customerID VARCHAR(30) PRIMARY KEY,
    tenure INT,
    MonthlyCharges DECIMAL(10,2),
    TotalCharges DECIMAL(10,2),
    FOREIGN KEY (customerID)
    REFERENCES customers(customerID)
);

INSERT INTO customer_billing
SELECT
    customerID,
    tenure,
    MonthlyCharges,
    TotalCharges
FROM telco_churn_clean;

SHOW TABLES;

STEP 8: JOINS

SELECT
    c.customerID,
    c.gender,
    b.MonthlyCharges,
    b.TotalCharges
FROM customers c
INNER JOIN customer_billing b
ON c.customerID = b.customerID;



STEP 9: SUBQUERIES
Objective: Solve business problems using nested queries.
9.1 Find customers whose MonthlyCharges are above average.

SELECT *
FROM telco_churn_clean
WHERE MonthlyCharges >
(
    SELECT AVG(MonthlyCharges)
    FROM telco_churn_clean
);

9.2 Find customers whose tenure is greater than average tenure.

SELECT customerID, tenure
FROM telco_churn_clean
WHERE tenure >
(
    SELECT AVG(tenure)
    FROM telco_churn_clean
);

9.3 Find the highest-paying customers.

SELECT *
FROM telco_churn_clean
WHERE MonthlyCharges =
(
    SELECT MAX(MonthlyCharges)
    FROM telco_churn_clean
);

9.4 Find customers who have churned and pay above average charges.

SELECT customerID, MonthlyCharges, Churn
FROM telco_churn_clean
WHERE Churn = 'Yes'
AND MonthlyCharges >
(
    SELECT AVG(MonthlyCharges)
    FROM telco_churn_clean
);

STEP 10: CTE (Common Table Expression)
Objective: Simplify complex SQL queries and improve readability.
10.1 Contract-wise customer count

WITH contract_analysis AS
(
    SELECT
        Contract,
        COUNT(*) AS total_customers
    FROM telco_churn_clean
    GROUP BY Contract
)
SELECT *
FROM contract_analysis;

10.2 Contract-wise churn percentage

WITH churn_analysis AS
(
    SELECT
        Contract,
        COUNT(*) AS total_customers,
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        AS churned_customers
    FROM telco_churn_clean
    GROUP BY Contract
)
SELECT
    Contract,
    total_customers,
    churned_customers,
    ROUND(churned_customers * 100.0 / total_customers, 2)
    AS churn_percentage
FROM churn_analysis;

10.3 Internet service-wise revenue

WITH revenue_analysis AS
(
    SELECT
        InternetService,
        SUM(MonthlyCharges) AS total_revenue
    FROM telco_churn_clean
    GROUP BY InternetService
)
SELECT *
FROM revenue_analysis
ORDER BY total_revenue DESC;

STEP 11: CASE WHEN
Objective: Categorize customers based on business conditions.
11.1 Customer classification based on tenure

SELECT
    customerID,
    tenure,
    CASE
        WHEN tenure <= 12 THEN 'New Customer'
        WHEN tenure <= 36 THEN 'Medium-Term Customer'
        ELSE 'Long-Term Customer'
    END AS customer_category
FROM telco_churn_clean;

11.2 Monthly charges classification

SELECT
    customerID,
    MonthlyCharges,
    CASE
        WHEN MonthlyCharges < 35 THEN 'Low'
        WHEN MonthlyCharges < 70 THEN 'Medium'
        ELSE 'High'
    END AS charge_category
FROM telco_churn_clean;

11.3 Churn status classification

SELECT
    customerID,
    Churn,
    CASE
        WHEN Churn = 'Yes' THEN 'Lost Customer'
        WHEN Churn = 'No' THEN 'Active Customer'
        ELSE 'Unknown'
    END AS customer_status
FROM telco_churn_clean;

STEP 12: REGEXP
Objective: Identify specific patterns in customer data.
12.1 Customer IDs starting with 7

SELECT *
FROM telco_churn_clean
WHERE customerID REGEXP '^7';

12.2 Customer IDs ending with 5

SELECT *
FROM telco_churn_clean
WHERE customerID REGEXP '5$';

12.3 Customer IDs containing numbers

SELECT *
FROM telco_churn_clean
WHERE customerID REGEXP '[0-9]';

12.4 Find customer IDs containing only alphanumeric characters

SELECT *
FROM telco_churn_clean
WHERE customerID REGEXP '^[A-Za-z0-9]+$';

STEP 13: WINDOW FUNCTIONS
Objective: Rank customers and perform advanced analytical operations.
13.1 Rank customers based on MonthlyCharges

SELECT
    customerID,
    MonthlyCharges,
    RANK() OVER (
        ORDER BY MonthlyCharges DESC
    ) AS customer_rank
FROM telco_churn_clean;

13.2 Top 10 highest-paying customers

SELECT *
FROM
(
    SELECT
        customerID,
        MonthlyCharges,
        DENSE_RANK() OVER (
            ORDER BY MonthlyCharges DESC
        ) AS customer_rank
    FROM telco_churn_clean
) ranked_customers
WHERE customer_rank <= 10;

13.3 Row number for each customer

SELECT
    customerID,
    tenure,
    ROW_NUMBER() OVER (
        ORDER BY tenure DESC
    ) AS row_num
FROM telco_churn_clean;

13.4 Gender-wise customer ranking

SELECT
    customerID,
    gender,
    MonthlyCharges,
    RANK() OVER (
        PARTITION BY gender
        ORDER BY MonthlyCharges DESC
    ) AS gender_rank
FROM telco_churn_clean;

STEP 14: BUSINESS ANALYSIS
Objective: Generate meaningful business insights.

These queries are especially important for your Data Analyst portfolio.
14.1 Total customers

SELECT COUNT(*) AS total_customers
FROM telco_churn_clean;

14.2 Total churned customers

SELECT COUNT(*) AS churned_customers
FROM telco_churn_clean
WHERE Churn = 'Yes';

14.3 Overall churn rate

SELECT
    ROUND(
        SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS churn_rate
FROM telco_churn_clean;

14.4 Retention rate

SELECT
    ROUND(
        SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS retention_rate
FROM telco_churn_clean;

14.5 Contract-wise revenue

SELECT
    Contract,
    ROUND(SUM(MonthlyCharges), 2) AS total_revenue
FROM telco_churn_clean
GROUP BY Contract
ORDER BY total_revenue DESC;

14.6 Payment method-wise churn

SELECT
    PaymentMethod,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END)
    AS churned_customers
FROM telco_churn_clean
GROUP BY PaymentMethod
ORDER BY churned_customers DESC;

USE nirendhardravid123;

SHOW TABLES;

SELECT *
FROM telco_churn_clean;

SELECT COUNT(*) AS total_records
FROM telco_churn_clean;




