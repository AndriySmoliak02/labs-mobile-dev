# Лабораторна робота №5 — IoT-безпека дому та REST API

Застосунок моніторить датчики диму, газу, протікання води, дверей і руху.
Показники навколишнього повітря для датчиків диму й газу завантажуються з
Open-Meteo REST API для Києва та кешуються у `shared_preferences`.

## Архітектура

- `domain/` — модель датчика домашньої безпеки.
- `data/` — HTTP-клієнт REST API та локальний кеш датчиків.
- `screens/` — панель стану датчиків із індикацією тривоги.
- `test/` — перевірки REST/offline сценаріїв та кешу.

Погодні дані надходять з `https://api.open-meteo.com` для Києва. Якщо запит
завершився помилкою або тайм-аутом, застосунок показує останнє успішно збережене
значення.

## Запуск

Відкрийте папку `lab_05` у VS Code або Android Studio та виконайте:

```powershell
flutter pub get
flutter run
```

## Перевірка

```powershell
flutter test
flutter analyze --fatal-infos --fatal-warnings
flutter build apk --debug
```
