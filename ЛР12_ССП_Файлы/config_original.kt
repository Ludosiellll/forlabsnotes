class Config {
    var host: String = ""
    var port: Int = 0
    var useSsl: Boolean = false
}

fun main() {
    val config = Config()
    config.host = "localhost"
    config.port = 8080
    config.useSsl = true
    println("${config.host}:${config.port} (SSL: ${config.useSsl})")
}
