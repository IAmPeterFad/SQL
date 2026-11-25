--Views

Create view V_MontlySummary as (

	select
	month(OrderDate) OrderMonth,
	sum(Sales) TotalSales,
	count(*) TotalOrders,
	sum(Quantity) TotalQuantity
	from SalesDB.Sales.Orders
	group by month(OrderDate)
)

--select* from V_MontlySummary

--Find the runing total sales for each month

/*select
OrderMonth,
TotalSales,
sum(TotalSales) over(order by OrderMonth) RunningTotal
from V_MontlySummary*/