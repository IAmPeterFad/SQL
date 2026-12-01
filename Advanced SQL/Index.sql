--Index

--Clustered and Non-Clustered Index

select*
into Sales.DBCustomers
from Sales.Customers

create clustered index idx_DBCustomers_CustomerID
on Sales.DBCustomers (CustomerID)

drop index idx_DBCustomers_CustomerID
on Sales.DBCustomers

select*
from Sales.DBCustomers
where LastName = 'Brown'

create nonclustered index idx_DBCustomers_LastName
on Sales.DBCustomers (LastName)

select*
from Sales.DBCustomers
where FirstName = 'Anna'

create index idx_DBCustomers_FirstName
on Sales.DBCustomers (FirstName)

select*
from Sales.DBCustomers
where Country = 'USA' and Score > 500

create index idx_DBCustomers_CountryScore 
on Sales.DBCustomers (Country,Score)

--Columnstore Index

create clustered columnstore index idx_DBCustomers_CS
on Sales.DBCustomers

drop index idx_DBCustomers_CS on Sales.DBCustomers

create nonclustered columnstore index idx_DBCustomers_CS_FirstName
on Sales.DBCustomers (FirstName)

--Unique index

select* from Sales.Products

create unique nonclustered index idx_Products_Product
on Sales.Products (Product)

insert into Sales.Products (ProductID,Product) 
values ('106', 'Caps')

--Filter Index

select* from Sales.Customers
where Country = 'USA'

create nonclustered index idx_Customers_Country
on Sales.Customers (Country)
where Country = 'USA'

--Index Management

--List all index
sp_helpindex 'Sales.DBCustomers'

--Monitoring index usage

select
	tbl.name as TableName,
	idx.name as IndexName,
	idx.type_desc as IndexType,
	idx.is_primary_key as PrimaryKey,
	idx.is_unique as isUnique,
	idx.is_disabled as IsDisabled,
	s.user_seeks as UserSeeks,
	s.user_scans as UserScans,
	s.user_lookups as UserLookups,
	coalesce(s.last_user_seek,s.last_user_scan) LastUpdate
from sys.indexes idx
join sys.tables  tbl
on idx.object_id = tbl.object_id
left join sys.dm_db_index_usage_stats s
on s.object_id = idx.object_id
and s.index_id = idx.index_id
order by tbl.name,idx.name

select* from sys.dm_db_index_usage_stats