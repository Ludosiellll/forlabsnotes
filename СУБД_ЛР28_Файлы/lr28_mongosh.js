// ЛР 28, задание 1, часть Б (база demo_store_db)
show dbs
use demo_store_db
db.products.insertOne({
  "name": "Тестовый товар", "status": "active" })
show dbs

// ЛР 28, задание 2 (база component_shop_db)
use component_shop_db
db.createCollection("components")
db.components.insertOne({
  "name": "Процессор Core i5-12400F",
  "manufacturer": "Intel", "price": 245,
  "warranty_months": 36 })
show dbs
