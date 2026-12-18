// ЛР 32. Индекс по полю name (консоль mongosh)
use component_shop_db

// 1. План запроса без индекса: stage COLLSCAN,
//    totalDocsExamined = все документы коллекции
db.components.find({ "name": "SSD-накопитель 512 ГБ" })
  .explain("executionStats").executionStats

// 2. Одиночный индекс по полю name (1 – по возрастанию)
db.components.createIndex({ "name": 1 })
db.components.getIndexes()      // _id_ и name_1

// 3. Тот же запрос: stage IXSCAN по индексу name_1,
//    totalKeysExamined = 1, totalDocsExamined = 1
db.components.find({ "name": "SSD-накопитель 512 ГБ" })
  .explain("executionStats").executionStats
