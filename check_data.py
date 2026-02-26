import duckdb
conn = duckdb.connect("analytics.duckdb")

print("\n========== TOP USERS BY REVENUE ==========")
df1 = conn.execute("""
    SELECT user_id, city, total_orders, 
           total_revenue, customer_segment, revenue_segment
    FROM main.fct_user_revenue
    ORDER BY total_revenue DESC
    LIMIT 10
""").df()
print(df1.to_string())

print("\n========== CUSTOMER SEGMENTS ==========")
df2 = conn.execute("""
    SELECT customer_segment, COUNT(*) as users,
           ROUND(SUM(total_revenue),2) as total_revenue
    FROM main.fct_user_revenue
    GROUP BY customer_segment
    ORDER BY total_revenue DESC
""").df()
print(df2.to_string())

print("\n========== REVENUE BY CITY ==========")
df3 = conn.execute("""
    SELECT city, COUNT(*) as users,
           ROUND(SUM(total_revenue),2) as city_revenue
    FROM main.fct_user_revenue
    GROUP BY city
    ORDER BY city_revenue DESC
""").df()
print(df3.to_string())

print("\n========== PLATFORM SUMMARY ==========")
df4 = conn.execute("""
    SELECT 
        COUNT(*) as total_users,
        ROUND(SUM(total_revenue),2) as platform_revenue,
        ROUND(AVG(total_revenue),2) as avg_per_user,
        MAX(total_revenue) as highest_user_revenue
    FROM main.fct_user_revenue
""").df()
print(df4.to_string())

conn.close()
print("\nDone!")
