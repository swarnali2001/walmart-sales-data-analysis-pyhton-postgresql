select * from walmart

--1. Analyze Payment Methods and Sales

--● Question: What are the different payment methods, and how many transactions and
--no of quantity sold with each method?

  select payment_method,count(*) as transactions_count,sum(quantity) as total_quantity_sold
  from walmart
  group by payment_method
--● Purpose: This helps understand customer preferences for payment methods, aiding in payment optimization strategies.

--2. Identify the Highest-Rated Category in Each Branch
--● Question: Which category received the highest average rating in each branch?
-- Identify the Highest-Rated Category in Each Branch
-- Identify the Highest-Rated Category in Each Branch (Rounded to 2 Decimal Places)
-- Identify the Highest-Rated Category in Each Branch (Rounded to 2 Decimal Places)
WITH ranked_categories AS (
    SELECT "Branch",
           "category",
           ROUND(AVG("rating")::numeric, 2) AS avg_rating,
           ROW_NUMBER() OVER (
               PARTITION BY "Branch"
               ORDER BY AVG("rating") DESC
           ) AS rank
    FROM walmart
    GROUP BY "Branch", "category"
)
SELECT "Branch", "category", avg_rating
FROM ranked_categories
WHERE rank = 1;
--● Purpose: This allows Walmart to recognize and promote popular categories in specific branches, enhancing customer satisfaction and branch-specific marketing.

--Question-3: Identify the busiest day for each branch based on the number of transactions.

with cte as (
    select 
    "Branch",to_char(to_date(date,'DD/MM/YY'),'Day') AS busiest_day,count(*) as no_transactions from walmart
    group by 1,2
    order by  1,3 desc
)

select "Branch",busiest_day,no_transactions from(
select *,
dense_rank()over(partition by "Branch" order by no_transactions desc) as rnk from cte
)
where rnk=1
--● Purpose: This insight helps in optimizing staffing and inventory management to accommodate peak days.


-- 4. Calculate Total Quantity Sold by Payment Method
--● Question: How many items were sold through each payment method?
select * from walmart

select payment_method,sum(quantity) as total_sold_quantity
from walmart
group by payment_method
-- ● Purpose: This helps Walmart track sales volume by payment type, providing insights into customer purchasing habits

-- 5. Analyze Category Ratings by City
-- ● Question: What are the average, minimum, and maximum ratings for each category in each city?
 select "City",category,
 avg(rating) as avg_rating,
 min(rating) as min_rating,
 max(rating) as max_rating
 from walmart
 group by 1,2
 --● Purpose: This data can guide city-level promotions, allowing Walmart to address regional preferences and improve customer experiences.

 -- 6. Calculate Total Profit by Category
 --● Question: What is the total profit for each category, ranked from highest to lowest?
 select category,
 round(sum(total)::numeric,2) as total_revenue,
 round(sum(total*profit_margin)::numeric,2)as total_profit_per_category
 from walmart
 group by 1
 order by 2 desc
--● Purpose: Identifying high-profit categories helps focus efforts on expanding these products or managing pricing strategies effectively


-- 7. Determine the Most Common Payment Method per Branch
--● Question: What is the most frequently used payment method in each branch?

select * from walmart

with cte as (
   select "Branch",payment_method,count(*) as counts from walmart 
  group by 1,2
  order by 2 desc
)
select "Branch",payment_method from
(select *,
dense_rank()over(partition by "Branch" order by counts desc) as rnk
from cte)
where rnk=1
--● Purpose: This information aids in understanding branch-specific payment preferences, potentially allowing branches to streamline their payment processing systems

--8. Analyze Sales Shifts Throughout the Day
--● Question: How many transactions occur in each shift (Morning, Afternoon, Evening) across branches?
select * from walmart

SELECT
    "Branch",
    CASE
        WHEN EXTRACT(HOUR FROM time::time) <12 THEN 'Morning Shift'
        WHEN EXTRACT(HOUR FROM time::time) BETWEEN 12 AND 17 THEN 'Afternoon Shift'
        ELSE 'Night Shift'
    END AS shift_category,
count(*) as counts
FROM walmart
group by 1,2
ORDER BY 1,3 DESC


--9.Identify higest transaction in each Branch

with cte as(
   SELECT
    "Branch",
    CASE
        WHEN EXTRACT(HOUR FROM time::time) <12 THEN 'Morning Shift'
        WHEN EXTRACT(HOUR FROM time::time) BETWEEN 12 AND 17 THEN 'Afternoon Shift'
        ELSE 'Night Shift'
    END AS shift_category,
count(*) as transaction_counts
FROM walmart
group by 1,2
ORDER BY 1,3 DESC
)
select "Branch",shift_category,transaction_counts from(
  select *,
  dense_rank() over(partition by "Branch" order by transaction_counts desc) as rnk
  from cte
)
where rnk=1
--● Purpose of both 8 and 9 analysis: This insight helps in managing staff shifts and stock replenishment schedules,especially during high-sales periods.

-- 9.YOY Growth per Branch
select * from walmart
 WITH cte AS (
  SELECT
    "Branch",
    EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) AS years,
    ROUND(SUM(total)::numeric, 2) AS revenue
  FROM walmart
  GROUP BY 1, 2
  ORDER BY 2
)

SELECT 
  "Branch",
  years,
  revenue,
  COALESCE(prev_revenue, 0) AS prev_revenue,
  COALESCE(ROUND((revenue - prev_revenue) / NULLIF(prev_revenue, 0) * 100, 2), 0) AS YOY_Growth
FROM (
  SELECT *,
    LAG(revenue, 1) OVER (PARTITION BY "Branch" ORDER BY years) AS prev_revenue
  FROM cte
) sub
ORDER BY "Branch", years;



-- 9. Identify Branches with Highest Revenue Decline Year-Over-Year
 --● Question: Which branches experienced the largest decrease in revenue compared to the previous year?
-- 2022 sales
WITH revenue_2022
AS
(
	SELECT 
		"Branch",
		SUM(total) as revenue
	FROM walmart
	WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2022 -- psql
	GROUP BY 1
),

revenue_2023
AS
(

	SELECT 
		"Branch",
		SUM(total) as revenue
	FROM walmart
	WHERE EXTRACT(YEAR FROM TO_DATE(date, 'DD/MM/YY')) = 2023
	GROUP BY 1
)

SELECT 
	ls."Branch",
	ls.revenue as last_year_revenue,
	cs.revenue as cr_year_revenue,
	ROUND(
		(ls.revenue - cs.revenue)::numeric/
		ls.revenue::numeric * 100, 
		2) as rev_dec_ratio
FROM revenue_2022 as ls
JOIN
revenue_2023 as cs
ON ls."Branch" = cs."Branch"
WHERE 
	ls.revenue > cs.revenue
ORDER BY 4 DESC
LIMIT 5
 
 --● Purpose: Detecting branches with declining revenue is crucial for understandi




