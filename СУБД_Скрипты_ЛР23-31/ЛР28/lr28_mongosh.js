// ЛР 28. Создание базы на сервере MongoDB (консоль mongosh)

// Задание 1: учебная база
show dbs                          // список баз на сервере
use demo_store_db                 // переключиться на базу (создастся при первой записи)
db.products.insertOne({ "name": "Тестовый товар", "status": "active" })
show dbs                          // база появилась в списке

// Задание 2: база своего варианта (магазин комплектующих)
use component_shop_db
db.createCollection("components") // создать коллекцию
db.components.insertOne({
  "name": "Процессор Core i5-12400F",
  "manufacturer": "Intel",
  "price": 245,
  "warranty_months": 36
})
show dbs                          // component_shop_db есть в списке
