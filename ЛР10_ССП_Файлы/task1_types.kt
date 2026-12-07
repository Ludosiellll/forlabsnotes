// Задание 1: примитивные типы данных и арифметические операции
fun show(value: Any) {
    println("Значение: ${value.toString().padEnd(20)} | Тип данных: ${value::class.simpleName}")
}

fun main() {
    println("=== Пункт 1. Переменные всех примитивных типов данных ===")
    // Целочисленные типы
    val vByte: Byte = -100
    val vShort: Short = -20000
    val vInt: Int = 2026
    val vLong: Long = 9_000_000_000L
    // Числа с плавающей точкой
    val vFloat: Float = 3.14159f
    val vDouble: Double = 2.718281828459045
    // Символьный, логический и строковый типы
    val vChar: Char = 'Я'
    val vBoolean: Boolean = true
    val vString: String = "Привет, Kotlin!"
    show(vByte); show(vShort); show(vInt); show(vLong)
    show(vFloat); show(vDouble); show(vChar); show(vBoolean); show(vString)

    println()
    println("=== Пункт 2. Арифметические операции с тремя переменными ===")
    var x = 25
    var y = 7
    val z = 4.0
    println("Исходные переменные: x = $x, y = $y, z = $z")
    println("Сложение (x + y):              $x + $y = ${x + y}")
    println("Вычитание (x - y):             $x - $y = ${x - y}")
    println("Умножение (x * y):             $x * $y = ${x * y}")
    println("Целочисленное деление (x / y): $x / $y = ${x / y}")
    println("Остаток от деления (x % y):    $x % $y = ${x % y}")
    println("Вещественное деление (x / z):  $x / $z = ${x / z}")
    x++ // инкремент
    println("Инкремент (x++):               x = $x")
    y-- // декремент
    println("Декремент (y--):               y = $y")

    println()
    println("=== Пункт 3. Три связанные переменные типа Int ===")
    val a: Int = 12
    val b: Int = a + 3 // вторая равна первой, увеличенной на 3
    val c: Int = a + b // третья равна сумме первых двух
    println("Первая переменная (a):         $a")
    println("Вторая переменная (b = a + 3): $b")
    println("Третья переменная (c = a + b): $c")
}
