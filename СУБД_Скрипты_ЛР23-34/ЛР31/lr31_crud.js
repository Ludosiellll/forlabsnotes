// ЛР 31. CRUD-операции (консоль mongosh)
use component_shop_db

// 1. Поиск по точному совпадению текстового поля
db.components.find({ "name": "SSD-накопитель 512 ГБ" })

// 2. Поиск по числу: цена больше 90 ($gt) и меньше 120 ($lt)
db.components.find({ "price": { $gt: 90, $lt: 120 } })

// 3. Изменение одного поля: $set меняет только price
db.components.updateOne(
  { "name": "SSD-накопитель 512 ГБ" },     // какой документ
  { $set: { "price": 105 } }                // что изменить
)
db.components.find({ "name": "SSD-накопитель 512 ГБ" })

// 4. Удаление тестовой записи
db.components.insertOne({ "name": "Тестовая запись", "price": 0 })
db.components.deleteOne({ "name": "Тестовая запись" })
db.components.countDocuments({ "name": "Тестовая запись" })   // 0 — удалена
