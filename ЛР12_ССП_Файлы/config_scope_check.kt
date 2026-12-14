// Проверка: состояние объекта и что возвращают apply и let
class Config {
    var host: String = ""
    var port: Int = 0
    var useSsl: Boolean = false
}

fun main() {
    val empty = Config()
    println("Сразу после создания: host = '${empty.host}', " +
        "port = ${empty.port}, SSL = ${empty.useSsl}")
    val a = Config().apply { port = 8080 }
    val b = Config().let { it.port = 8080; it.port }
    val type = a::class.simpleName
    println("apply вернула: $type, port = ${a.port}")
    println("let вернула: $b")
}
