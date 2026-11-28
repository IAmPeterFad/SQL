--Stored Procedure Basic

--STEP1: Write a query
--For US customers find the total number of customers and the Average Score

alter procedure GetCustomersSummary 
@Country nvarchar(50) = 'USA' as 

begin

declare @TotalCustomers int, @AvgScore float;
--Prepared and clean up data

if exists (select 1 from Sales.Customers where Score is null and Country = @Country)
begin
	print ('Updating Null Score to 0 ')
	update Sales.Customers
	set Score = 0
	where Score is null and Country = @Country
end

else
begin
	print('No Null scores found')
end


--Generating Reports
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
