import sys; sys.path.insert(0, '/tmp/claude-0/s/415674455710/scratchpad/subd/py/labs')
from common import figs
from answers import QA
N = 28
L1 = ['show dbs', 'use demo_store_db', 'db.products.insertOne({', '  "name": "Тестовый товар", "status": "active" })', 'show dbs']
L2 = ['use component_shop_db', 'db.createCollection("components")',
      'db.components.insertOne({',
      '  "name": "Процессор Core i5-12400F",',
      '  "manufacturer": "Intel", "price": 245,',
      '  "warranty_months": 36 })', 'show dbs']
LAB = dict(
    num=N, date='11.12.2026',
    theme='Установка БД на сервере MongoDB',
    goal='Сформировать умение выполнять развёртывание, инициализацию и администрирование баз данных на сервере MongoDB локальными средствами графического интерфейса MongoDB Compass и интерактивной консоли MongoDB Shell (Mongosh)',
    task='Изучить основные теоретические сведения, выполнить задания 1-2, ответить на контрольные вопросы.',
    equip='Методические указания к выполнению, ПК, ОС Windows, текстовый процессор MS Word 2010, дистрибутив MongoDB Community Server (MSI-пакет), дистрибутив MongoDB Compass',
    blocks=figs(N, [
        ('task', 'Задание 1.', 'Развёртывание БД через интерфейс MongoDB Compass'),
        ('p', 'В MongoDB Compass после подключения к localhost:27017 нажата кнопка Create database. В окне создания указаны имя базы demo_store_db и имя первой коллекции products.'),
        ('fig', 'Окно создания базы данных demo_store_db', 'представлено', 11),
        ('fig', 'База данных demo_store_db в списке баз сервера', 'представлена'),
        ('p', 'Консоль MONGOSH в Compass 1.53.4 открывается кнопкой Open MongoDB shell. В ней выполнены команды из методических указаний.'),
        ('lst', 'Команды части Б, выполненные в консоли MONGOSH', 'представлены', 1, L1),
        ('p', 'В этой версии Compass кнопка Create Database сразу создает на сервере коллекцию products, поэтому база demo_store_db видна уже при первом выполнении show dbs (8.00 KiB). После вставки документа сервер вернул acknowledged: true и идентификатор insertedId, база осталась в списке show dbs.'),
        ('fig', 'Результат выполнения команд части Б в консоли MONGOSH', 'представлен'),
        ('task', 'Задание 2.', 'Развёртывание БД своего варианта (магазин компьютерных комплектующих)'),
        ('p', 'В консоли MONGOSH командой use инициализирована база component_shop_db, командой db.createCollection создана коллекция components и в неё вставлен стартовый документ с процессором.'),
        ('lst', 'Команды развёртывания базы component_shop_db', 'представлены', 2, L2),
        ('p', 'Создание коллекции вернуло { ok: 1 }, вставка документа – acknowledged: true. В выводе show dbs база component_shop_db присутствует и занимает на диске 8.00 KiB.'),
        ('fig', 'Развёртывание базы component_shop_db в консоли MONGOSH', 'представлено'),
        ('qhead',),
    ] + [('qa', q, a) for q, a in QA[N]] + [
        ('concl', 'Сформировал умение выполнять развёртывание, инициализацию и администрирование баз данных на сервере MongoDB локальными средствами графического интерфейса MongoDB Compass и интерактивной консоли MongoDB Shell (Mongosh).'),
    ]))
