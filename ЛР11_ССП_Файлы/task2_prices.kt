// Задание 2, вариант 14: цены товаров в изменяемом словаре
import kotlin.math.round

fun main() {
    // изменяемый словарь «товар — цена»
    val prices = mutableMapOf<String, Double>()
    for (i in 1..3) {
        print("Название товара $i: ")
        val name = readlnOrNull()?.trim()
            ?.takeIf { it.isNotEmpty() } ?: "Товар $i"
        print("Цена товара $i, руб.: ")
        val price = readlnOrNull()?.trim()
            ?.replace(',', '.')?.toDoubleOrNull() ?: 0.0
        prices[name] = price
    }
    println("Словарь до повышения: $prices")
    // увеличиваем цену каждого товара на 10 %
    for (entry in prices.entries) {
        val newPrice = entry.value * 1.1
        // округляем до копеек
        entry.setValue(round(newPrice * 100) / 100)
    }
    println("Словарь после повышения на 10 %: $prices")
}
