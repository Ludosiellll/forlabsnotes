use component_shop_db
// 1. Поиск по точному совпадению текстового поля
db.components.find({ "name": "SSD-накопитель 512 ГБ" })
// 2. Поиск по числовому полю с фильтром больше/меньше
db.components.find({ "price": { $gt: 90, $lt: 120 } })
// 3. Изменение цены в конкретном документе
db.components.updateOne(
  { "name": "SSD-накопитель 512 ГБ" },
  { $set: { "price": 105 } })
db.components.find({ "name": "SSD-накопитель 512 ГБ" })
// 4. Удаление тестовой записи
db.components.insertOne(
  { "name": "Тестовая запись", "price": 0 })
db.components.deleteOne({ "name": "Тестовая запись" })
db.components.countDocuments(
  { "name": "Тестовая запись" })
