// ЛР 30. Связи между коллекциями
// В работе документы вводились в Compass (Insert Document, режим JSON),
// _id главного документа копировался вручную. Здесь то же командами mongosh.

// Задание 1: ручная ссылка отдел -> сотрудник
use demo_store_db
db.departments.insertOne({ "dept_name": "Отдел разработки ИТ", "room": "Кабинет 404" })
db.departments.find()             // смотрим _id отдела и копируем его

db.staff.insertOne({
  "fio": "Петров Алексей Сергеевич",
  "position": "Программист MySQL",
  "salary": 95000,
  "department_id": ObjectId("6b1ba2bf591f477ee75a2b36")  // _id отдела
})
// Проверка в Compass: staff -> Schema -> Analyze: department_id имеет тип ObjectId

// Задание 2, связь внедрением (Embedded): объект внутри документа
use component_shop_db
db.components.insertOne({
  "name": "Процессор Ryzen 5 5600",
  "price": 260,
  "in_stock": true,
  "manufacturer": { "name": "AMD", "country": "США", "website": "amd.com" }
})

// Задание 2, связь по ссылке (References): покупатель -> продажа
db.customers.insertOne({
  "fio": "Иванов Алексей Петрович",
  "address": "г. Бобруйск, ул. Советская, 15",
  "phone": "+375 29 123-45-67"
})
db.customers.find()               // копируем _id покупателя

db.sales.insertOne({
  "receipt_number": 1,
  "sale_date": "2023-11-02",
  "component": "Процессор Core i5-12400F",
  "quantity": 1,
  "customer_id": ObjectId("6b1ba3b2591f477ee75a2b41")    // _id покупателя
})
// Проверка в Compass: sales -> Schema -> Analyze: customer_id имеет тип ObjectId
