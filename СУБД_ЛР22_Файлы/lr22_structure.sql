-- Лабораторная работа №22. Структура таблиц базы ComponentShop
-- Выполнять после component_shop.sql
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE ComponentShop;
GO

-- Структура таблиц базы ComponentShop
SELECT CAST(TABLE_NAME AS nvarchar(9)) AS [Таблица],
       CAST(COLUMN_NAME AS nvarchar(15)) AS [Поле],
       CAST(DATA_TYPE AS nvarchar(8)) AS [Тип],
       CHARACTER_MAXIMUM_LENGTH AS [Длина],
       IS_NULLABLE AS [NULL],
       COLUMNPROPERTY(OBJECT_ID(TABLE_NAME), COLUMN_NAME,
                      'IsIdentity') AS [Счетчик]
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO
