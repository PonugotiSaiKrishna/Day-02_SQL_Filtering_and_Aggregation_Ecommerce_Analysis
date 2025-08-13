CREATE DATABASE day2_sql_project;
USE day2_sql_project;
CREATE TABLE customers (
CustomerID INT PRIMARY KEY,
CustomerName VARCHAR(100),
Region VARCHAR(50)
);
CREATE TABLE products (
ProductID INT PRIMARY KEY,
ProductName VARCHAR (100),
Category VARCHAR(50),
Price DECIMAL(10,2)
);
CREATE TABLE orders (
    OrderID INT PRIMARY KEY,
    CustomerID INT,
    ProductID INT,
    OrderDate DATE,
    Quantity INT,
    SalesAmount DECIMAL(10,2),
    Profit DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES products(ProductID)
);

SELECT * FROM customers;
SELECT * FROM products;
SELECT * FROM orders;

##Basic Filtering & Sorting

#Question :  1. All orders with quantity greater than 3
SELECT * FROM ORDERS WHERE Quantity > 3;

#Question : 2. Orders with profit between 100 and 500 INR
SELECT * FROM ORDERS WHERE Profit BETWEEN 100 and 500;

#Question : 3. Orders sorted by SalesAmount in descending order
SELECT * FROM ORDERS ORDER BY SalesAmount Desc;

#Question : 4. All customers from 'East' region
SELECT * FROM customers WHERE region='EAST';

#Question : 5. Orders placed in the year 2023
SELECT * FROM Orders WHERE YEAR(OrderDate) = 2023;

#Question : 6. Orders for ProductID 5 or 8
SELECT * FROM orders WHERE productID IN (5,8);

#Question : 7.Orders excluding region 'West'
SELECT o.*, c.Region
FROM orders o
Join customers c ON o.customerID = c.CustomerID
WHERE c.Region <> 'West';

##Aggregation with GROUP BY & HAVING

#Question : 8.Total quantity sold per product
SELECT 	PRODUCTID, SUM(quantity) As TotalQty
FROM ORDERS GROUP BY ProductID;

#Question : 9.Average sales per customer
SELECT CustomerID, ROUND(AVG(SALESAMOUNT),2) as AvgSales
FROM Orders GROUP BY CustomerID;

#Question : 10.Maximum profit per region
SELECT c.Region, Max(o.Profit) As MAXPROFIT
FROM orders o
JOIN customers c ON o.CustomerID = c.CustomerID
GROUP BY c.Region;

#Question : 11.Customers with more than 5 orders
SELECT CustomerID, Count(OrderID) As OrderCount
FROM orders
GROUP BY CustomerID
HAVING COUNT(OrderID) > 5;

#Question : 12.Total sales per year
SELECT YEAR(OrderDate) AS ORDERYEAR, SUM(SALESAMOUNT) as TotalSales
FROM ORDERS
GROUP BY OrderYear;

#Question : 13.Products generating more than 15,000 INR sales
SELECT ProductID, SUM(SalesAmount) AS TotalSales
FROM Orders
GROUP BY ProductID
HAVING SUM(SalesAmount) > 15000;

#Question : 14. Regions with average profit above 300 INR
SELECT c.Region, ROUND(AVG(o.Profit),2) as AvgProfit
FROM Orders o
JOIN customers c ON o.CustomerID = c.CustomerID
Group by c.Region
Having AVG(o.Profit)>300;

##Joins + Filtering + Aggregation

#Question : 15. Total sales by category
SELECT p.Category, SUM(o.SALESAMOUNT) As TOTALSALES
FROM ORDERS o
JOIN products p ON o.ProductID = p.ProductID
GROUP BY p.Category;

#Question : 16. Top 5 products in 'Furniture' category by profit
SELECT p.ProductName, SUM(o.Profit) AS TotalProfit
FROM Orders o
JOIN Products p ON o.ProductID = p.ProductID
WHERE p.Category ='Furniture'
GROUP BY p.ProductName
ORDER BY TotalProfit Desc LIMIT 5;

#Question : 17. Region-wise order count for year 2024
SELECT c.Region,COUNT(o.OrderID) AS OrdersCount
FROM Orders o
JOIN customers c ON o.customerID = c.customerID
WHERE YEAR(o.OrderDATE) = 2024
Group by c.region;

#Question : 18. Customers who purchased 'Electronics' products
SELECT distinct c.CustomerNAME
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
JOIN products p ON o.ProductID = p.ProductID
WHERE p.Category = 'Electronics';

#Question : 19. Highest sales amount order per customer
SELECT o.CustomerID,MAX(o.SALESAMOUNT) AS MAXSALES
FROM ORDERS o
GROUP BY o.CustomerID;

#Question : 20. Number of distinct customers per region
SELECT Region, COUNT(DISTINCT CustomerID) AS NumCustomers
FROM customers
GROUP BY Region;

#Question : 21.Average quantity per order per category
SELECT p.category, Round(Avg(o.quantity),2) AS AvgQty
FROM Orders o
JOIN products p ON p.ProductID = o.ProductID
GROUP BY p.Category;

##Advanced & Analytical Functions

#Question : 22.Running total sales per region by date
SELECT c.Region, o.OrderDATE,
SUM(o.SALESAMOUNT) OVER (PARTITION BY c.Region ORDER BY o.OrderDATE) As RunningTotal
FROM Orders o
JOIN customers c ON o.CustomerID = c.CustomerID;

#Question : 23.Rank customers by total profit
SELECT c.CustomerName, SUM(o.Profit) as TotalProfit,
RANK() Over (Order by SUM(o.profit) Desc) As ProfitRank
FROM Orders o
JOIN Customers c ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerName;

#Question : 24. Percent of total sales for each product
SELECT p.ProductName,
ROUND(SUM(o.SALESAMOUNT) *100.0/SUM(SUM(o.SALESAMOUNT)) OVER(),2) AS SALESPRECENT
FROM ORDERS o
JOIN Products p ON o.ProductID = p.ProductID
GROUP BY p.ProductName;

#Question : 25. Difference in sales compared to previous order for each customer
SELECT CustomerID, OrderDate, SalesAmount,
SALESAMOUNT - LAG(SalesAMOUNT) OVER (PARTITION BY CustomerID ORDER BY OrderDate) As DiffFromPrev
FROM Orders;

#Question : 26. Best month for each category

SELECT Category, OrderMonth, TotalSales
FROM (
SELECT p.Category, DATE_FORMAT(o.OrderDate,'%Y-%m') as OrderMonth,
SUM(o.SalesAmount) as TotalSales,
RANK() OVER (PARTITION BY p.Category ORDER BY SUM(o.SalesAmount) Desc) As RankMonth
FROM Orders o
JOIN Products p ON o.ProductID = p.ProductID
GROUP BY p.Category, OrderMonth
) ranked
WHERE RankMonth =1;

#Question : 27.ustomers who increased spending compared to last year
SELECT CustomerID
FROM (
    SELECT CustomerID,
           YEAR(OrderDate) AS Yr,
           SUM(SalesAmount) AS TotalSales
    FROM orders
    GROUP BY CustomerID, YEAR(OrderDate)
) t
GROUP BY CustomerID
HAVING MAX(CASE WHEN Yr = 2024 THEN TotalSales ELSE 0 END) >
       MAX(CASE WHEN Yr = 2023 THEN TotalSales ELSE 0 END);
       
#Question : 28 . Top category in each region by total profit
SELECT Region, Category, TotalProfit
FROM (
    SELECT c.Region, p.Category, SUM(o.Profit) AS TotalProfit,
           RANK() OVER (PARTITION BY c.Region ORDER BY SUM(o.Profit) DESC) AS RankCat
    FROM orders o
    JOIN customers c ON o.CustomerID = c.CustomerID
    JOIN products p ON o.ProductID = p.ProductID
    GROUP BY c.Region, p.Category
) ranked
WHERE RankCat = 1;

#Question : 29. Days with sales above region's average
SELECT o.OrderDate, c.Region, SUM(o.SalesAmount) AS DaySales
FROM orders o
JOIN customers c ON o.CustomerID = c.CustomerID
GROUP BY o.OrderDate, c.Region
HAVING SUM(o.SalesAmount) > (
    SELECT AVG(SalesAmount) 
    FROM orders o2
    JOIN customers c2 ON o2.CustomerID = c2.CustomerID
    WHERE c2.Region = c.Region
);

#Question : 30. Yearly profit growth percentage for each region
SELECT Region, OrderYear, TotalProfit,
       LAG(TotalProfit) OVER (PARTITION BY Region ORDER BY OrderYear) AS PrevYearProfit,
       ROUND((TotalProfit - LAG(TotalProfit) OVER (PARTITION BY Region ORDER BY OrderYear)) * 100.0 / 
             NULLIF(LAG(TotalProfit) OVER (PARTITION BY Region ORDER BY OrderYear), 0), 2) AS GrowthPct
FROM (
    SELECT c.Region, YEAR(o.OrderDate) AS OrderYear, SUM(o.Profit) AS TotalProfit
    FROM orders o
    JOIN customers c ON o.CustomerID = c.CustomerID
    GROUP BY c.Region, OrderYear
) yearly;

