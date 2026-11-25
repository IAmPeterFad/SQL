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
--#STEP3: Rank customers based on total sales per customers
, CTE_RankCustomers as 
(
select 
CustomerID,
TotalSales,
rank() over(order by TotalSales desc) as CustomerRank
from CTE_Totalsales
)
--#STEP4: Segement customers based on their total sales
, CTE_SegmentCustomers as
(
select 
CustomerID,
case
	when TotalSales > 100 then 'High'
	when TotalSales > 80 then 'Medium'
	else 'Low'
end CustomerSegments
from CTE_Totalsales
)


--Main Query
select
c.CustomerID,
c.FirstName,
c.LastName,
cts.TotalSales,
clo.LastOrderDate,
ccr.CustomerRank,
ccs.CustomerSegments
from SalesDB.Sales.Customers c
left join CTE_Totalsales cts
on cts.CustomerID = c.CustomerID
left join CTE_LastOrderDate clo
on clo.CustomerID = c.CustomerID
left join CTE_RankCustomers ccr
on ccr.CustomerID = c.CustomerID
left join CTE_SegmentCustomers ccs
on ccs.CustomerID = c.CustomerID

--Recursive CTE
--Generate a sequence of numbers from 1 to 20

with series as (
select
1 as Number
union all
select
Number + 1
from series
where Number < 20
)

select* from series
