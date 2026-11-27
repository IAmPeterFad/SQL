--CTAS

--How to refresh CTAS

if object_id('Sales.MonthlyOrders','U') is not null
    drop table Sales.MonthlyOrders
go
select
	datename(month, OrderDate) OrderMonth,
	count(OrderID) TotalOrder
into Sales.MonthlyOrders
from SalesDB.Sales.Orders
group by datename(month, OrderDate)

--Temp Database

select*
into Sales.OrderTest
from #Orders

delete from #Orders
where OrderStatus = 'Delivered'