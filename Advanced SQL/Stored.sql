--Stored Procedure Basic

--STEP1: Write a query
--For US customers find the total number of customers and the Average Score

alter procedure GetCustomersSummary 
@Country nvarchar(50) = 'USA' as 

begin
	begin try
		declare @TotalCustomers int, @AvgScore float;

		-- ====================================
		-- Step 1: Prepared and clean up data
		-- ====================================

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

		-- ====================================
		-- Step 2: Generating Summary Report
		-- ====================================
		-- Calculate total customers and average scores for specific country

			select
				@TotalCustomers = count(*),
				@AvgScore = avg(Score)
			from Sales.Customers
			where Country = @Country;

			print 'Total Customers from ' + @Country + ':' + cast(@TotalCustomers as nvarchar)
			print 'Average Scores from ' + @Country + ':' + cast(@AvgScore as nvarchar)

		-- Calculate total numbers of orders and total sales for specific country

			select
				count(OrderID) TotalOrders, 
				sum(Sales) TotalSales
			from Sales.Orders o
			join Sales.Customers c
			on o.CustomerID = c.CustomerID
			where c.Country = @Country;
	end try
		-- ====================================
		-- Step 3: Error Handling
		-- ====================================
	begin catch
		print('An error occured.')
		print('Error Message: ' + error_message())
		print('Error Number: ' + cast(error_number() as nvarchar))
		print('Error Line: ' + cast(error_line() as nvarchar))
		print('Error Procedure: ' + error_procedure())
	end catch
end

exec GetCustomersSummary

--For German customers find the total number of customers and the Average Score

exec GetCustomersSummary @Country = 'Germany'

