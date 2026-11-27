--Stored Procedure Basic

--STEP1: Write a query
--For US customers find the total number of customers and the Average Score

alter procedure GetCustomersSummary 
@Country nvarchar(50) = 'USA' as 

begin
	select
	count(*) TotalCustomers,
	avg(Score) AvgScore
	from Sales.Customers
	where Country = @Country
end

exec GetCustomersSummary

--For German customers find the total number of customers and the Average Score

exec GetCustomersSummary @Country = 'Germany'
