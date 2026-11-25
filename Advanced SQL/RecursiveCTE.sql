--Show the employee hierarchy by displaying each employee's level within the organization

with CTE_Hierarchy as
(
select
	EmployeeID,
	FirstName,
	ManagerID,
	1 as Level
from SalesDB.Sales.Employees
where ManagerID is null
union all
--Recursive Query
select
e.EmployeeID,
e.FirstName,
e.ManagerID,
Level + 1
from SalesDB.Sales.Employees e
inner join CTE_Hierarchy ch
on e.ManagerID = ch.EmployeeID

)

select* from CTE_Hierarchy