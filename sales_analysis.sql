/*
Project: Retail Sales Database Design & SQL Analytics
Author: NagaSreeja Allampally
Database: SQLite
Purpose: Demonstrate transaction management and retail analytics.
Prerequisite: Run database_setup.sql on an empty database first.
Run this script once after setup; the transaction section adds sample orders.
*/
PRAGMA foreign_keys = ON;

-- 1. Transaction management (adapted from the original coursework)

INSERT INTO CUSTOMER VALUES ('T104', 'Wes', 'Thomas', '4695551215', '22');
INSERT INTO PRODUCT VALUES (246, 'Milwaukee Power Drill', '2', 179.00);
-- Explicit order IDs for this reproducible sample; avoid MAX(id)+1.
INSERT INTO ORDERS VALUES (110, '2022-01-28', 'T104'),
                         (111, '2022-01-29', 'S100');
INSERT INTO ORDERDETAIL (OrderID, ProdID, ProdQty, ProdPrice)
SELECT 110, ProdID, CASE WHEN ProdID = 407 THEN 2 ELSE 1 END, ProdPrice
FROM PRODUCT WHERE ProdID IN (618, 407, 124);
INSERT INTO ORDERDETAIL (OrderID, ProdID, ProdQty, ProdPrice)
SELECT 111, ProdID, CASE ProdID WHEN 535 THEN 3 WHEN 610 THEN 2 ELSE 1 END, ProdPrice
FROM PRODUCT WHERE ProdID IN (535, 246, 610);
UPDATE CUSTOMER SET CustPhone = '8175558918' WHERE CustID = 'B200';


-- 2. Core business queries
-- Q01: Sales representatives and commission rates
SELECT s.SalesRepFName || ' ' || s.SalesRepLName AS SalesRepName,
       s.SalesRepID, c.CommClass, c.CommRate
FROM SALESREP s JOIN COMMISSION c ON s.CommClass = c.CommClass
ORDER BY s.SalesRepLName;

-- Q02: Transaction line items
SELECT OrderID, ProdID, ProdQty, ROUND(ProdPrice, 2) AS UnitPrice
FROM ORDERDETAIL ORDER BY OrderID, ProdID;

-- Q03: Customer assignments (format phone numbers, preserve missing values)
SELECT c.CustID, c.CustFName, c.CustLName,
       CASE WHEN c.CustPhone IS NOT NULL THEN '(' || SUBSTR(c.CustPhone,1,3)
            || ') ' || SUBSTR(c.CustPhone,4,3) || '-' || SUBSTR(c.CustPhone,7,4) END AS CustPhone,
       s.SalesRepID, s.SalesRepFName, s.SalesRepLName
FROM CUSTOMER c JOIN SALESREP s ON c.SalesRepID = s.SalesRepID
ORDER BY c.CustID;

-- Q04: Highest commission rate in each department (including ties)
SELECT d.DeptID, d.DeptName, s.SalesRepID, s.SalesRepFName, s.SalesRepLName,
       c.CommClass, c.CommRate
FROM DEPARTMENT d JOIN SALESREP s ON d.DeptID = s.DeptID
JOIN COMMISSION c ON s.CommClass = c.CommClass
WHERE c.CommRate = (SELECT MAX(c2.CommRate) FROM SALESREP s2
                   JOIN COMMISSION c2 ON s2.CommClass = c2.CommClass
                   WHERE s2.DeptID = d.DeptID)
ORDER BY d.DeptID, s.SalesRepID;

-- Q05: Most expensive item in order 100, using actual transaction price
SELECT p.ProdID, p.ProdName, pc.ProdCatName, od.ProdPrice AS TransactionPrice
FROM ORDERDETAIL od JOIN PRODUCT p ON od.ProdID = p.ProdID
JOIN PRODCAT pc ON p.ProdCatID = pc.ProdCatID
WHERE od.OrderID = 100 AND od.ProdPrice = (
    SELECT MAX(ProdPrice) FROM ORDERDETAIL WHERE OrderID = 100);

-- Q06: Sales representative headcount by department
SELECT d.DeptName, COUNT(s.SalesRepID) AS SalesRepCount
FROM DEPARTMENT d LEFT JOIN SALESREP s ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName ORDER BY SalesRepCount, d.DeptName;

-- Q07: Representatives with positive commission rates at or below 5%
SELECT s.SalesRepID, s.SalesRepFName, s.SalesRepLName,
       ROUND(c.CommRate * 100, 2) AS CommissionPercent
FROM SALESREP s JOIN COMMISSION c ON s.CommClass = c.CommClass
WHERE c.CommRate > 0 AND c.CommRate <= 0.05 ORDER BY c.CommRate DESC;

-- Q08: Order history and currently assigned sales representatives
SELECT o.OrderID, STRFTIME('%m/%d/%Y', o.OrderDate) AS OrderDate,
       c.CustID, c.CustFName, c.CustLName, s.SalesRepID, s.SalesRepFName, s.SalesRepLName
FROM ORDERS o JOIN CUSTOMER c ON o.CustID = c.CustID
JOIN SALESREP s ON c.SalesRepID = s.SalesRepID ORDER BY o.OrderID;

-- Q09: Item-level revenue for order 104
SELECT od.OrderID, p.ProdID, p.ProdName, p.ProdCatID, od.ProdPrice,
       od.ProdQty, ROUND(od.ProdPrice * od.ProdQty, 2) AS ExtendedPrice
FROM ORDERDETAIL od JOIN PRODUCT p ON od.ProdID = p.ProdID
WHERE od.OrderID = 104 ORDER BY ExtendedPrice;

-- Q10: Department headcount and average commission percentage
SELECT d.DeptID, d.DeptName, COUNT(s.SalesRepID) AS SalesRepCount,
       ROUND(AVG(c.CommRate) * 100, 2) AS AvgCommissionPercent
FROM DEPARTMENT d LEFT JOIN SALESREP s ON d.DeptID = s.DeptID
LEFT JOIN COMMISSION c ON s.CommClass = c.CommClass
GROUP BY d.DeptID, d.DeptName ORDER BY AvgCommissionPercent;

-- Q11: Representatives eligible for positive commissions
SELECT s.SalesRepID, s.SalesRepFName, s.SalesRepLName, d.DeptName,
       c.CommClass, ROUND(c.CommRate * 100, 2) AS CommissionPercent
FROM SALESREP s JOIN COMMISSION c ON s.CommClass = c.CommClass
JOIN DEPARTMENT d ON s.DeptID = d.DeptID
WHERE c.CommRate > 0 ORDER BY s.SalesRepID;

-- Q12: Class A representatives by department
SELECT s.SalesRepID, s.SalesRepFName || ' ' || s.SalesRepLName AS SalesRepName,
       d.DeptID, d.DeptName
FROM SALESREP s JOIN DEPARTMENT d ON s.DeptID = d.DeptID
WHERE s.CommClass = 'A' ORDER BY d.DeptID, s.SalesRepID;

-- Q13: Total revenue for order 104
SELECT OrderID, ROUND(SUM(ProdQty * ProdPrice), 2) AS OrderTotal
FROM ORDERDETAIL WHERE OrderID = 104 GROUP BY OrderID;

-- Q14: Average transaction unit price across order lines (unweighted)
SELECT ROUND(AVG(ProdPrice), 2) AS AvgTransactionUnitPrice FROM ORDERDETAIL;

-- Q15: Products appearing in the most distinct orders (including ties)
WITH product_orders AS (
    SELECT ProdID, COUNT(DISTINCT OrderID) AS OrderCount
    FROM ORDERDETAIL GROUP BY ProdID
)
SELECT p.ProdID, p.ProdName, p.ProdPrice, po.OrderCount
FROM product_orders po JOIN PRODUCT p ON po.ProdID = p.ProdID
WHERE po.OrderCount = (SELECT MAX(OrderCount) FROM product_orders)
ORDER BY p.ProdID;

-- Q16: Lowest-priced products within each category (including ties)
SELECT p.ProdCatID, p.ProdID, p.ProdName, p.ProdPrice
FROM PRODUCT p WHERE p.ProdPrice = (
    SELECT MIN(p2.ProdPrice) FROM PRODUCT p2 WHERE p2.ProdCatID = p.ProdCatID)
ORDER BY p.ProdCatID, p.ProdID;

-- Q17: Products priced above the average catalog price
SELECT p.ProdID, p.ProdName, pc.ProdCatName, p.ProdPrice
FROM PRODUCT p JOIN PRODCAT pc ON p.ProdCatID = pc.ProdCatID
WHERE p.ProdPrice > (SELECT AVG(ProdPrice) FROM PRODUCT) ORDER BY p.ProdPrice DESC;

-- Q18: Orders through January 26, 2022
SELECT o.OrderID, STRFTIME('%m-%d-%Y', o.OrderDate) AS OrderDate,
       c.CustID, c.CustFName || ' ' || c.CustLName AS CustomerName, c.CustPhone
FROM ORDERS o JOIN CUSTOMER c ON o.CustID = c.CustID
WHERE o.OrderDate <= '2022-01-26' ORDER BY o.OrderDate, c.CustID;

-- Q19: Customer lookup by first-name prefix
SELECT CustID, CustFName, CustLName FROM CUSTOMER
WHERE CustFName LIKE 'A%' ORDER BY CustLName;

-- Q20: Customers assigned to representative 12
SELECT CustID, CustFName || ' ' || CustLName AS CustomerName,
       CASE WHEN CustPhone IS NOT NULL THEN SUBSTR(CustPhone,1,3) || '-'
            || SUBSTR(CustPhone,4,3) || '-' || SUBSTR(CustPhone,7,4) END AS Phone
FROM CUSTOMER WHERE SalesRepID = '12' ORDER BY CustID;

-- 3. Portfolio extension: business analytics
-- Q21: Overall sales KPIs, with average order value
WITH order_totals AS (
    SELECT o.OrderID, COALESCE(SUM(od.ProdQty * od.ProdPrice),0) AS Revenue,
           COALESCE(SUM(od.ProdQty),0) AS Units
    FROM ORDERS o LEFT JOIN ORDERDETAIL od ON o.OrderID = od.OrderID
    GROUP BY o.OrderID
)
SELECT COUNT(*) AS TotalOrders, SUM(Units) AS TotalUnits,
       ROUND(SUM(Revenue),2) AS TotalRevenue, ROUND(AVG(Revenue),2) AS AvgOrderValue
FROM order_totals;

-- Q22: Product performance by revenue and units sold
SELECT p.ProdID, p.ProdName, COALESCE(SUM(od.ProdQty),0) AS UnitsSold,
       COUNT(DISTINCT od.OrderID) AS Orders,
       ROUND(COALESCE(SUM(od.ProdQty * od.ProdPrice),0),2) AS Revenue
FROM PRODUCT p LEFT JOIN ORDERDETAIL od ON p.ProdID = od.ProdID
GROUP BY p.ProdID, p.ProdName ORDER BY Revenue DESC, p.ProdID;

-- Q23: Customer lifetime revenue within the sample period and rank
WITH customer_sales AS (
    SELECT c.CustID, c.CustFName || ' ' || c.CustLName AS CustomerName,
           COUNT(DISTINCT o.OrderID) AS Orders,
           ROUND(COALESCE(SUM(od.ProdQty * od.ProdPrice),0),2) AS Revenue
    FROM CUSTOMER c LEFT JOIN ORDERS o ON c.CustID = o.CustID
    LEFT JOIN ORDERDETAIL od ON o.OrderID = od.OrderID
    GROUP BY c.CustID, c.CustFName, c.CustLName
)
SELECT *, DENSE_RANK() OVER (ORDER BY Revenue DESC) AS RevenueRank
FROM customer_sales ORDER BY RevenueRank, CustID;

-- Q24: Department revenue attributed using current customer assignments
SELECT d.DeptID, d.DeptName, COUNT(DISTINCT o.OrderID) AS Orders,
       ROUND(COALESCE(SUM(od.ProdQty * od.ProdPrice),0),2) AS Revenue
FROM DEPARTMENT d LEFT JOIN SALESREP s ON d.DeptID = s.DeptID
LEFT JOIN CUSTOMER c ON s.SalesRepID = c.SalesRepID
LEFT JOIN ORDERS o ON c.CustID = o.CustID
LEFT JOIN ORDERDETAIL od ON o.OrderID = od.OrderID
GROUP BY d.DeptID, d.DeptName ORDER BY Revenue DESC, d.DeptID;

-- Q25: Representative revenue ranking and estimated commissions
-- Estimates use current assignments and rates, not historical payroll records.
WITH rep_sales AS (
    SELECT s.SalesRepID, s.SalesRepFName || ' ' || s.SalesRepLName AS SalesRepName,
           cm.CommRate, ROUND(COALESCE(SUM(od.ProdQty * od.ProdPrice),0),2) AS Revenue
    FROM SALESREP s JOIN COMMISSION cm ON s.CommClass = cm.CommClass
    LEFT JOIN CUSTOMER c ON s.SalesRepID = c.SalesRepID
    LEFT JOIN ORDERS o ON c.CustID = o.CustID
    LEFT JOIN ORDERDETAIL od ON o.OrderID = od.OrderID
    GROUP BY s.SalesRepID, s.SalesRepFName, s.SalesRepLName, cm.CommRate
)
SELECT SalesRepID, SalesRepName, Revenue, ROUND(Revenue * CommRate,2) AS EstimatedCommission,
       DENSE_RANK() OVER (ORDER BY Revenue DESC) AS RevenueRank
FROM rep_sales ORDER BY RevenueRank, SalesRepID;

-- Q26: Product category share of total revenue
WITH category_sales AS (
    SELECT pc.ProdCatID, pc.ProdCatName,
           COALESCE(SUM(od.ProdQty * od.ProdPrice),0) AS Revenue
    FROM PRODCAT pc LEFT JOIN PRODUCT p ON pc.ProdCatID = p.ProdCatID
    LEFT JOIN ORDERDETAIL od ON p.ProdID = od.ProdID
    GROUP BY pc.ProdCatID, pc.ProdCatName
)
SELECT ProdCatName, ROUND(Revenue,2) AS Revenue,
       ROUND(100.0 * Revenue / NULLIF(SUM(Revenue) OVER (),0),2) AS RevenueSharePercent
FROM category_sales ORDER BY Revenue DESC, ProdCatID;

-- Q27: Daily revenue and cumulative revenue over the sample period
WITH daily_sales AS (
    SELECT o.OrderDate, COUNT(DISTINCT o.OrderID) AS Orders,
           COALESCE(SUM(od.ProdQty * od.ProdPrice),0) AS Revenue
    FROM ORDERS o LEFT JOIN ORDERDETAIL od ON o.OrderID = od.OrderID
    GROUP BY o.OrderDate
)
SELECT OrderDate, Orders, ROUND(Revenue,2) AS DailyRevenue,
       ROUND(SUM(Revenue) OVER (ORDER BY OrderDate ROWS UNBOUNDED PRECEDING),2) AS CumulativeRevenue
FROM daily_sales ORDER BY OrderDate;

-- 4. Integrity check (no rows = no foreign key violations)
PRAGMA foreign_key_check;
