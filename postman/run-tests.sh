#!/bin/bash

# Скрипт для запуска тестов Postman с помощью newman
# Убедитесь, что newman установлен: npm install -g newman

echo "Запуск тестов Homework API..."

# Проверяем наличие newman
if ! command -v newman &> /dev/null; then
    echo "Ошибка: newman не найден. Установите его с помощью: npm install -g newman"
    exit 1
fi

# Запускаем тесты
newman run "Homework-API-Tests.postman_collection.json" \
    -e "Homework-API-Environment.postman_environment.json" \
    --reporters cli,json \
    --reporter-json-export results.json \
    --verbose

echo "Тесты завершены. Результаты сохранены в results.json"
