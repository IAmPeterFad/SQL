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