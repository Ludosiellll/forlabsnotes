// Задание 2, вариант 14: произведение всех целых чисел от a до b включительно
fun main() {
    print("Введите целое число a: ")
    val a = readln().trim().toInt()
    print("Введите целое число b (b > a): ")
    val b = readln().trim().toInt()
    if (a >= b) {
        println("Ошибка: должно выполняться условие a < b!")
        return
    }
    var product = 1L // Long, чтобы произведение не переполнилось быстро
    for (i in a..b) {
        product *= i
    }
    println("Произведение всех целых чисел от $a до $b включительно равно: $product")
}
