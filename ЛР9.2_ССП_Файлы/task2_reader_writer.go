package main

import (
	"fmt"
	"io"
	"os"
)

// consoleWriter реализует интерфейс io.Writer: все байты,
// которые в него записывают, выводятся на экран
type consoleWriter struct {
	total int // сколько байт уже выведено
}

// Write выводит срез байт на экран и возвращает его длину
func (w *consoleWriter) Write(p []byte) (int, error) {
	fmt.Print(string(p))
	w.total += len(p)
	return len(p), nil
}

func main() {
	file, err := os.Open("profile.txt")
	if err != nil {
		fmt.Println("Не удалось открыть файл:", err)
		fmt.Println("Сначала запустите task1_profile.go")
		return
	}
	defer file.Close()

	fmt.Println("Содержимое файла profile.txt:")
	writer := &consoleWriter{}
	// io.Copy читает данные из файла (io.Reader) и передает
	// их в consoleWriter (io.Writer)
	if _, err := io.Copy(writer, file); err != nil {
		fmt.Println("Ошибка чтения файла:", err)
		return
	}
	fmt.Println("Выведено байт:", writer.total)
}
