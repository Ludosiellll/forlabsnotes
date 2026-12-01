-- Лабораторная работа №22. База данных ComponentShop
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

CREATE DATABASE ComponentShop;
GO

USE ComponentShop;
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

-- Данные (номера в Component и Customer присваиваются сами)
INSERT INTO Component (ComponentName, Manufacturer,
    ManufactureDate, WarrantyMonths, Price) VALUES
(N'Процессор Core i5-12400F',
 N'Intel', '20230210', 36, 245.00),
(N'Видеокарта GeForce RTX 3060',
 N'Gigabyte', '20230415', 36, 720.00),
(N'Оперативная память DDR4 16 ГБ',
 N'Kingston', '20230601', 60, 95.00),
(N'SSD-накопитель 512 ГБ',
 N'Samsung', '20230305', 36, 110.00),
(N'Материнская плата B550',
 N'ASUS', '20230120', 36, 210.00);

INSERT INTO Customer (CustomerName, Address) VALUES
(N'Иванов Алексей Петрович',
 N'г. Бобруйск, ул. Советская, 15'),
(N'Петрова Мария Сергеевна',
 N'г. Бобруйск, ул. Минская, 42'),
(N'Сидоров Дмитрий Иванович', NULL),
(N'Козлова Анна Викторовна',
 N'г. Бобруйск, ул. Ленина, 8');

INSERT INTO Sale
    (ReceiptNumber, ComponentCode, SaleDate, Quantity) VALUES
(1, 1, '20231102', 1),
(1, 5, '20231102', 1),
(2, 2, '20231103', 1),
(3, 3, '20231105', 2),
(3, 4, '20231105', 1),
(4, 4, '20231107', 2);
GO

-- Проверка связей: чек, покупатель, комплектующее, сумма
SELECT s.ReceiptNumber      AS [Номер чека],
       c.CustomerName       AS [Покупатель],
       k.ComponentName      AS [Комплектующее],
       s.Quantity           AS [Количество],
       s.Quantity * k.Price AS [Сумма]
FROM Sale AS s
JOIN Customer  AS c ON c.ReceiptNumber = s.ReceiptNumber
JOIN Component AS k ON k.ComponentCode = s.ComponentCode
ORDER BY s.ReceiptNumber, k.ComponentName;
GO
