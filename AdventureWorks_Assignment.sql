USE AdventureWorks2022
--Question A
SELECT COUNT(*) AS TotalRecords
FROM Sales.SalesPerson;

--Question B
SELECT FirstName, LastName
FROM  Person.Person
WHERE FirstName LIKE 'B%';

--Question C
SELECT Person.FirstName, Person.LastName
FROM HumanResources.Employee
JOIN Person.Person ON Employee.BusinessEntityID = Person.BusinessEntityID
WHERE Employee.JobTitle IN ('Design Engineer', 'Tool Designer', 'Marketing Assistant');

--Question D
SELECT Name, Color
FROM Production.Product
WHERE Weight = (SELECT MAX(Weight)
                 FROM Production.Product);

--Question E
SELECT Description, ISNULL(MaxQty, 0.00)
FROM Sales.SpecialOffer;

--Question F
SELECT AVG(AverageRate) AS OverallAverageRate
FROM Sales.CurrencyRate
WHERE YEAR(CurrencyRateDate) = 2005
AND FromCurrencyCode = 'USD'
AND ToCurrencyCode = 'GBP';

--Question G
SELECT ROW_NUMBER() OVER(ORDER BY FirstName) As Numbers, 
       FirstName,
	   LastName
FROM Person.Person
WHERE FirstName LIKE 'Z%';

--Question i

SELECT CommissionPct, BusinessEntityID,

  CASE

  WHEN CommissionPct = 0.00 THEN 'Band 0'
  WHEN CommissionPct <= 0.01 THEN 'Band 1'
  WHEN CommissionPct <= 0.015 THEN 'Band 2'
  WHEN CommissionPct > 0.015 THEN 'Band 2'
    
  END AS[Commision Band]
 
FROM Sales.SalesPerson
ORDER BY CommissionPct;


--Execise 2
SELECT c.CustomerID
FROM Sales.Customer c
LEFT JOIN Sales.SalesOrderHeader ON c.CustomerID = c.CustomerID
WHERE SalesOrderID IS NULL;

GO

SELECT CustomerID
FROM Sales.Customer
WHERE CustomerID NOT IN(
    SELECT DISTINCT CustomerID FROM Sales.SalesOrderHeader

 );

 GO

 WITH CustomersWithOrders AS (
   SELECT DISTINCT CustomerID FROM Sales.SalesOrderHeader
 )
 SELECT c.CustomerID
 FROM Sales.Customer c
 LEFT JOIN CustomersWithOrders o ON c.CustomerID = o.CustomerID
 WHERE o.CustomerID IS NULL;

 GO

 SELECT CustomerID
 FROM Sales.Customer c
 WHERE NOT EXISTS(
    SELECT 1 FROM Sales.SalesOrderHeader o WHERE O.CustomerID = C.CustomerID
   );

  GO


  --Exercise 3
  WITH HighSpenders As (
    SELECT CustomerID, SUM(TotalDue) AS TotalSpent
	FROM Sales.SalesOrderHeader
	GROUP BY CustomerID
	HAVING SUM(TotalDue) > 70000
   )
   SELECT TOP  5 o.SalesOrderID, o.OrderDate, o.CustomerID, o.TotalDue
   FROM Sales.SalesOrderHeader o
   INNER JOIN HighSpenders h ON o.CustomerID = h.CustomerID
   ORDER BY o.OrderDate;

   --Exercise 4
   GO
   CREATE FUNCTION dbo.GetConvertedSalesOrderDetails
   (
     @SalesOrderID INT,
	 @CurrencyCode NCHAR(3),
	 @RateDate DATE
   
   )
   RETURNS TABLE
   AS
   RETURN
   (
     SELECT
	  d.SalesOrderID,
	  d.ProductID,
	  d.OrderQty,
	  d.UnitPrice * r.EndOfDayRate AS ConvertedUnitPrice,
	   @CurrencyCode As CurrencyCode,
	  @RateDate AS RateDate

	  FROM Sales.SalesOrderDetail d
	  CROSS APPLY(
	   SELECT TOP 1 EndOfDayRate
	   FROM Sales.CurrencyRate
	   WHERE ToCurrencyCode = @CurrencyCode
	   AND CurrencyRateDate = @CurrencyCode
	   --ORDER BY CurrencyRateDateID 
	  
	  )r

   WHERE d.SalesOrderID = @SalesOrderID
   )















