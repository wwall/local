#!/bin/bash
# extract_binaries.sh

RES_FILE="$1"
OUT_DIR="${2:-extracted}"
mkdir -p "$OUT_DIR"

derb "$RES_FILE" | awk '
/^[[:space:]]+"[^"]+":binary[[:space:]]*{/ {
    # Извлекаем имя файла из ключа
    match($0, /"([^"]+)":binary/, arr)
    filename = arr[1]
    getline
    hex_data = ""
    while ($0 !~ /^[[:space:]]*}[[:space:]]*$/) {
        gsub(/[^0-9a-fA-F]/, "", $0)  # Оставляем только hex
        hex_data = hex_data $0
        getline
    }
    # Сохраняем в файл
    cmd = "echo " hex_data " | xxd -r -p > \"" ENVIRON["OUT_DIR"] "/" filename "\""
    system(cmd)
    print "✓ " filename
}
' OUT_DIR="$OUT_DIR"