using System;
using System.Text;
using MongoDB.Bson;
using MongoDB.Driver;

class Program
{
    static void Main(string[] args)
    {
        Console.OutputEncoding = Encoding.UTF8;

        // 1. Подключение к локальному серверу MongoDB
        var client =
            new MongoClient("mongodb://localhost:27017");
        var database =
            client.GetDatabase("component_shop_db");
        var collection = database
            .GetCollection<BsonDocument>("components");
        Console.WriteLine(
            "Успешное подключение к MongoDB!\n");

        // --- ОПЕРАЦИЯ 1: ДОБАВЛЕНИЕ ДАННЫХ ---
        var cooler = new BsonDocument
        {
            { "name", "Кулер DeepCool AK400" },
            { "manufacturer", "DeepCool" },
            { "price", 89 },
            { "in_stock", true },
            { "status", "new" }
        };
        collection.InsertOne(cooler);
        Console.WriteLine(
            "1. Добавлен документ: Кулер DeepCool AK400.");

        // --- ОПЕРАЦИЯ 2: ПОИСК ДАННЫХ ---
        Console.WriteLine(
            "\n2. Комплектующие с ценой больше 200 руб.:");
        var filter =
            Builders<BsonDocument>.Filter.Gt("price", 200);
        var found = collection.Find(filter).ToList();
        foreach (var doc in found)
        {
            Console.WriteLine(
                $"- {doc["name"]}: {doc["price"]} руб.");
        }

        // --- ОПЕРАЦИЯ 3: УДАЛЕНИЕ ДАННЫХ ---
        var deleteFilter = Builders<BsonDocument>
            .Filter.Eq("status", "new");
        var result = collection.DeleteMany(deleteFilter);
        Console.WriteLine(
            $"\n3. Удалено документов со статусом 'new': " +
            $"{result.DeletedCount}");

        Console.ReadKey();
    }
}
