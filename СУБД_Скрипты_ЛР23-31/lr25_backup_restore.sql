-- ЛР 25. Резервное копирование и восстановление базы ComponentShop
USE master;
GO

-- 1. Полная резервная копия базы в файл .bak
--    (файл попадает в папку Backup сервера)
BACKUP DATABASE ComponentShop
TO DISK = N'ComponentShop.bak'
WITH INIT, NAME = N'ComponentShop, полная копия';

-- 2. Проверка, что файл копии читается
RESTORE VERIFYONLY FROM DISK = N'ComponentShop.bak';
GO

-- 3. Восстановление копии под новым именем ComponentShop_Copy.
--    MOVE задает новые файлы базы, чтобы не затереть файлы оригинала
DECLARE @Path nvarchar(260) =
    CAST(SERVERPROPERTY('InstanceDefaultDataPath') AS nvarchar(260));
DECLARE @Mdf nvarchar(260) = @Path + N'ComponentShop_Copy.mdf';
DECLARE @Ldf nvarchar(260) = @Path + N'ComponentShop_Copy_log.ldf';

RESTORE DATABASE ComponentShop_Copy
FROM DISK = N'ComponentShop.bak'
WITH MOVE N'ComponentShop' TO @Mdf,
     MOVE N'ComponentShop_log' TO @Ldf;
GO

-- 4. Проверка: копия есть в списке баз и в ней те же данные
SELECT name, state_desc FROM sys.databases
WHERE name LIKE N'ComponentShop%';

SELECT COUNT(*) AS [Комплектующих] FROM ComponentShop_Copy.dbo.Component;
GO
