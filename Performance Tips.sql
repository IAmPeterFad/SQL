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