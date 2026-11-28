--Trigger

/*create table Sales.EmployeesLogs(
	LogID int identity(1,1) primary key,
	EmployeesID int,
	LogMessage varchar(255),
	LogDate date
)*/


create trigger trg_AfterInsertEmployee on Sales.Employees
after insert
as
begin
	insert into EmployeesLogs (EmployeesID, LogMessage, LogDate)
	select
		EmployeeID,
		'New Employee Added =' + cast(EmployeeID as varchar),
		getdate()
	from inserted
end

select* from Sales.EmployeesLogs

insert into Sales.Employees
values
(7, 'Maria', 'Doe', 'HR', '1988-12-01', 'F', 80000, 3)