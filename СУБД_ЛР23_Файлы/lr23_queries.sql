-- Лабораторная работа №23. Манипулирование данными
-- База ComponentShop из ЛР №22
-- Выполнение в SSMS: New Query и F5, пакеты разделены GO

USE ComponentShop;
GO

-- Задание 1. Добавление, изменение и удаление данных
-- Добавление: комплектующее, покупатель и его чек
DECLARE @Component int, @Receipt int;

INSERT INTO Component (ComponentName, Manufacturer,
    ManufactureDate, WarrantyMonths, Price)
VALUES (N'Блок питания 650 Вт', N'Chieftec',
        '20230812', 24, 135.00);
SET @Component = SCOPE_IDENTITY();

INSERT INTO Customer (CustomerName, Address)
VALUES (N'Новиков Павел Андреевич',
        N'г. Бобруйск, ул. Пушкина, 3');
SET @Receipt = SCOPE_IDENTITY();

INSERT INTO Sale
    (ReceiptNumber, ComponentCode, SaleDate, Quantity)
VALUES (@Receipt, @Component, '20231110', 1),
       (@Receipt, 3, '20231110', 2);

-- Изменение: новая цена и гарантия блока питания
UPDATE Component
SET Price = 129.00, WarrantyMonths = 36
WHERE ComponentCode = @Component;

-- Изменение: скидка 5 % на видеокарты
UPDATE Component
SET Price = Price * 0.95
WHERE ComponentName LIKE N'Видеокарта%';

-- Удаление: покупатель отказался от оперативной памяти
DELETE FROM Sale
WHERE ReceiptNumber = @Receipt AND ComponentCode = 3;

-- Проверка: измененные комплектующие и новый чек
SELECT ComponentCode, ComponentName, WarrantyMonths, Price
FROM Component
WHERE ComponentCode = @Component
   OR ComponentName LIKE N'Видеокарта%';

SELECT ReceiptNumber, ComponentCode, SaleDate, Quantity
FROM Sale
WHERE ReceiptNumber = @Receipt;
GO

-- Задание 2. Запросы на выборку данных
-- 1) Операторы сравнения: комплектующие дороже 200
SELECT ComponentName, Price
FROM Component
WHERE Price > 200
ORDER BY Price DESC;

-- 2) Логические операторы AND, OR и NOT
SELECT ComponentName, WarrantyMonths, Price
FROM Component
WHERE WarrantyMonths = 36 AND Price < 150;

SELECT ReceiptNumber, ComponentCode, SaleDate, Quantity
FROM Sale
WHERE Quantity >= 2 OR SaleDate > '20231106';

SELECT ComponentName, Price
FROM Component
WHERE NOT Price > 200;

-- 3) Комбинация логических операторов
SELECT ComponentName, Manufacturer, WarrantyMonths, Price
FROM Component
WHERE (Price < 130 OR WarrantyMonths > 36)
  AND NOT Manufacturer = N'Samsung';

-- 4) Выражения над столбцами: скидка 10 % и конец гарантии
SELECT ComponentName, Price,
       CAST(Price * 0.9 AS decimal(10,2))
           AS [Цена со скидкой],
       DATEADD(MONTH, WarrantyMonths, ManufactureDate)
           AS [Гарантия до]
FROM Component;
GO

-- 5) Принадлежность множеству
SELECT ComponentName, Manufacturer
FROM Component
WHERE Manufacturer IN (N'Intel', N'ASUS', N'Gigabyte');

-- 6) Принадлежность диапазону значений
SELECT ReceiptNumber, ComponentCode, SaleDate, Quantity
FROM Sale
WHERE SaleDate BETWEEN '20231103' AND '20231107';

-- 7) Соответствие шаблону
SELECT ComponentName, Price
FROM Component
WHERE ComponentName LIKE N'%ГБ';

-- 8) Неопределенное значение
SELECT ReceiptNumber, CustomerName
FROM Customer
WHERE Address IS NULL;
GO

-- Задание 3. Группировка и многотабличный запрос
-- Группировка комплектующих по гарантийному сроку
SELECT WarrantyMonths AS [Гарантия, мес.],
       COUNT(*)       AS [Позиций],
       MIN(Price)     AS [Мин. цена],
       MAX(Price)     AS [Макс. цена],
       CAST(AVG(Price) AS decimal(10,2)) AS [Средняя цена]
FROM Component
GROUP BY WarrantyMonths
ORDER BY COUNT(*) DESC;
GO

-- Сумма покупок каждого покупателя (от 200 и выше)
SELECT c.CustomerName  AS [Покупатель],
       COUNT(*)        AS [Позиций],
       SUM(s.Quantity) AS [Штук],
       CAST(SUM(s.Quantity * k.Price) AS decimal(10,2))
                       AS [Сумма]
FROM Customer AS c
JOIN Sale      AS s ON s.ReceiptNumber = c.ReceiptNumber
JOIN Component AS k ON k.ComponentCode = s.ComponentCode
GROUP BY c.ReceiptNumber, c.CustomerName
HAVING SUM(s.Quantity * k.Price) >= 200
ORDER BY [Сумма] DESC;
GO
