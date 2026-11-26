--Views

/*Create view V_MontlySummary as (

	select
	month(OrderDate) OrderMonth,
	sum(Sales) TotalSales,
	count(*) TotalOrders,
	sum(Quantity) TotalQuantity
	from SalesDB.Sales.Orders
	group by month(OrderDate)
)*/


--select* from V_MontlySummary

--Find the runing total sales for each month

/*select
OrderMonth,
TotalSales,
sum(TotalSales) over(order by OrderMonth) RunningTotal
from V_MontlySummary*/

--Provide views that combines details from products, orders, customers and employees

/*create view V_OrdersDetails as (
	select
	o.OrderID,
	o.OrderDate,
	p.Product,
	p.Category,
	coalesce(c.FirstName, '') + ' ' + coalesce(c.LastName, '') CustomerName,
	c.Country,
	coalesce(e.FirstName, '') + ' ' + coalesce(e.LastName, '') SalesName,
	e.Department,
	o.Sales,
	o.Quantity
	from SalesDB.Sales.Orders o
	left join SalesDB.Sales.Products p
	on p.ProductID = o.ProductID
	left join SalesDB.Sales.Customers c
	on c.CustomerID = o.CustomerID
	left join SalesDB.Sales.Employees e
	on e.EmployeeID = o.SalesPersonID
)*/

--Data Security Use case

--Provide a view for the EU sales team that combines details from 
--all tables and excludes data related to the USA

create view Sales.V_EU_Sales as (
	select
	o.OrderID,
	o.OrderDate,
	p.Product,
	p.Category,
	coalesce(c.FirstName, '') + ' ' + coalesce(c.LastName, '') CustomerName,
	c.Country,
	coalesce(e.FirstName, '') + ' ' + coalesce(e.LastName, '') SalesName,
	e.Department,
	o.Sales,
	o.Quantity
	from SalesDB.Sales.Orders o
	left join SalesDB.Sales.Products p
	on p.ProductID = o.ProductID
	left join SalesDB.Sales.Customers c
	on c.CustomerID = o.CustomerID
	left join SalesDB.Sales.Employees e
	on e.EmployeeID = o.SalesPersonID
	where c.Country != 'USA'
)