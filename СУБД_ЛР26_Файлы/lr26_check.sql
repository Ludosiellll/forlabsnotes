-- Задание 4. Проверка под именем входа Labyntsev_Login
SELECT CAST(SUSER_SNAME() AS nvarchar(16)) AS [Имя входа],
       CAST(USER_NAME() AS nvarchar(15)) AS [Пользователь],
       CAST(DB_NAME() AS nvarchar(13)) AS [База];
GO

-- Чтение комплектующих разрешено ролью db_datareader
SELECT ComponentCode AS [Код],
       CAST(ComponentName AS nvarchar(29)) AS [Комплектующее],
       Price AS [Цена]
FROM Component;
GO

-- Чтение продаж запрещено командой DENY
SELECT * FROM Sale;
GO

-- Изменение цены разрешено командой GRANT UPDATE
UPDATE Component SET Price = 135.00
WHERE ComponentCode = 6;
SELECT CAST(ComponentName AS nvarchar(19)) AS [Комплектующее],
       Price AS [Цена]
FROM Component WHERE ComponentCode = 6;
GO

-- Изменения в таблице покупателей не разрешены
UPDATE Customer SET Address = N'г. Бобруйск'
WHERE ReceiptNumber = 3;
GO
