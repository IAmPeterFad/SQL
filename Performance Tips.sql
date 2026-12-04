--Performance Tips

-- ===============================================
-- Tip 1: Select only what you need
-- ===============================================

-- Bad Practice
select* from Sales.Customers

-- Good Practice
select CustomerID,FirstName,LastName from Sales.Customers

-- ===============================================
-- Tip 2: Avoid unnecessary DISTINCT & ORDER BY
-- ===============================================

--Bad Practice
select distinct FirstName
from Sales.Customers
order by FirstName

--Good Practice
select FirstName from Sales.Customers

-- ===============================================
-- Tip 3: For exploration purpose limit the Rows
-- ===============================================

--Bad Practice
select
	OrderID,
	Sales
from Sales.Orders

--Good Practice
select top 10
	OrderID,
	Sales
from Sales.Orders

-- ==================================================================================
-- Tip 4: Create nonclustered index on frequently used Columns in the WHERE clause
-- ==================================================================================

select* from Sales.Orders where OrderStatus = 'Delivered'

create nonclustered index idx_Orders_OrderStatus
on Sales.Orders (OrderStatus)

-- ==================================================================================
-- Tip 5: Avoid applying functions to Columns in the WHERE clause
-- ==================================================================================

--Bad Practice
select* from Sales.Orders
where lower(OrderStatus) = 'delivered'

--Good Practice
select* from Sales.Orders
where OrderStatus = 'Delivered'

--Bad Practice
select* from Sales.Customers 
where substring(FirstName,1,1) = 'A'

--Good Practice
select* from Sales.Customers
where FirstName like 'A%'

--Bad Practice
select* from Sales.Orders
where year(OrderDate) = 2025

--Good Practice
select* from Sales.Orders
where OrderDate between '2025-01-01' and '2025-12-31'

-- ==================================================================================
-- Tip 6: Avoid leading wildcards as they prevent index usage
-- ==================================================================================

--Bad Practice
select* from Sales.Customers
where LastName like '%Gold%'

--Good Practice
select* from Sales.Customers
where LastName like 'Gold%'

-- ==================================================================================
-- Tip 7: Use IN instead of mutiple OR 
-- ==================================================================================

--Bad Practice
select* from Sales.Orders
where CustomerID = 1 or CustomerID = 2 or CustomerID = 3

--Good Practice
select* from Sales.Orders
where CustomerID in (1,2,3)

-- ==================================================================================
-- Tip 8: Understand The Speed of JOINS and use INNER JOIN when possible
-- ==================================================================================

--Best Performance

select c.FirstName,o.OrderID from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID

--Slightly Slower Performance

select c.FirstName,o.OrderID from Sales.Customers c
right join Sales.Orders o
on c.CustomerID = o.CustomerID

select c.FirstName,o.OrderID from Sales.Customers c
left join Sales.Orders o
on c.CustomerID = o.CustomerID

--Worst Performance

/*select c.FirstName,o.OrderID from Sales.Customers c
outer join Sales.Orders o
on c.CustomerID = o.CustomerID */

-- ==================================================================================
-- Tip 9: Use Explicit join instead of implicit join 
-- ==================================================================================

--Bad Practice
select o.OrderID,c.FirstName
from Sales.Customers c, Sales.Orders o
where c.CustomerID = o.CustomerID

--Good Practice
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID

-- ==================================================================================
-- Tip 10: Make sure to index the columns used in the ON clause
-- ==================================================================================

select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID

create nonclustered index ix_Orders_CustomerID
on Sales.Orders (CustomerID)

-- ==================================================================================
-- Tip 11: Filter before joining (BIG TABLES) 
-- ==================================================================================

-- Filter after join (Where)
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
where o.OrderStatus = 'Delivered'

-- Filter during join (on)
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
and o.OrderStatus = 'Delivered'

-- Filter before join (Subquery)

select c.FirstName,o.OrderID
from Sales.Customers c
inner join	(select OrderID,CustomerID from Sales.Orders where OrderStatus = 'Delivered')o
on c.CustomerID = o.CustomerID

-- ==================================================================================
-- Tip 12: Aggregate Before Joining (Big Tables)
-- ==================================================================================

--Best Practice for small and medium tables
--Grouping and Joining
select c.CustomerID, c.FirstName, count(OrderID) as OrderCount
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
group by c.CustomerID, c.FirstName

--Best Practice for big tables
--Pre aggregated subquery
select c.CustomerID,c.FirstName,o.OrderCount
from Sales.Customers c
inner join(
	select CustomerID, count(OrderID) as OrderCount
	from Sales.Orders
	group by CustomerID
) o
on c.CustomerID = o.CustomerID

--Bad Practice
--Correlated Subquery
select
	c.CustomerID,
	c.FirstName,
	(select count(OrderID)
	from Sales.Orders o
	where c.CustomerID = o.CustomerID) as OrderCount
from Sales.Customers c

-- ==================================================================================
-- Tip 13: Use UNION Instead of OR in joins
-- ==================================================================================

--Bad Practice
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
or c.CustomerID = o.SalesPersonID

--Best Practice
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
union
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.SalesPersonID

-- ==================================================================================
-- Tip 14: Check for Nested Loops and use SQL HINTS
-- ==================================================================================

--Bad Practice
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID

--Best Practice
select o.OrderID, c.FirstName
from Sales.Customers c
inner join Sales.Orders o
on c.CustomerID = o.CustomerID
option (hash join)

-- ==================================================================================
-- Tip 15: Use UNION ALL instead of using UNION | Duplicates are acceptable
-- ==================================================================================

select CustomerID from Sales.Orders
union
select CustomerID from Sales.OrdersArchive

--Best Practice
select CustomerID from Sales.Orders
union all
select CustomerID from Sales.OrdersArchive

-- ========================================================================================
-- Tip 15: Use UNION ALL + Distinct instead of using UNION | Duplicates are not acceptable
-- ========================================================================================

--Bad Practice
select CustomerID from Sales.Orders
union
select CustomerID from Sales.OrdersArchive

--Best Practice
select distinct CustomerID
from (
select CustomerID from Sales.Orders
union all
select CustomerID from Sales.OrdersArchive
) as CombinedData

--Aggregate Functions
-- ========================================================================================
-- Tip 16: Use Columnstore index for Aggregations on Large Tables
-- ========================================================================================

select CustomerID, count(OrderID) as OrderCount
from Sales.Orders
group by CustomerID

create clustered columnstore index idx_Orders_Columnstore on Sales.Orders

-- ========================================================================================
-- Tip 17: Pre-Aggregate Data and store it in new Table for reporting
-- ========================================================================================

select month(OrderDate) OrderMonth, sum(Sales) TotalSales
into Sales.SalesSummary
from Sales.Orders
group by month(OrderDate)

select OrderMonth,TotalSales
from Sales.SalesSummary

-- ========================================================================================
-- Tip 18: Avoid Redundant logic in your query
-- ========================================================================================

--Bad Practice
select EmployeeID,FirstName, 'Above Average' Status
from Sales.Employees
where Salary > (select avg(Salary) from Sales.Employees)
union all
select EmployeeID,FirstName, 'Below Average' Status
from Sales.Employees
where Salary < (select avg(Salary) from Sales.Employees)

--Good Practice
select 
EmployeeID,
FirstName,
case
	when Salary > avg(Salary) over() then 'Above Average'
	when Salary < avg(Salary) over() then 'Below Average'
	else 'Average'
end as Status
from Sales.Employees

--Best Practices for DDL
--Creating Tables

create table CustomersInfo (
	CustomerID int primary key clustered,
	FirstName Varchar(50) not null,
	LastName varchar(50) not null,
	Country varchar(50) not null,
	TotalPurchase float,
	Score int,
	Birthday date,
	EmployeeID int,
	constraint FK_CustomersInfo_EmployeeID foreign key (EmployeeID)
		references Sales.Employees(EmployeeID)
)