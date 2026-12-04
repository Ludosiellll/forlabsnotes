-- Лабораторная работа №25. Задание 1
-- Резервная копия базы ComponentShop и восстановление
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE master;
GO

-- Задание 1. Резервное копирование и восстановление
-- Полная копия (файл попадает в папку Backup сервера)
BACKUP DATABASE ComponentShop
TO DISK = N'ComponentShop.bak'
WITH INIT, CHECKSUM,
     NAME = N'ComponentShop, полная копия';

-- Проверка файла копии
RESTORE VERIFYONLY
FROM DISK = N'ComponentShop.bak' WITH CHECKSUM;
GO

-- Восстановление копии как базы ComponentShop_Copy
DECLARE @Path nvarchar(260) =
    CAST(SERVERPROPERTY('InstanceDefaultDataPath')
         AS nvarchar(260));
DECLARE @Mdf nvarchar(260) =
    @Path + N'ComponentShop_Copy.mdf';
DECLARE @Ldf nvarchar(260) =
    @Path + N'ComponentShop_Copy_log.ldf';

RESTORE DATABASE ComponentShop_Copy
FROM DISK = N'ComponentShop.bak'
WITH MOVE N'ComponentShop' TO @Mdf,
     MOVE N'ComponentShop_log' TO @Ldf,
     RECOVERY;
GO

-- Проверка восстановленной базы
SELECT name AS [База данных], state_desc AS [Состояние]
FROM sys.databases
WHERE name LIKE N'ComponentShop%';

USE ComponentShop_Copy;
SELECT (SELECT COUNT(*) FROM Component) AS [Комплектующих],
       (SELECT COUNT(*) FROM Customer)  AS [Покупателей],
       (SELECT COUNT(*) FROM Sale)      AS [Строк в чеках],
       dbo.fn_ReceiptTotal(1)           AS [Сумма чека 1];
GO
