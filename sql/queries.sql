-- =====================================================
-- BLUESTOCK MUTUAL FUND ANALYTICS
-- REQUIREMENT 5: DATABASE ROW COUNT VERIFICATION
-- =====================================================

SELECT 'dim_fund' AS table_name, COUNT(*) AS total_records FROM dim_fund
UNION ALL
SELECT 'dim_date', COUNT(*) FROM dim_date
UNION ALL
SELECT 'fact_nav', COUNT(*) FROM fact_nav
UNION ALL
SELECT 'fact_transactions', COUNT(*) FROM fact_transactions
UNION ALL
SELECT 'fact_performance', COUNT(*) FROM fact_performance
UNION ALL
SELECT 'fact_aum', COUNT(*) FROM fact_aum;


-- =====================================================
-- REQUIREMENT 6: ANALYTICAL SQL QUERIES
-- QUERY 1: TOP 5 FUND HOUSES BY LATEST AUM
-- =====================================================

WITH latest_date AS (
    SELECT MAX(date_key) AS max_date_key
    FROM fact_aum
)

SELECT
    fund_house,
    aum_lakh_crore,
    aum_crore,
    num_schemes
FROM fact_aum
WHERE date_key = (
    SELECT max_date_key
    FROM latest_date
)
ORDER BY aum_crore DESC
LIMIT 5;


-- =====================================================
-- QUERY 2: AVERAGE NAV PER MONTH
-- =====================================================

SELECT
    d.year,
    d.month,
    d.month_name,
    ROUND(AVG(n.nav), 2) AS average_nav
FROM fact_nav AS n
JOIN dim_date AS d
    ON n.date_key = d.date_key
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;



-- =====================================================
-- QUERY 3: SIP YEAR-OVER-YEAR (YoY) GROWTH
-- =====================================================

WITH yearly_sip AS (
    SELECT
        d.year,
        SUM(t.amount_inr) AS total_sip_amount
    FROM fact_transactions AS t
    JOIN dim_date AS d
        ON t.date_key = d.date_key
    WHERE t.transaction_type = 'SIP'
    GROUP BY d.year
),

sip_growth AS (
    SELECT
        year,
        total_sip_amount,
        LAG(total_sip_amount) OVER (
            ORDER BY year
        ) AS previous_year_sip
    FROM yearly_sip
)

SELECT
    year,
    total_sip_amount,
    previous_year_sip,
    ROUND(
        (total_sip_amount - previous_year_sip)
        * 100.0 / NULLIF(previous_year_sip, 0),
        2
    ) AS yoy_growth_percentage
FROM sip_growth
ORDER BY year;



-- =====================================================
-- QUERY 4: TRANSACTIONS BY STATE
-- =====================================================

SELECT
    state,
    COUNT(*) AS total_transactions,
    SUM(amount_inr) AS total_transaction_amount
FROM fact_transactions
GROUP BY state
ORDER BY total_transactions DESC;

-- =====================================================
-- REQUIREMENT 6: QUERY 5
-- FUNDS WITH EXPENSE RATIO BELOW 1%
-- =====================================================

SELECT
    scheme_name,
    fund_house,
    category,
    expense_ratio_pct
FROM dim_fund
WHERE expense_ratio_pct < 1.0
ORDER BY expense_ratio_pct ASC;


-- =====================================================
-- REQUIREMENT 6: QUERY 6
-- TOP 5 SCHEMES BY AVERAGE NAV
-- =====================================================

SELECT
    f.scheme_name,
    f.fund_house,
    ROUND(AVG(n.nav), 2) AS average_nav
FROM fact_nav AS n
JOIN dim_fund AS f
    ON n.fund_key = f.fund_key
GROUP BY
    f.fund_key,
    f.scheme_name,
    f.fund_house
ORDER BY average_nav DESC
LIMIT 5;

-- =====================================================
-- REQUIREMENT 6: QUERY 7
-- MONTHLY TRANSACTION ANALYSIS
-- =====================================================

SELECT
    d.year,
    d.month,
    d.month_name,
    COUNT(t.transaction_key) AS total_transactions,
    SUM(t.amount_inr) AS total_transaction_amount
FROM fact_transactions AS t
JOIN dim_date AS d
    ON t.date_key = d.date_key
GROUP BY
    d.year,
    d.month,
    d.month_name
ORDER BY
    d.year,
    d.month;

-- =====================================================
-- REQUIREMENT 6: QUERY 8
-- TRANSACTIONS BY TRANSACTION TYPE
-- =====================================================

SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount_inr) AS total_transaction_amount
FROM fact_transactions
GROUP BY transaction_type
ORDER BY total_transaction_amount DESC;

-- =====================================================
-- REQUIREMENT 6: QUERY 9
-- SCHEME COUNT BY FUND CATEGORY
-- =====================================================

SELECT
    category,
    COUNT(*) AS total_schemes,
    ROUND(AVG(expense_ratio_pct), 2) AS average_expense_ratio
FROM dim_fund
GROUP BY category
ORDER BY total_schemes DESC;

-- =====================================================
-- REQUIREMENT 6: QUERY 10
-- MUTUAL FUND PERFORMANCE COMPARISON
-- =====================================================

SELECT
    f.scheme_name,
    f.fund_house,
    p.return_1yr_pct,
    p.return_3yr_pct,
    p.return_5yr_pct,
    p.benchmark_3yr_pct,
    p.alpha,
    p.sharpe_ratio,
    p.morningstar_rating
FROM fact_performance AS p
JOIN dim_fund AS f
    ON p.fund_key = f.fund_key
ORDER BY p.return_3yr_pct DESC;
