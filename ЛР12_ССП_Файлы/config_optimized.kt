// Вариант 6 после рефакторинга: apply и let
class Config {
    var host: String = ""
    var port: Int = 0
    var useSsl: Boolean = false
}

fun main() {
    // apply: объект как this, результат – сам объект
    val config = Config().apply {
        host = "localhost"
        port = 8080
        useSsl = true
    }
    // let: объект как it, результат – значение блока
    val address = config.let { "${it.host}:${it.port}" }
    println("$address (SSL: ${config.useSsl})")
}
