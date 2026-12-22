#!/bin/bash

# Проверка аргумента
if [[ $# -eq 0 ]]; then
    echo "Использование: $0 <файл_с_данными>"
    exit 1
fi

input_file="$1"

# Проверка существования файла
if [[ ! -f "$input_file" ]]; then
    echo "Ошибка: файл '$input_file' не найден"
    exit 1
fi

# Обработка каждой строки
while IFS= read -r line || [[ -n "$line" ]]; do
    # Пропускаем пустые строки
    [[ -z "$line" ]] && continue

    # Регулярное выражение для извлечения:
    # - имени файла (до первого ':')
    # - шестнадцатеричного значения внутри фигурных скобок после 'binary'
    if [[ "$line" =~ ^[[:space:]]*([^:[:space:]]+):binary[[:space:]]*\{[[:space:]]*([0-9A-Fa-f]+)[[:space:]]*\}[[:space:]]*$ ]]; then
        filename="${BASH_REMATCH[1]}"
        hex_value="${BASH_REMATCH[2]}"

	# Конвертируем hex → бинарные данные
        # Способ 1: через xxd (надёжнее для длинных строк)
        if command -v xxd &>/dev/null; then
            echo -n "$hex_value" | xxd -r -p > "$filename"
	fi
        # Записываем значение в файл (перезаписываем содержимое)
#        echo "$hex_value" > "$filename"
        echo "✓ Записано: '$hex_value' -> '$filename'"
    fi
done < "$input_file"

echo "Готово! Обработаны все подходящие строки из '$input_file'"