use spotify;

select * from spotify_dataset;

-- 1. Count Total Users
SELECT COUNT(user_id) AS total_users
FROM spotify_dataset;

-- 2. Users by Subscription Type
SELECT subscription_type, COUNT(user_id) AS total_users
FROM spotify_dataset
GROUP BY subscription_type
ORDER BY total_users DESC;

-- 3. Average Listening Time by Gender
SELECT gender, AVG(listening_time) AS avg_listening_time
FROM spotify_dataset
GROUP BY gender;

-- Top 5 Countries by Users
SELECT country, COUNT(user_id) AS total_users
FROM spotify_dataset
GROUP BY country
ORDER BY total_users DESC
LIMIT 5;

-- Churn Rate by Subscription Type
SELECT subscription_type,
       AVG(`Churn %`) AS avg_churn_rate
FROM spotify_dataset
GROUP BY subscription_type;

-- 6. Running Total of Users by Age Group (Window Function)
SELECT age_group,
       COUNT(user_id) AS users_in_group,
       SUM(COUNT(user_id)) OVER (ORDER BY age_group) AS running_total
FROM spotify_dataset
GROUP BY age_group
ORDER BY age_group;

-- 7. Average Songs Played per Day vs. Overall Average (CTE + Window)
WITH overall_avg AS (
    SELECT AVG(songs_played_per_day) AS global_avg
    FROM spotify_dataset
)
SELECT user_id, songs_played_per_day, 
       (SELECT global_avg FROM overall_avg) AS overall_avg,
       CASE 
           WHEN songs_played_per_day > (SELECT global_avg FROM overall_avg) 
           THEN 'Above Average'
           ELSE 'Below Average'
       END AS performance
FROM spotify_dataset;

-- 8 Top 3 Countries by Average Listening Time (Window + Rank)
WITH country_avg AS (
    SELECT country, 
           AVG(listening_time) AS avg_listening_time,
           RANK() OVER (ORDER BY AVG(listening_time) DESC) AS rank_country
    FROM spotify_dataset
    GROUP BY country
)
SELECT *
FROM country_avg
WHERE rank_country <= 3;

-- Average Skip Rate by Device Type
SELECT device_type, 
       AVG(skip_rate) AS avg_skip_rate
FROM spotify_dataset
GROUP BY device_type
ORDER BY avg_skip_rate DESC;


-- Ads Listened vs Subscription Type
SELECT subscription_type, 
       AVG(ads_listened_per_week) AS avg_ads_listened
FROM spotify_dataset
GROUP BY subscription_type;

-- Users Who Use Offline Listening
SELECT offline_listening, 
       COUNT(user_id) AS total_users
FROM spotify_dataset
GROUP BY offline_listening;

-- 12. Age Group Engagement (Songs Played)
SELECT age_group, 
       AVG(songs_played_per_day) AS avg_songs
FROM spotify_dataset
GROUP BY age_group
ORDER BY avg_songs DESC;


-- 13. Churned Users by Country (Top 5)
SELECT country, 
       COUNT(user_id) AS churned_users
FROM spotify_dataset
WHERE is_churned = 1
GROUP BY country
ORDER BY churned_users DESC
LIMIT 5;


-- 14. Percentage of Churned Users (Window Function)
SELECT subscription_type, 
       COUNT(CASE WHEN is_churned = 1 THEN 1 END) * 100.0 / COUNT(*) AS churn_percentage
FROM spotify_dataset
GROUP BY subscription_type;


-- 15. Top Users by Listening Time (ROW_NUMBER)
SELECT user_id, listening_time, country, subscription_type
FROM (
    SELECT user_id, listening_time, country, subscription_type,
           ROW_NUMBER() OVER (ORDER BY listening_time DESC) AS row_num
    FROM spotify_dataset
) ranked
WHERE row_num <= 10;




