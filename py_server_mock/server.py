from flask import Flask, request, jsonify

app = Flask(__name__)

# База данных "в памяти" (словарь).
# Вместо реального JSON мы используем заглушки для примера.
# Вы можете скопировать сюда реальные JSON-строки с сайта Политеха и распарсить их через json.loads()
MOCK_DATABASE = {
    "ПИбд-43": {
        "response": {
            "weeks": {
                "11": {"days": [{"day": 0, "lessons": [[{"group": "ПИбд-43", "nameOfLesson": "лек. Математика", "teacher": "Иванов", "room": "301"}]]}]}
            }
        }
    },
    "Шамшев": {
        "response": {
            "weeks": {
                "11": {"days": [{"day": 1, "lessons": [[{"group": "ПИбд-43", "nameOfLesson": "лек. Функциональное программирование", "teacher": "Шамшев А Б", "room": "302"}]]}]}
            }
        }
    }
}

@app.route('/api/schedule', methods=['GET'])
def get_schedule():
    query = request.args.get('query', '').strip()
    
    if not query:
        return jsonify({"error": "Query parameter is required"}), 400

    # Ищем точное совпадение или частичное (регистронезависимый поиск)
    for key, data in MOCK_DATABASE.items():
        if query.lower() in key.lower():
            return jsonify(data)
            
    return jsonify({"error": f"Расписание для '{query}' не найдено"}), 404

if __name__ == '__main__':
    # host='0.0.0.0' важен, чтобы сервер был доступен не только на localhost,
    # но и по локальной сети (чтобы телефон мог подключиться)
    app.run(host='0.0.0.0', port=5000, debug=True)