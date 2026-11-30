--Index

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