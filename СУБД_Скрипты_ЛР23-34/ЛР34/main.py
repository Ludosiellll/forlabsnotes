import sys
from pymongo import MongoClient

# 1. Подключение к серверу и базе данных магазина
try:
    client = MongoClient("mongodb://localhost:27017")
    db = client["component_shop_db"]
    collection = db["components"]
    print("Успешное подключение к серверу MongoDB!")
except Exception as e:
    print("Ошибка подключения:", e)
    sys.exit()


def show_menu():
    print("\n=== МАГАЗИН КОМПЛЕКТУЮЩИХ ===")
    print("1. Показать все комплектующие")
    print("2. Добавить комплектующее")
    print("3. Изменить цену комплектующего")
    print("4. Выход из программы")


while True:
    show_menu()
    choice = input("\nВыберите действие (1-4): ")

    if choice == "1":
        # ПОИСК И ВЫВОД ВСЕХ ДОКУМЕНТОВ
        print("\n--- Комплектующие в коллекции: ---")
        for doc in collection.find():
            print(f"{doc.get('name')} | "
                  f"Цена: {doc.get('price')} руб.")

    elif choice == "2":
        # ДОБАВЛЕНИЕ ДОКУМЕНТА
        name = input("Название комплектующего: ")
        maker = input("Производитель: ")
        price = int(input("Цена (число): "))
        new_doc = {"name": name, "manufacturer": maker,
                   "price": price, "in_stock": True}
        collection.insert_one(new_doc)
        print("Успешно! Документ добавлен на сервер.")

    elif choice == "3":
        # ИЗМЕНЕНИЕ ЦЕНЫ ОПЕРАТОРОМ $set
        target = input("Название для изменения цены: ")
        new_price = int(input("Новая цена: "))
        result = collection.update_one(
            {"name": target},
            {"$set": {"price": new_price}})
        if result.modified_count > 0:
            print("Успешно! Данные обновлены в базе.")
        else:
            print("Комплектующее не найдено.")

    elif choice == "4":
        print("\nПрограмма завершена. До свидания!")
        client.close()
        break

    else:
        print("Некорректный ввод! Выберите пункт 1-4.")
