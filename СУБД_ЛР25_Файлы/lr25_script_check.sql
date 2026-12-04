-- Лабораторная работа №25. Задание 2
-- Выполнять после ComponentShop_script.sql
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE master;
GO

-- Задание 2. Проверка базы, созданной скриптом
USE ComponentShop_Script;

-- Число строк в новой базе
SELECT (SELECT COUNT(*) FROM Component) AS [Комплектующих],
       (SELECT COUNT(*) FROM Customer) AS [Покупателей],
       (SELECT COUNT(*) FROM Sale) AS [Строк в чеках];

-- Строки, которых нет в исходной базе ComponentShop
SELECT N'Component' AS [Таблица], COUNT(*) AS [Различий]
FROM (SELECT * FROM Component
      EXCEPT SELECT * FROM ComponentShop.dbo.Component) AS d
UNION ALL
SELECT N'Customer', COUNT(*)
FROM (SELECT * FROM Customer
      EXCEPT SELECT * FROM ComponentShop.dbo.Customer) AS d
UNION ALL
SELECT N'Sale', COUNT(*)
FROM (SELECT * FROM Sale
      EXCEPT SELECT * FROM ComponentShop.dbo.Sale) AS d;

-- Таблицы и программные объекты новой базы
SELECT name AS [Объект], type_desc AS [Тип]
FROM sys.objects
WHERE type IN ('U', 'FN', 'P', 'TR')
ORDER BY type, name;
GO
