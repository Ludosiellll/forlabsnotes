-- Лабораторная работа №21. Проверка установленного сервера
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE master;
GO

-- Сведения об установленном сервере
SELECT @@SERVICENAME AS [Экземпляр],
       SERVERPROPERTY('Edition') AS [Выпуск];

-- Системные базы данных
SELECT name AS [База данных],
       state_desc AS [Состояние],
       recovery_model_desc AS [Модель восстановления]
FROM sys.databases
WHERE database_id <= 4
ORDER BY database_id;
GO
