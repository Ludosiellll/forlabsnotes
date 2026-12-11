-- ЛР 23. Манипулирование данными (база ComponentShop)
USE ComponentShop;
GO

-- 1. Добавление (INSERT): новое комплектующее
INSERT INTO Component (ComponentName, Manufacturer,
    ManufactureDate, WarrantyMonths, Price)
VALUES (N'Блок питания 650 Вт', N'Chieftec', '20230812', 24, 135.00);

-- 2. Изменение (UPDATE): новая цена и гарантия
UPDATE Component
SET Price = 129.00, WarrantyMonths = 36
WHERE ComponentName = N'Блок питания 650 Вт';

-- 3. Изменение по условию: скидка 5 % на все видеокарты
UPDATE Component
SET Price = Price * 0.95
WHERE ComponentName LIKE N'Видеокарта%';

-- 4. Удаление (DELETE): добавим тестового покупателя и удалим его
INSERT INTO Customer (CustomerName, Address)
VALUES (N'Тестовый покупатель', NULL);

DELETE FROM Customer
WHERE CustomerName = N'Тестовый покупатель';
GO

-- Выборка с условиями (SELECT ... WHERE)
-- сравнение: дороже 200
SELECT ComponentName, Price FROM Component
WHERE Price > 200;

-- логические операторы AND / OR / NOT
SELECT ComponentName, WarrantyMonths, Price FROM Component
WHERE WarrantyMonths = 36 AND Price < 150;

-- множество значений (IN)
SELECT ComponentName, Manufacturer FROM Component
WHERE Manufacturer IN (N'Intel', N'ASUS', N'Gigabyte');

-- диапазон (BETWEEN)
SELECT ReceiptNumber, SaleDate, Quantity FROM Sale
WHERE SaleDate BETWEEN '20231103' AND '20231107';

-- шаблон (LIKE): название заканчивается на «ГБ»
SELECT ComponentName FROM Component
WHERE ComponentName LIKE N'%ГБ';

-- пустое значение (IS NULL): покупатели без адреса
SELECT CustomerName FROM Customer
WHERE Address IS NULL;

-- группировка (GROUP BY): сколько позиций с каждой гарантией
SELECT WarrantyMonths, COUNT(*) AS [Позиций], AVG(Price) AS [Средняя цена]
FROM Component
GROUP BY WarrantyMonths;

-- несколько таблиц (JOIN): сумма покупок каждого покупателя
SELECT c.CustomerName, SUM(s.Quantity * k.Price) AS [Сумма]
FROM Customer AS c
JOIN Sale      AS s ON s.ReceiptNumber = c.ReceiptNumber
JOIN Component AS k ON k.ComponentCode = s.ComponentCode
GROUP BY c.CustomerName;
GO
