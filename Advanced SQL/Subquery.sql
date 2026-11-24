--Metadata

select distinct TABLE_NAME
from INFORMATION_SCHEMA.COLUMNS

--Subquery

--find the products that have a price higher than the average prices of all products

--main query
select*
from(
--subquery
	select
	ProductID,
	Price,
	avg(Price) over() as AvgPrice
	from SalesDB.Sales.Products)t
where Price > AvgPrice

--Find the customer based on their total amount of sales

select*
from(
	select 
	CustomerID,
	sum(Sales) over(partition by CustomerID) TotalSales
	from SalesDB.Sales.Orders
)t Order by TotalSales desc;


select*,
rank() over(order by TotalSales desc) Rank
from(
select
CustomerID,
sum(Sales) TotalSales
from SalesDB.Sales.Orders
group by CustomerID)t

--Select Subquery
--Shows the productIDs,names,prices and total numbers of orders

select 
	ProductID,
	Product,
	Price,
	(select count(*) from SalesDB.Sales.Orders) TotalOrders
from SalesDB.Sales.Products

--Join Subquery
--Show all customers details and find the total orders for each customers.

select c.*,o.TotalOrders
from SalesDB.Sales.Customers c
left join(
	select CustomerID,
	count(*) TotalOrders
	from SalesDB.Sales.Orders
	group by CustomerID) o
on c.CustomerID = o.CustomerID


select distinct c.*,o.TotalOrders
from SalesDB.Sales.Customers c
left join(
	select CustomerID,OrderID,
	count(*) over(partition by CustomerID) TotalOrders
	from SalesDB.Sales.Orders) o
on c.CustomerID = o.CustomerID

--Where Subquery
--Find the products that have a price higher than the average prices of all products

select 
ProductID,
Price,
(select avg(Price) from SalesDB.Sales.Products) AvgPrice
from SalesDB.Sales.Products
where Price >
(select avg(Price) from SalesDB.Sales.Products)

--IN Operator
--Show the details of orders made by customers in Germany

select CustomerID,Country
from SalesDB.Sales.Customers

select *
from SalesDB.Sales.Orders o
where o.CustomerID in 
	(select CustomerID
	from SalesDB.Sales.Customers c
	where country = 'Germany')

--Show the details of orders made by customers who are not Germany

select *
from SalesDB.Sales.Orders o
where o.CustomerID in 
	(select CustomerID
	from SalesDB.Sales.Customers c
	where country != 'Germany')

--Any Operator in where subquery
--Find females employees whose saleries are greater than any male employees

select
EmployeeID,
FirstName,
Gender,
Salary
from SalesDB.Sales.Employees
where Gender = 'F' and Salary > any 
	(select Salary
	from SalesDB.Sales.Employees
	where Gender = 'M')

--All Operator in where subquery
--Find females employees whose saleries are greater than 
--the saleries of all male employees

select
EmployeeID,
FirstName,
Gender,
Salary
from SalesDB.Sales.Employees
where Gender = 'F' and Salary > all 
	(select Salary
	from SalesDB.Sales.Employees
	where Gender = 'M')

--Show all customers details and find the total orders of each customers

select*
from SalesDB.Sales.Customers c
left join (
select
CustomerID,
count(*) TotalOrders
from SalesDB.Sales.Orders 
group by CustomerID) o
on c.CustomerID = o.CustomerID

--correlated subquery
--Show all customers details and find the total orders of each customers

select*,
(select count(*) from SalesDB.Sales.Orders o where o.CustomerID = c.CustomerID) TotalSales
from SalesDB.Sales.Customers c

--Exists
--Show the order details of customers in Germany

select*
from SalesDB.Sales.Orders o
where exists (
			select 1
			from SalesDB.Sales.Customers c
			where Country = 'Germany'
			and o.CustomerID = c.CustomerID)

--Show the order details of customers in Germany

select*
from SalesDB.Sales.Orders o
where not exists (
			select 1
			from SalesDB.Sales.Customers c
			where Country = 'Germany'
			and o.CustomerID = c.CustomerID)

