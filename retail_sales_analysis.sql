## Q1. How many total records are present in the dataset?
SELECT COUNT(*) AS total_records
FROM retail_sales_cleaned;

## Q2. How many unique customers are there?
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM retail_sales_cleaned;

## Q3. Find all duplicate order IDs.
SELECT order_id,
       COUNT(*) AS occurrence_count
FROM retail_sales
GROUP BY order_id
HAVING COUNT(*) > 1;

## Q4. Count null values in each column.
SELECT 
COUNT(*) - COUNT(order_id) AS order_id_nulls,
COUNT(*) - COUNT(customer_id) AS customer_id_nulls,
COUNT(*) - COUNT(order_date) AS order_date_nulls,
COUNT(*) - COUNT(region) AS region_nulls,
COUNT(*) - COUNT(product_category) AS product_category_nulls,
COUNT(*) - COUNT(sales_amount) AS sales_amount_nulls,
COUNT(*) - COUNT(quantity) AS quantity_nulls,
COUNT(*) - COUNT(payment_method) AS payment_method_nulls
FROM retail_sales;

## Q6. Find minimum and maximum order dates.
SELECT MIN(order_date) AS min_date, MAX(order_date) AS max_date
FROM retail_sales_cleaned;

## Q7. How many orders were placed each year?
SELECT YEAR(order_date) AS order_year, COUNT(*) AS total_orders
FROM retail_sales_cleaned GROUP BY YEAR(order_date)
ORDER BY order_year;

## Q8. Which payment methods are used?
SELECT DISTINCT payment_method
FROM retail_sales_cleaned;

## Q9. Calculate total revenue.
SELECT SUM(sales_amount) AS total_revenue
FROM retail_sales_cleaned;

## Q10. Calculate average order value.
SELECT AVG(sales_amount) AS avg_order_value
FROM retail_sales_cleaned;

## Q11. Find highest and lowest sales amount.
SELECT MAX(sales_amount) AS highest_sale,
       MIN(sales_amount) AS lowest_sale
FROM retail_sales_cleaned;

## Q12. Find top 10 orders by sales amount.
SELECT *
FROM retail_sales_cleaned
ORDER BY sales_amount DESC
LIMIT 10;

## Q13. Calculate total quantity sold.
SELECT SUM(quantity) AS total_quantity
FROM retail_sales_cleaned;

## Q14. Find total sales by region.
SELECT region,
       SUM(sales_amount) AS total_sales
FROM retail_sales_cleaned
GROUP BY region
ORDER BY total_sales DESC;

## Q15. Find total sales by product category.
SELECT product_category,
       SUM(sales_amount) AS total_sales
FROM retail_sales_cleaned
GROUP BY product_category
ORDER BY total_sales DESC;

## Q16. Find average sales by category.
SELECT product_category, AVG(sales_amount) AS avg_sales
FROM retail_sales_cleaned GROUP BY product_category;

## Q17. Top 10 customers by revenue.
SELECT customer_id,
       SUM(sales_amount) AS total_spent
FROM retail_sales_cleaned
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

## Q18. Customers with more than 5 orders.
SELECT customer_id,
       COUNT(*) AS total_orders
FROM retail_sales_cleaned
GROUP BY customer_id
HAVING COUNT(*) > 5;

## Q19. Customers spending above average.
SELECT customer_id,
       SUM(sales_amount) AS total_spent
FROM retail_sales_cleaned
GROUP BY customer_id HAVING SUM(sales_amount) >
(SELECT AVG(total_spent) FROM (SELECT SUM(sales_amount) AS total_spent
FROM retail_sales_cleaned GROUP BY customer_id) t );

## Q20. Customer with highest quantity purchased.
SELECT customer_id,
       SUM(quantity) AS total_quantity
FROM retail_sales_cleaned
GROUP BY customer_id
ORDER BY total_quantity DESC
LIMIT 1;

## Q21. Monthly sales trend.
SELECT YEAR(order_date) AS year_,
       MONTH(order_date) AS month_,
       SUM(sales_amount) AS total_sales
FROM retail_sales_cleaned
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY year_, month_;


## Q22. Yearly sales trend.
SELECT YEAR(order_date) AS year_,
       SUM(sales_amount) AS total_sales
FROM retail_sales_cleaned
GROUP BY YEAR(order_date);

## Q23. Month with highest revenue.
SELECT MONTH(order_date) AS month_, SUM(sales_amount) AS revenue FROM retail_sales_cleaned
GROUP BY MONTH(order_date) ORDER BY revenue DESC LIMIT 1;

## Q24. Compare current month sales with previous month.
WITH monthly_sales AS
(SELECT YEAR(order_date) yr, MONTH(order_date) mn, SUM(sales_amount) sales
FROM retail_sales_cleaned
GROUP BY YEAR(order_date), MONTH(order_date) )
SELECT *, LAG(sales) OVER(ORDER BY yr,mn) previous_month_sales FROM monthly_sales;

## Q25. Month-over-month growth percentage.
WITH monthly_sales AS
(SELECT YEAR(order_date) yr, MONTH(order_date) mn, SUM(sales_amount) sales FROM retail_sales_cleaned
GROUP BY YEAR(order_date), MONTH(order_date) )
SELECT *,ROUND(
((sales-LAG(sales) OVER(ORDER BY yr,mn))
/LAG(sales) OVER(ORDER BY yr,mn))*100,2
) AS growth_percentage
FROM monthly_sales;

## Q26. Rank categories by sales.
SELECT product_category, SUM(sales_amount) total_sales, DENSE_RANK() OVER(ORDER BY SUM(sales_amount) DESC) category_rank
FROM retail_sales_cleaned
GROUP BY product_category;

## Q27. Top-selling category in each region.
SELECT *
FROM
(SELECT region,       product_category,  SUM(sales_amount) total_sales,    DENSE_RANK() OVER(
       PARTITION BY region       ORDER BY SUM(sales_amount) DESC) rnk
FROM retail_sales_cleaned GROUP BY region,product_category) t WHERE rnk=1;


## Q28. Second-highest spending customer.
SELECT *
FROM
(
SELECT customer_id,
       SUM(sales_amount) total_spent,
       DENSE_RANK() OVER(
       ORDER BY SUM(sales_amount) DESC
       ) rnk
FROM retail_sales_cleaned
GROUP BY customer_id
) t
WHERE rnk=2;


## Q29. Running total sales.
SELECT order_date,
       SUM(sales_amount) daily_sales,
       SUM(SUM(sales_amount))
       OVER(ORDER BY order_date) running_total
FROM retail_sales_cleaned
GROUP BY order_date;

## Q30. Customers in top 10% spending.
SELECT *
FROM
(
SELECT customer_id,
       SUM(sales_amount) total_spent,
       NTILE(10) OVER(
       ORDER BY SUM(sales_amount) DESC
       ) spending_group
FROM retail_sales_cleaned
GROUP BY customer_id
) t
WHERE spending_group=1;

## Q31. Customer Segmentation.
SELECT customer_id,
       SUM(sales_amount) total_spent,
       CASE
            WHEN SUM(sales_amount) >= 10000 THEN 'High Value'
            WHEN SUM(sales_amount) >= 5000 THEN 'Medium Value'
            ELSE 'Low Value'
       END customer_segment
FROM retail_sales_cleaned
GROUP BY customer_id;

## Q32. Inactive customers.
SELECT customer_id
FROM retail_sales_cleaned
GROUP BY customer_id
HAVING COUNT(*) = 1;


## Q33. Category contribution percentage.
SELECT product_category,
       ROUND(
       SUM(sales_amount)*100/
       (SELECT SUM(sales_amount)
        FROM retail_sales_cleaned),2
       ) contribution_percentage
FROM retail_sales_cleaned
GROUP BY product_category;

## Q34. Region contribution percentage.
SELECT region,
       ROUND(
       SUM(sales_amount)*100/
       (SELECT SUM(sales_amount)
        FROM retail_sales_cleaned),2
       ) contribution_percentage
FROM retail_sales_cleaned
GROUP BY region;

## Q35. KPI Dashboard Query.
SELECT
SUM(sales_amount) AS total_revenue,
COUNT(*) AS total_orders,
COUNT(DISTINCT customer_id) AS total_customers,
AVG(sales_amount) AS average_order_value
FROM retail_sales_cleaned;

## Q36. Top 3 customers in each region.
SELECT *
FROM
(
SELECT region,
       customer_id,
       SUM(sales_amount) total_sales,
       DENSE_RANK() OVER(
       PARTITION BY region
       ORDER BY SUM(sales_amount) DESC
       ) rnk
FROM retail_sales_cleaned
GROUP BY region,customer_id
) t
WHERE rnk<=3;

## Q37. Categories above average sales.
SELECT product_category,
       SUM(sales_amount) total_sales
FROM retail_sales_cleaned
GROUP BY product_category
HAVING SUM(sales_amount) >
(
SELECT AVG(total_sales)
FROM
(
SELECT SUM(sales_amount) total_sales
FROM retail_sales_cleaned
GROUP BY product_category
) t
);

## Q38. Cumulative monthly sales.
SELECT year_,
       month_,
       total_sales,
       SUM(total_sales)
       OVER(ORDER BY year_,month_) cumulative_sales
FROM
(
SELECT YEAR(order_date) year_,
       MONTH(order_date) month_,
       SUM(sales_amount) total_sales
FROM retail_sales_cleaned
GROUP BY YEAR(order_date),MONTH(order_date)
) t;

## Q39. Fastest-growing category.
WITH category_sales AS
(
SELECT product_category,
       YEAR(order_date) yr,
       SUM(sales_amount) sales
FROM retail_sales_cleaned
GROUP BY product_category,YEAR(order_date)
)
SELECT *
FROM category_sales;

## Q40. Final Business Report.
SELECT region,
       product_category,
       SUM(sales_amount) total_sales,
       COUNT(*) total_orders,
       AVG(sales_amount) avg_order_value,
       DENSE_RANK() OVER(
       PARTITION BY region
       ORDER BY SUM(sales_amount) DESC
       ) regional_rank
FROM retail_sales_cleaned
GROUP BY region,product_category;

