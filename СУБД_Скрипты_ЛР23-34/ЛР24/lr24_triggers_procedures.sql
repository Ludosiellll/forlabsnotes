-- ЛР 24. Триггеры, функция и хранимые процедуры (база ComponentShop)
USE ComponentShop;
GO

-- Триггер 1: после добавления покупателя выводит сообщение
CREATE OR ALTER TRIGGER tr_Customer_Insert ON Customer
AFTER INSERT
AS
BEGIN
    PRINT N'Покупатель добавлен!';
END;
GO

-- Триггер 2: проверка данных продажи.
-- inserted — новые строки; THROW выдает ошибку и отменяет вставку
CREATE OR ALTER TRIGGER tr_Sale_Check ON Sale
AFTER INSERT, UPDATE
AS
BEGIN
    IF EXISTS (SELECT 1 FROM inserted
               WHERE Quantity NOT BETWEEN 1 AND 10)
        THROW 50003, N'Количество в чеке должно быть от 1 до 10.', 1;
END;
GO

-- Функция: сумма чека по его номеру
CREATE OR ALTER FUNCTION dbo.fn_ReceiptTotal (@ReceiptNumber int)
RETURNS decimal(10,2)
AS
BEGIN
    RETURN (SELECT COALESCE(SUM(s.Quantity * k.Price), 0)
            FROM Sale AS s
            JOIN Component AS k ON k.ComponentCode = s.ComponentCode
            WHERE s.ReceiptNumber = @ReceiptNumber);
END;
GO

-- Процедура выборки: что купили по чеку и сумма чека
CREATE OR ALTER PROCEDURE dbo.usp_SelectReceipt
    @ReceiptNumber int
AS
BEGIN
    SELECT k.ComponentName, s.Quantity, k.Price
    FROM Sale AS s
    JOIN Component AS k ON k.ComponentCode = s.ComponentCode
    WHERE s.ReceiptNumber = @ReceiptNumber;
    SELECT dbo.fn_ReceiptTotal(@ReceiptNumber) AS [Сумма чека];
END;
GO

-- Процедура обновления: изменить цены производителя на процент
CREATE OR ALTER PROCEDURE dbo.usp_ChangePrice
    @Manufacturer nvarchar(100),
    @Percent decimal(5,2)
AS
BEGIN
    UPDATE Component
    SET Price = Price * (100 + @Percent) / 100
    WHERE Manufacturer = @Manufacturer;
END;
GO

-- Процедура удаления: убрать строку из чека
CREATE OR ALTER PROCEDURE dbo.usp_DeleteSaleLine
    @ReceiptNumber int,
    @ComponentCode int
AS
BEGIN
    DELETE FROM Sale
    WHERE ReceiptNumber = @ReceiptNumber AND ComponentCode = @ComponentCode;
END;
GO

-- Проверка. BEGIN TRANSACTION ... ROLLBACK отменяет изменения,
-- чтобы данные базы остались прежними
BEGIN TRANSACTION;
EXEC dbo.usp_SelectReceipt @ReceiptNumber = 3;
EXEC dbo.usp_ChangePrice @Manufacturer = N'Samsung', @Percent = 10;
EXEC dbo.usp_DeleteSaleLine @ReceiptNumber = 3, @ComponentCode = 3;
EXEC dbo.usp_SelectReceipt @ReceiptNumber = 3;
ROLLBACK TRANSACTION;
GO

-- Проверка триггера 2: количество 15 — будет ошибка 50003
BEGIN TRY
    INSERT INTO Sale (ReceiptNumber, ComponentCode, SaleDate, Quantity)
    VALUES (5, 2, '20231110', 15);
END TRY
BEGIN CATCH
    PRINT ERROR_MESSAGE();
END CATCH;
GO
