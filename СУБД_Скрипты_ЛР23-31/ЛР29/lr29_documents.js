// ЛР 29. Создание документов
// В работе документы вводились в Compass (Add Data -> Insert Document,
// режимы Form и JSON). Здесь те же документы командами mongosh.

use demo_store_db

// простой документ (в Compass — режим Form: brand String, price Int32)
db.cars.insertOne({ "brand": "Toyota", "price": 3500000 })

// сложный документ: массив [ ] и вложенный объект { }
db.cars.insertOne({
  "brand": "BMW",
  "model": "X5",
  "price": 9500000,
  "available": true,
  "equipment": ["Comfort", "Luxury", "M-Sport"],      // массив
  "specs": { "engine_volume": 3.0, "hp": 340, "fuel_type": "Дизель" } // вложенный объект
})

// Свой вариант: коллекция components
use component_shop_db

// три простых документа: строка (String), число (Number), логическое (Boolean)
db.components.insertOne({ "name": "Видеокарта GeForce RTX 3060", "price": 684, "in_stock": true })
db.components.insertOne({ "name": "Оперативная память DDR4 16 ГБ", "price": 95, "in_stock": true })
db.components.insertOne({ "name": "SSD-накопитель 512 ГБ", "price": 110, "in_stock": false })

// два сложных документа с массивом и вложенным объектом
db.components.insertOne({
  "name": "Материнская плата B550",
  "manufacturer": "ASUS",
  "price": 210,
  "in_stock": true,
  "ports": ["USB 3.2", "HDMI", "DisplayPort", "M.2"],
  "specs": { "socket": "AM4", "form_factor": "ATX", "ram_slots": 4 }
})
db.components.insertOne({
  "name": "Блок питания 650 Вт",
  "manufacturer": "Chieftec",
  "price": 129,
  "in_stock": true,
  "connectors": ["24-pin ATX", "8-pin CPU", "PCIe 6+2", "SATA"],
  "dimensions": { "width_mm": 150, "height_mm": 86, "depth_mm": 140 }
})

db.components.find()              // все документы коллекции
