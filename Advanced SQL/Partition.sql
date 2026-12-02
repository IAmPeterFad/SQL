-- Step 1: Create a Partition Function

create partition function PartitionByYear (date)
as range left for values ('2023-12-31', '2024-12-31', '2025-12-31')

select* from sys.partition_functions

-- Step 2: Create Filegroups

alter database SalesDB add filegroup FG_2023;
alter database SalesDB add filegroup FG_2024;
alter database SalesDB add filegroup FG_2025;
alter database SalesDB add filegroup FG_2026;

alter database SalesDB remove filegroup FG_2023;

select* from sys.filegroups
where type = 'FG'

-- Step 3: Add .ndf Files to each Filegroup

alter database SalesDB add file
(
	name = P_2023, --Logical name
	filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2023.ndf'
) to filegroup FG_2023;

alter database SalesDB add file
(
	name = P_2024, --Logical name
	filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2024.ndf'
) to filegroup FG_2024;

alter database SalesDB add file
(
	name = P_2025, --Logical name
	filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2025.ndf'
) to filegroup FG_2025;

alter database SalesDB add file
(
	name = P_2026, --Logical name
	filename = 'C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\DATA\P_2026.ndf'
) to filegroup FG_2026;

-- Step 4: Create Partition Scheme

create partition scheme SchemePartitionByYear
as partition PartitionByYear
to (FG_2023, FG_2024, FG_2025, FG_2026)
