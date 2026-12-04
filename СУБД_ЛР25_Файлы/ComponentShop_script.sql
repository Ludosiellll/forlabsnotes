-- Скрипт структуры и данных базы ComponentShop
-- Создает базу ComponentShop_Script: таблицы с ключами,
-- данные, функцию, процедуры и триггеры

USE master;
GO
CREATE DATABASE ComponentShop_Script;
GO
USE ComponentShop_Script;
GO

-- Комплектующие
CREATE TABLE Component (
    ComponentCode   int IDENTITY(1,1) NOT NULL,
    ComponentName   nvarchar(100)     NOT NULL,
    Manufacturer    nvarchar(100)     NOT NULL,
    ManufactureDate date              NOT NULL,
    WarrantyMonths  int               NOT NULL,
    Price           decimal(10,2)     NOT NULL,
    CONSTRAINT PK_Component PRIMARY KEY (ComponentCode)
);
GO

-- Покупатели (номер чека определяет покупателя)
CREATE TABLE Customer (
    ReceiptNumber int IDENTITY(1,1) NOT NULL,
    CustomerName  nvarchar(150)     NOT NULL,
    Address       nvarchar(200)     NULL,
    CONSTRAINT PK_Customer PRIMARY KEY (ReceiptNumber)
);
GO

-- Продажа: связь "многие-ко-многим", ключ составной
CREATE TABLE Sale (
    ReceiptNumber int  NOT NULL,
    ComponentCode int  NOT NULL,
    SaleDate      date NOT NULL,
    Quantity      int  NOT NULL,
    CONSTRAINT PK_Sale
        PRIMARY KEY (ReceiptNumber, ComponentCode),
    CONSTRAINT FK_Sale_Customer
        FOREIGN KEY (ReceiptNumber)
        REFERENCES Customer (ReceiptNumber),
    CONSTRAINT FK_Sale_Component
        FOREIGN KEY (ComponentCode)
        REFERENCES Component (ComponentCode)
);
GO

-- Данные
SET IDENTITY_INSERT Component ON;
INSERT INTO Component
    (ComponentCode, ComponentName, Manufacturer,
     ManufactureDate, WarrantyMonths, Price)
VALUES
(1, N'Процессор Core i5-12400F',
 N'Intel', '20230210', 36, 245.00),
(2, N'Видеокарта GeForce RTX 3060',
 N'Gigabyte', '20230415', 36, 684.00),
(3, N'Оперативная память DDR4 16 ГБ',
 N'Kingston', '20230601', 60, 95.00),
(4, N'SSD-накопитель 512 ГБ',
 N'Samsung', '20230305', 36, 110.00),
(5, N'Материнская плата B550',
 N'ASUS', '20230120', 36, 210.00),
(6, N'Блок питания 650 Вт',
 N'Chieftec', '20230812', 36, 129.00);
SET IDENTITY_INSERT Component OFF;

SET IDENTITY_INSERT Customer ON;
INSERT INTO Customer
    (ReceiptNumber, CustomerName, Address)
VALUES
(1, N'Иванов Алексей Петрович',
 N'г. Бобруйск, ул. Советская, 15'),
(2, N'Петрова Мария Сергеевна',
 N'г. Бобруйск, ул. Минская, 42'),
(3, N'Сидоров Дмитрий Иванович', NULL),
(4, N'Козлова Анна Викторовна',
 N'г. Бобруйск, ул. Ленина, 8'),
(5, N'Новиков Павел Андреевич',
 N'г. Бобруйск, ул. Пушкина, 3');
SET IDENTITY_INSERT Customer OFF;

INSERT INTO Sale
    (ReceiptNumber, ComponentCode, SaleDate, Quantity)
VALUES
(1, 1, '20231102', 1),
(1, 5, '20231102', 1),
(2, 2, '20231103', 1),
(3, 3, '20231105', 2),
(3, 4, '20231105', 1),
(4, 4, '20231107', 2),
(5, 6, '20231110', 1);
GO

-- Функция, процедуры и триггеры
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
