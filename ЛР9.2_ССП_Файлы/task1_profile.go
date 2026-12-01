package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

// saveProfile записывает ФИО, возраст и любимое занятие
// в текстовый файл (прежнее содержимое файла заменяется)
func saveProfile(path, fullName string, age int,
	hobby string) error {
	file, err := os.Create(path)
	if err != nil {
		return err
	}
	defer file.Close()

	_, err = fmt.Fprintf(file,
		"ФИО: %s\nВозраст: %d\nЛюбимое занятие: %s\n",
		fullName, age, hobby)
	return err
}

// readLine выводит приглашение и читает строку из консоли
func readLine(reader *bufio.Reader, prompt string) string {
	fmt.Print(prompt)
	line, _ := reader.ReadString('\n')
	return strings.TrimSpace(line)
}

func main() {
	reader := bufio.NewReader(os.Stdin)

	fullName := readLine(reader, "Введите ФИО: ")
	ageText := readLine(reader, "Введите возраст: ")
	age, err := strconv.Atoi(ageText)
	if err != nil || age < 0 {
		fmt.Println("Ошибка: возраст должен быть числом")
		return
	}
	hobby := readLine(reader, "Введите любимое занятие: ")

	err = saveProfile("profile.txt", fullName, age, hobby)
	if err != nil {
		fmt.Println("Не удалось записать файл:", err)
		return
	}
	fmt.Println("Данные записаны в файл profile.txt")
}
