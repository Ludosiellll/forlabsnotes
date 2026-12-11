-- ЛР 26. Проверка прав: подключиться как Labyntsev_Login
-- (Connect -> SQL Server Authentication -> Labyntsev_Login)
USE ComponentShop;
GO

-- кто подключен
SELECT SUSER_SNAME() AS [Имя входа], USER_NAME() AS [Пользователь];

-- можно: чтение комплектующих (роль db_datareader)
SELECT * FROM Component;
GO

-- нельзя: чтение продаж (DENY SELECT) -> ошибка 229
SELECT * FROM Sale;
GO

-- можно: изменение цены (GRANT UPDATE)
UPDATE Component SET Price = 135.00 WHERE ComponentCode = 6;
GO

-- нельзя: изменение покупателей (прав нет) -> ошибка 229
UPDATE Customer SET Address = N'г. Бобруйск' WHERE ReceiptNumber = 3;
GO
