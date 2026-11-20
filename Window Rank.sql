--Window Rank Function

--Rank the orders based on their sales from highest to lowest

select OrderID,Sales,
row_number() over(order by Sales desc) SalesRank_Row,
rank() over(order by Sales desc) SalesRank_Rank,
dense_rank() over(order by Sales desc) SalesRank_Dense
from SalesDB.Sales.Orders

--Find the top highest sales for each product

select*
from(
	select OrderID,ProductID,Sales,
	row_number() over(partition by ProductID order by Sales Desc) RankByProduct
	from SalesDB.Sales.Orders
)t where RankByProduct = 1

--Find the lowest two customers based on their total sales

select*
from(
	select CustomerID,
	sum(Sales) TotalSales,
	rank() over(order by Sum(Sales)) RankCustomers
	from SalesDB.Sales.Orders
	group by CustomerID
)t where RankCustomers <= 2

--Assign unique ids to the rows of orders archive 

select row_number() over(order by OrderID) UniqueID,
*
from salesDB.Sales.OrdersArchive

--Identity duplicate rows in the table order archive 
--and reture a clean result without any duplicate

select*
from(
select
row_number() over(partition by OrderID order by CreationTime desc) rn,
*
from SalesDB.Sales.OrdersArchive
)t where rn = 1

--NTILE

select
OrderID,
Sales,
ntile(1) over(order by Sales desc) OneBucket,
ntile(2) over(order by Sales desc) TwoBucket,
ntile(3) over(order by Sales desc) ThreeBucket,
ntile(4) over(order by Sales desc) FourBucket
from SalesDB.Sales.Orders

--Segement all orders into 3 categories high,medium and low sales.

select*,
case
	when Categories = 1 then 'High'
	when Categories = 2 then 'Medium'
	when Categories = 3 then 'Low'
end SalesStatus
from(
select OrderID,Sales,
ntile(3) over(order by Sales desc) Categories
from SalesDB.Sales.Orders
)t

--In order to export the data, divide the orders into two groups

select* 
from (
select*,
ntile(2) over(order by OrderID ) as Cellgroup
from SalesDB.Sales.Orders
)t where Cellgroup = 1

--Percentage Window Functions
--Find the products that fall within the highest 40% of the prices.

select*,
concat(DistRank * 100, '%') DistRankPerc
from(
select
Product,
Price,
cume_dist() over(order by Price desc) DistRank,
percent_rank() over(order by Price desc) PerRank
from SalesDB.Sales.Products
)t where DistRank <= 0.4

--Value Functions

--Analyze the month-over-month(MoM) Performance by finding the percentage
--change in sales between the current and prevoius month.

select*,
MonthSales - PreviousMonth as MoM_Change,
Round(cast((MonthSales - PreviousMonth)as float) / PreviousMonth * 100, 1) MoM_Per
from(
select
month(OrderDate) OrderMonth,
sum(Sales)  MonthSales,
lag(sum(Sales)) over(order by month(OrderDate)) PreviousMonth,
lead(sum(Sales)) over(order by month(OrderDate)) NextMonth
from SalesDB.Sales.Orders
group by month(OrderDate)
)t 

--Analyze customer loyalty by ranking customers
--Based on the average numbers of days between orders

select
CustomerID,
avg(DaysUntilNextOrder) AvgDays,
rank() over(order by coalesce(avg(DaysUntilNextOrder),9999999)) RankAvg
from ( 
	select
	OrderID,
	CustomerID,
	OrderDate,
	lead(OrderDate) over(partition by CustomerID order by OrderDate) NextDate,
	datediff(day,OrderDate,lead(OrderDate) 
	over(partition by CustomerID order by OrderDate)) DaysUntilNextOrder
	from SalesDB.Sales.Orders
)t
group by CustomerID

--First_value and Last_value
--Find the lowest and highest sales for each product
--Find the difference in sales between the current and the lowest sales

select
OrderID,
ProductID,
Sales,
first_value(Sales) over(partition by ProductID order by Sales) LowestSales,
last_value(Sales) over(partition by ProductID order by Sales 
rows between current row and unbounded following) HighestSales,
first_value(Sales) over(partition by ProductID order by Sales desc) HighestSales2,
Sales - first_value(Sales) over(partition by ProductID order by Sales) as SalesDifference
from SalesDB.Sales.Orders