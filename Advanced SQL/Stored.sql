--Stored Procedure Basic

--STEP1: Write a query
--For US customers find the total number of customers and the Average Score

alter procedure GetCustomersSummary 
@Country nvarchar(50) = 'USA' as 

begin

declare @TotalCustomers int, @AvgScore float;

	select
	@TotalCustomers = count(*),
	@AvgScore = avg(Score)
	from Sales.Customers
	where Country = @Country;

	print 'Total Customers from ' + @Country + ':' + cast(@TotalCustomers as nvarchar)
	print 'Average Scores from ' + @Country + ':' + cast(@AvgScore as nvarchar)

	--Find the total numbers of orders and sales

	select
	count(OrderID) TotalOrders, 
	sum(Sales) TotalSales
	from Sales.Orders o
	join Sales.Customers c
	on o.CustomerID = c.CustomerID
	where c.Country = @Country;
end

exec GetCustomersSummary

--For German customers find the total number of customers and the Average Score

exec GetCustomersSummary @Country = 'Germany'
