// Задание 1, вариант 14: переворот nullable-строки
fun main() {
    print("Введите слово: ")
    // readlnOrNull() вернет null, если ввод закончился
    val input: String? = readlnOrNull()
    // пустую строку тоже считаем отсутствием данных
    val word: String? = input?.trim()
        ?.takeIf { it.isNotEmpty() }
    // ?. вызывает reversed() только для строки не null,
    // ?: подставляет текст, если слева получился null
    val result: String = word?.reversed() ?: "Нет данных"
    println("Результат: $result")
}
