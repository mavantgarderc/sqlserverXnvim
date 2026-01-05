-- Example queries for the Ecommerce sample database
-- Used together with:
--   - sqlserverXlinux (sample Ecommerce DB)
--   - sqlserverXnvim (this repo)
--
-- Steps:
-- 1. Ensure Ecommerce DB is created and populated (see sqlserverXlinux docs).
-- 2. Open this file in Neovim.
-- 3. Connect to the DB (e.g. mssql-local).
-- 4. Use <leader>ss / <leader>sf / <localleader>r / <localleader>R to run queries.
------------------------------------------------------------
-- 1. Basic sanity checks
------------------------------------------------------------
-- How many customers?
SELECT
	COUNT(*) AS CustomerCount
FROM
	Customers;
-- How many products?
SELECT
	COUNT(*) AS ProductCount
FROM
	Products;
-- Recent orders
SELECT
	TOP(
		10
	)o.Id,
	o.CustomerId,
	o.TotalAmount,
	o.Status,
	o.CreatedAt
FROM
	Orders AS o
ORDER BY
	o.CreatedAtDESC;
------------------------------------------------------------
-- 2. Top customers by total spend
------------------------------------------------------------
SELECT
	TOP(
		10
	)c.Id,
	c.FullName,
	c.Email,
	SUM(o.TotalAmount) AS TotalSpent,
	COUNT(o.Id) AS OrderCount
FROM
	Customers AS c
JOIN Orders AS o
	ON o.CustomerId = c.Id
GROUP BY
	c.Id,
	c.FullName,
	c.Email
ORDER BY
	TotalSpentDESC;
------------------------------------------------------------
-- 3. Product sales summary
------------------------------------------------------------
SELECT
	p.Id,
	p.Name,
	p.Sku,
	SUM(oi.Quantity) AS UnitsSold,
	SUM(oi.LineTotal) AS Revenue,
	MIN(o.CreatedAt) AS FirstOrderAt,
	MAX(o.CreatedAt) AS LastOrderAt
FROM
	Products AS p
JOIN OrderItems AS oi
	ON oi.ProductId = p.Id
JOIN Orders AS o
	ON o.Id = oi.OrderId
GROUP BY
	p.Id,
	p.Name,
	p.Sku
ORDER BY
	RevenueDESC;
------------------------------------------------------------
-- 4. Daily revenue (last 30 days)
------------------------------------------------------------
SELECT
	CAST(o.CreatedAt AS DATE) AS OrderDate,
	SUM(o.TotalAmount) AS DailyRevenue,
	COUNT(o.Id) AS OrderCount
FROM
	Orders AS o
WHERE
	o.CreatedAt >= DATEADD(DAY, -30, SYSUTCDATETIME())
GROUP BY
	CAST(o.CreatedAt AS DATE)
ORDER BY
	OrderDateDESC;
------------------------------------------------------------
-- 5. Orders with their line items (joined view)
------------------------------------------------------------
SELECT
	o.Id AS OrderId,
	o.CreatedAt AS OrderCreatedAt,
	c.FullName AS CustomerName,
	p.Name AS ProductName,
	oi.Quantity,
	oi.UnitPrice,
	oi.LineTotal
FROM
	Orders AS o
JOIN Customers AS c
	ON c.Id = o.CustomerId
JOIN OrderItems AS oi
	ON oi.OrderId = o.Id
JOIN Products AS p
	ON p.Id = oi.ProductId
ORDER BY
	o.CreatedAtDESC,
	o.Id,
	p.Name;
