CREATE DATABASE marketing_roi_analytics;
USE marketing_roi_analytics;
CREATE TABLE campaigns (
    campaign_id VARCHAR(10) PRIMARY KEY,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    campaign_budget DECIMAL(15,2) NOT NULL,
    seasonality_index DECIMAL(5,2),
    competitor_pressure_index DECIMAL(5,2)
);
CREATE TABLE channel_spend (
    id INT AUTO_INCREMENT PRIMARY KEY,
    campaign_id VARCHAR(10) NOT NULL,
    spend_date DATE NOT NULL,
    channel VARCHAR(50) NOT NULL,
    daily_spend DECIMAL(15,2),
    impressions INT,
    clicks INT,
    FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id)
);
CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    purchase_date DATE NOT NULL,
    campaign_id VARCHAR(10) NOT NULL,
    attribution_channel VARCHAR(50) NOT NULL,
    base_price DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    quantity INT,
    revenue DECIMAL(15,2),
    FOREIGN KEY (campaign_id) REFERENCES campaigns(campaign_id)
);
SELECT * FROM campaigns;
SELECT COUNT(*) FROM channel_spend;
SELECT campaign_id, COUNT(*) FROM channel_spend GROUP BY campaign_id;
SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE 'C:/Users/chath/Downloads/transactions.csv'
INTO TABLE transactions
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
SELECT COUNT(*) FROM transactions;
SELECT campaign_id, SUM(revenue) AS total_revenue,
COUNT(transaction_id) AS no_of_transactions, AVG(revenue) AS avg_rev_per_transaction
FROM transactions
GROUP BY campaign_id
ORDER BY total_revenue DESC;
SELECT campaign_id,attribution_channel, SUM(revenue) AS total_revenue
FROM transactions
GROUP BY campaign_id,attribution_channel
ORDER BY campaign_id ASC, total_revenue DESC;
SELECT campaign_id, channel, SUM(daily_spend) AS total_spend
FROM channel_spend
GROUP BY campaign_id, channel
ORDER BY campaign_id ASC, total_spend DESC;
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    (r.total_revenue - s.total_spend) / s.total_spend AS roi
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON 
    s.campaign_id = r.campaign_id
    AND s.channel = r.attribution_channel
ORDER BY 
    s.campaign_id ASC,
    roi DESC;
    WITH channel_roi AS (
    SELECT 
        s.campaign_id,
        s.channel,
        s.total_spend,
        r.total_revenue,
        (r.total_revenue - s.total_spend) / s.total_spend AS roi
    FROM 
        (
            SELECT campaign_id, channel, SUM(daily_spend) AS total_spend
            FROM channel_spend
            GROUP BY campaign_id, channel
        ) s
    JOIN
        (
            SELECT campaign_id, attribution_channel, SUM(revenue) AS total_revenue
            FROM transactions
            GROUP BY campaign_id, attribution_channel
        ) r
    ON s.campaign_id = r.campaign_id
    AND s.channel = r.attribution_channel
)

SELECT *
FROM (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY campaign_id 
               ORDER BY roi DESC
           ) AS rank_within_campaign
    FROM channel_roi
) ranked
WHERE rank_within_campaign = 1
ORDER BY campaign_id;
SELECT VERSION();
SELECT 
    DATE_FORMAT(purchase_date, '%Y-%m') AS Y_M,
    SUM(revenue),
    COUNT(*)
FROM transactions
GROUP BY DATE_FORMAT(purchase_date, '%Y-%m')
ORDER BY DATE_FORMAT(purchase_date, '%Y-%m');
DROP TABLE channel_roi_summary;
TRUNCATE TABLE channel_roi_summary;
SHOW TABLES;
CREATE TABLE channel_roi_summary (
    campaign_id VARCHAR(10),
    channel VARCHAR(50),
    total_spend DECIMAL(15,2),
    total_revenue DECIMAL(15,2),
    roi DECIMAL(10,4)
);
INSERT INTO channel_roi_summary
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    (r.total_revenue - s.total_spend) / s.total_spend
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;
SELECT COUNT(*) FROM channel_roi_summary;
SELECT DISTINCT channel FROM channel_spend;
SELECT DISTINCT attribution_channel FROM transactions;
SELECT COUNT(*)
FROM channel_spend s
JOIN transactions t
ON s.campaign_id = t.campaign_id;
SELECT COUNT(*)
FROM channel_spend s
JOIN transactions t
ON s.campaign_id = t.campaign_id
AND s.channel = t.attribution_channel;
SELECT DISTINCT channel FROM channel_spend;
SELECT DISTINCT attribution_channel FROM transactions;
SELECT campaign_id, channel, SUM(daily_spend)
FROM channel_spend
GROUP BY campaign_id, channel;
SELECT campaign_id, attribution_channel, SUM(revenue)
FROM transactions
GROUP BY campaign_id, attribution_channel;
SELECT COUNT(*)
FROM 
(
    SELECT campaign_id, channel
    FROM channel_spend
    GROUP BY campaign_id, channel
) s
JOIN
(
    SELECT campaign_id, attribution_channel
    FROM transactions
    GROUP BY campaign_id, attribution_channel
) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;
SELECT COUNT(*) FROM channel_roi_summary;
INSERT INTO channel_roi_summary
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    (r.total_revenue - s.total_spend) / s.total_spend
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;
INSERT INTO channel_roi_summary
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    ROUND((r.total_revenue - s.total_spend) / s.total_spend, 4)
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;
SELECT COUNT(*) FROM channel_roi_summary;
TRUNCATE TABLE channel_roi_summary;
SELECT COUNT(*) FROM channel_roi_summary;
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    ROUND((r.total_revenue - s.total_spend) / s.total_spend, 4) AS roi
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;
DESCRIBE channel_roi_summary;
INSERT INTO channel_roi_summary 
(campaign_id, channel, total_spend, total_revenue, roi)
SELECT 
    s.campaign_id,
    s.channel,
    s.total_spend,
    r.total_revenue,
    ROUND((r.total_revenue - s.total_spend) / s.total_spend, 4)
FROM 
    (
        SELECT 
            campaign_id,
            channel,
            SUM(daily_spend) AS total_spend
        FROM channel_spend
        GROUP BY campaign_id, channel
    ) s
JOIN
    (
        SELECT 
            campaign_id,
            attribution_channel,
            SUM(revenue) AS total_revenue
        FROM transactions
        GROUP BY campaign_id, attribution_channel
    ) r
ON s.campaign_id = r.campaign_id
AND s.channel = r.attribution_channel;

SELECT COUNT(*) FROM channel_roi_summary;
CREATE TABLE ml_feature_table (
    campaign_id VARCHAR(10),
    total_spend DECIMAL(15,2),
    total_revenue DECIMAL(15,2),
    overall_roi DECIMAL(10,4),
    avg_channel_roi DECIMAL(10,4),
    max_channel_roi DECIMAL(10,4),
    min_channel_roi DECIMAL(10,4),
    seasonality_index DECIMAL(5,2),
    competitor_pressure_index DECIMAL(5,2)
);
INSERT INTO ml_feature_table
SELECT 
    cs.campaign_id,
    cs.total_spend,
    cs.total_revenue,
    ROUND(cs.overall_roi, 4),
    ROUND(AVG(cr.roi), 4),
    ROUND(MAX(cr.roi), 4),
    ROUND(MIN(cr.roi), 4),
    c.seasonality_index,
    c.competitor_pressure_index
FROM campaign_summary cs
JOIN channel_roi_summary cr 
    ON cs.campaign_id = cr.campaign_id
JOIN campaigns c
    ON cs.campaign_id = c.campaign_id
GROUP BY 
    cs.campaign_id,
    cs.total_spend,
    cs.total_revenue,
    cs.overall_roi,
    c.seasonality_index,
    c.competitor_pressure_index;
SELECT COUNT(*) FROM ml_feature_table;
SELECT * FROM ml_feature_table;
CREATE TABLE ml_monthly_feature_table (
    campaign_id VARCHAR(10),
    Y_M VARCHAR(7),
    monthly_spend DECIMAL(15,2),
    monthly_revenue DECIMAL(15,2),
    avg_channel_roi DECIMAL(10,4),
    max_channel_roi DECIMAL(10,4),
    min_channel_roi DECIMAL(10,4),
    seasonality_index DECIMAL(5,2),
    competitor_pressure_index DECIMAL(5,2)
);
INSERT INTO ml_monthly_feature_table
SELECT 
    s.campaign_id,
    s.Y_M,
    s.monthly_spend,
    r.monthly_revenue,
    ROUND(AVG((r_channel.revenue - s_channel.spend) / s_channel.spend), 4),
    ROUND(MAX((r_channel.revenue - s_channel.spend) / s_channel.spend), 4),
    ROUND(MIN((r_channel.revenue - s_channel.spend) / s_channel.spend), 4),
    c.seasonality_index,
    c.competitor_pressure_index
FROM
(
    SELECT 
        campaign_id,
        DATE_FORMAT(spend_date, '%Y-%m') AS Y_M,
        SUM(daily_spend) AS monthly_spend
    FROM channel_spend
    GROUP BY campaign_id, DATE_FORMAT(spend_date, '%Y-%m')
) s
JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(purchase_date, '%Y-%m') AS Y_M,
        SUM(revenue) AS monthly_revenue
    FROM transactions
    GROUP BY campaign_id, DATE_FORMAT(purchase_date, '%Y-%m')
) r
ON s.campaign_id = r.campaign_id
AND s.Y_M = r.Y_M
JOIN campaigns c
ON s.campaign_id = c.campaign_id
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(spend_date, '%Y-%m') AS Y_M,
        channel,
        SUM(daily_spend) AS spend
    FROM channel_spend
    GROUP BY campaign_id, DATE_FORMAT(spend_date, '%Y-%m'), channel
) s_channel
ON s.campaign_id = s_channel.campaign_id
AND s.Y_M = s_channel.Y_M
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(purchase_date, '%Y-%m') AS Y_M,
        attribution_channel,
        SUM(revenue) AS revenue
    FROM transactions
    GROUP BY campaign_id, DATE_FORMAT(purchase_date, '%Y-%m'), attribution_channel
) r_channel
ON s_channel.campaign_id = r_channel.campaign_id
AND s_channel.Y_M = r_channel.Y_M
AND s_channel.channel = r_channel.attribution_channel
GROUP BY 
    s.campaign_id,
    s.Y_M,
    s.monthly_spend,
    r.monthly_revenue,
    c.seasonality_index,
    c.competitor_pressure_index;
SELECT COUNT(*) FROM ml_monthly_feature_table;
SELECT COUNT(*)
FROM (
    SELECT campaign_id, DATE_FORMAT(spend_date,'%Y-%m')
    FROM channel_spend
    GROUP BY campaign_id, DATE_FORMAT(spend_date,'%Y-%m')
) x;
SELECT COUNT(*)
FROM (
    SELECT campaign_id, DATE_FORMAT(purchase_date,'%Y-%m')
    FROM transactions
    GROUP BY campaign_id, DATE_FORMAT(purchase_date,'%Y-%m')
) x;
CREATE TABLE month_dim (
    Y_M VARCHAR(7)
);
INSERT INTO month_dim VALUES
('2025-01'), ('2025-02'), ('2025-03'), ('2025-04'),
('2025-05'), ('2025-06'), ('2025-07'), ('2025-08'),
('2025-09'), ('2025-10'), ('2025-11'), ('2025-12');
SELECT COUNT(*) FROM month_dim;

SELECT COUNT(*)
FROM campaigns c
CROSS JOIN month_dim m;
TRUNCATE TABLE ml_monthly_feature_table;
INSERT INTO ml_monthly_feature_table
SELECT 
    c.campaign_id,
    m.Y_M,
    COALESCE(s.monthly_spend, 0),
    COALESCE(r.monthly_revenue, 0),
    ROUND(AVG(
        CASE 
            WHEN s_channel.spend IS NULL OR s_channel.spend = 0 
            THEN 0
            ELSE (r_channel.revenue - s_channel.spend) / s_channel.spend
        END
    ),4),
    ROUND(MAX(
        CASE 
            WHEN s_channel.spend IS NULL OR s_channel.spend = 0 
            THEN 0
            ELSE (r_channel.revenue - s_channel.spend) / s_channel.spend
        END
    ),4),
    ROUND(MIN(
        CASE 
            WHEN s_channel.spend IS NULL OR s_channel.spend = 0 
            THEN 0
            ELSE (r_channel.revenue - s_channel.spend) / s_channel.spend
        END
    ),4),
    c.seasonality_index,
    c.competitor_pressure_index
FROM campaigns c
CROSS JOIN month_dim m
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(spend_date,'%Y-%m') AS Y_M,
        SUM(daily_spend) AS monthly_spend
    FROM channel_spend
    GROUP BY campaign_id, DATE_FORMAT(spend_date,'%Y-%m')
) s
ON c.campaign_id = s.campaign_id
AND m.Y_M = s.Y_M
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(purchase_date,'%Y-%m') AS Y_M,
        SUM(revenue) AS monthly_revenue
    FROM transactions
    GROUP BY campaign_id, DATE_FORMAT(purchase_date,'%Y-%m')
) r
ON c.campaign_id = r.campaign_id
AND m.Y_M = r.Y_M
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(spend_date,'%Y-%m') AS Y_M,
        channel,
        SUM(daily_spend) AS spend
    FROM channel_spend
    GROUP BY campaign_id, DATE_FORMAT(spend_date,'%Y-%m'), channel
) s_channel
ON c.campaign_id = s_channel.campaign_id
AND m.Y_M = s_channel.Y_M
LEFT JOIN
(
    SELECT 
        campaign_id,
        DATE_FORMAT(purchase_date,'%Y-%m') AS Y_M,
        attribution_channel,
        SUM(revenue) AS revenue
    FROM transactions
    GROUP BY campaign_id, DATE_FORMAT(purchase_date,'%Y-%m'), attribution_channel
) r_channel
ON s_channel.campaign_id = r_channel.campaign_id
AND s_channel.Y_M = r_channel.Y_M
AND s_channel.channel = r_channel.attribution_channel
GROUP BY 
    c.campaign_id,
    m.Y_M,
    s.monthly_spend,
    r.monthly_revenue,
    c.seasonality_index,
    c.competitor_pressure_index;
SELECT COUNT(*) FROM ml_monthly_feature_table;
SELECT * FROM ml_monthly_feature_table;
