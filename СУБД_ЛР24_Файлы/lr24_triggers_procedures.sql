-- Лабораторная работа №24. Триггеры, функция и процедуры
-- База ComponentShop из ЛР №22
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE ComponentShop;
GO

-- Задание 1. Триггеры по примеру 1
-- Триггер считает строки в таблицах inserted и deleted
CREATE TRIGGER tr_Sale_Count ON Sale
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Ins int = (SELECT COUNT(*) FROM inserted);
    DECLARE @Del int = (SELECT COUNT(*) FROM deleted);
    PRINT N'inserted: ' + CAST(@Ins AS nvarchar(10))
        + N', deleted: ' + CAST(@Del AS nvarchar(10));
END;
GO

-- Триггер сообщает о добавлении покупателя
CREATE TRIGGER tr_Customer_Insert ON Customer
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    PRINT N'Покупатель добавлен!';
END;
GO

-- Триггер запрещает удалять комплектующее на гарантии
CREATE TRIGGER tr_Component_Delete ON Component
AFTER DELETE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM deleted
               WHERE DATEADD(MONTH, WarrantyMonths,
                             ManufactureDate)
                     >= CAST(GETDATE() AS date))
        THROW 50001,
            N'Нельзя удалить комплектующее на гарантии.', 1;
END;
GO

-- Проверка триггеров примера 1 (изменения отменяются)
BEGIN TRANSACTION;
INSERT INTO Sale
    (ReceiptNumber, ComponentCode, SaleDate, Quantity)
VALUES (5, 1, '20231110', 1), (5, 4, '20231110', 1);
UPDATE Sale SET Quantity = Quantity + 1
WHERE ReceiptNumber = 5;
DELETE FROM Sale WHERE ReceiptNumber = 5;
INSERT INTO Customer (CustomerName, Address)
VALUES (N'Орлов Сергей Михайлович', NULL);
ROLLBACK TRANSACTION;
GO

BEGIN TRY
    BEGIN TRANSACTION;
    INSERT INTO Component (ComponentName, Manufacturer,
        ManufactureDate, WarrantyMonths, Price)
    VALUES (N'Кулер для процессора', N'DeepCool',
            '20261001', 24, 45.00);
    DELETE FROM Component
    WHERE ComponentName = N'Кулер для процессора';
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    PRINT CONCAT(N'Ошибка ', ERROR_NUMBER(), N': ',
                 ERROR_MESSAGE());
END CATCH;
GO

DROP TRIGGER tr_Sale_Count, tr_Customer_Insert;
GO

-- Триггеры по примеру 2
-- ФИО покупателя не может быть пустым
CREATE TRIGGER tr_Customer_Name ON Customer
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted
               WHERE TRIM(CustomerName) = N'')
        THROW 50002, N'Укажите ФИО покупателя.', 1;
END;
GO

-- Количество от 1 до 10, продажа не раньше изготовления
CREATE TRIGGER tr_Sale_Check ON Sale
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM inserted
               WHERE Quantity NOT BETWEEN 1 AND 10)
        THROW 50003,
            N'Количество в чеке должно быть от 1 до 10.', 1;
    IF EXISTS (SELECT 1
               FROM inserted AS i
               JOIN Component AS k
                 ON k.ComponentCode = i.ComponentCode
               WHERE i.SaleDate < k.ManufactureDate)
        THROW 50004,
            N'Дата продажи раньше даты изготовления.', 1;
END;
GO

-- Проверка триггеров примера 2
BEGIN TRY
    INSERT INTO Customer (CustomerName, Address)
    VALUES (N'   ', NULL);
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Ошибка ', ERROR_NUMBER(), N': ',
                 ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO Sale
        (ReceiptNumber, ComponentCode, SaleDate, Quantity)
    VALUES (5, 1, '20231110', 1), (5, 2, '20231110', 15);
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Ошибка ', ERROR_NUMBER(), N': ',
                 ERROR_MESSAGE());
END CATCH;

BEGIN TRY
    INSERT INTO Sale
        (ReceiptNumber, ComponentCode, SaleDate, Quantity)
    VALUES (5, 1, '20220101', 1);
END TRY
BEGIN CATCH
    PRINT CONCAT(N'Ошибка ', ERROR_NUMBER(), N': ',
                 ERROR_MESSAGE());
END CATCH;

SELECT (SELECT COUNT(*) FROM Customer) AS [Покупателей],
       (SELECT COUNT(*) FROM Sale) AS [Строк в чеках];
GO

-- Триггеры базы ComponentShop
SELECT t.name AS [Триггер],
       OBJECT_NAME(t.parent_id) AS [Таблица],
       STRING_AGG(e.type_desc, N', ')
           WITHIN GROUP (ORDER BY e.type) AS [События]
FROM sys.triggers AS t
JOIN sys.trigger_events AS e ON e.object_id = t.object_id
GROUP BY t.name, t.parent_id
ORDER BY [Таблица], [Триггер];
GO

-- Задание 2. Функция и хранимые процедуры
-- Функция: сумма чека
CREATE FUNCTION dbo.fn_ReceiptTotal (@ReceiptNumber int)
RETURNS decimal(10,2)
AS
BEGIN
    RETURN (SELECT COALESCE(SUM(s.Quantity * k.Price), 0)
            FROM Sale AS s
            JOIN Component AS k
              ON k.ComponentCode = s.ComponentCode
            WHERE s.ReceiptNumber = @ReceiptNumber);
END;
GO

-- Выборка: строки чека и его сумма
CREATE PROCEDURE dbo.usp_SelectReceipt
    @ReceiptNumber int
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.CustomerName  AS [Покупатель],
           k.ComponentName AS [Комплектующее],
           s.Quantity      AS [Количество],
           k.Price         AS [Цена]
    FROM Sale AS s
    JOIN Customer  AS c ON c.ReceiptNumber = s.ReceiptNumber
    JOIN Component AS k ON k.ComponentCode = s.ComponentCode
    WHERE s.ReceiptNumber = @ReceiptNumber;
    SELECT dbo.fn_ReceiptTotal(@ReceiptNumber)
        AS [Сумма чека];
END;
GO

-- Обновление: цены производителя на заданный процент
CREATE PROCEDURE dbo.usp_ChangePrice
    @Manufacturer nvarchar(100),
    @Percent decimal(5,2)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Component
    SET Price = Price * (100 + @Percent) / 100
    WHERE Manufacturer = @Manufacturer;
    IF @@ROWCOUNT = 0
        THROW 50005,
            N'Комплектующих этого производителя нет.', 1;
END;
GO

-- Удаление: строка чека
CREATE PROCEDURE dbo.usp_DeleteSaleLine
    @ReceiptNumber int,
    @ComponentCode int
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Sale
    WHERE ReceiptNumber = @ReceiptNumber
      AND ComponentCode = @ComponentCode;
    IF @@ROWCOUNT = 0
        THROW 50006, N'Такой строки в чеке нет.', 1;
END;
GO

-- Проверка процедур (изменения отменяются)
BEGIN TRANSACTION;
EXEC dbo.usp_SelectReceipt @ReceiptNumber = 3;
EXEC dbo.usp_ChangePrice
     @Manufacturer = N'Samsung', @Percent = 10;
EXEC dbo.usp_DeleteSaleLine
     @ReceiptNumber = 3, @ComponentCode = 3;
EXEC dbo.usp_SelectReceipt @ReceiptNumber = 3;
ROLLBACK TRANSACTION;
GO

-- Функция и хранимые процедуры базы ComponentShop
SELECT o.name AS [Объект],
       o.type_desc AS [Тип],
       STRING_AGG(p.name, N', ')
           WITHIN GROUP (ORDER BY p.parameter_id) AS [Параметры]
FROM sys.objects AS o
LEFT JOIN sys.parameters AS p
       ON p.object_id = o.object_id
      AND p.parameter_id > 0
WHERE o.type IN ('FN', 'P')
GROUP BY o.name, o.type_desc
ORDER BY o.type_desc, o.name;
GO
