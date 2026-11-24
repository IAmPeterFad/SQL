--Common Table Expression 

--Standalone CTE
--#STEP1: Find the total sales per customers

with CTE_Totalsales as
(
	select 
		CustomerID,
		sum(Sales) TotalSales
	from SalesDB.Sales.Orders
	group by CustomerID
)
--#STEP2: Find the last order date for each customer
, CTE_LastOrderDate as
(
select 
	CustomerID,
	max(OrderDate) as LastOrderDate
from SalesDB.Sales.Orders
group by CustomerID
)

--Main Query
select
c.CustomerID,
c.FirstName,
c.LastName,
cts.TotalSales,
clo.LastOrderDate
from SalesDB.Sales.Customers c
left join CTE_Totalsales cts
on cts.CustomerID = c.CustomerID
left join CTE_LastOrderDate clo
on clo.CustomerID = c.CustomerID