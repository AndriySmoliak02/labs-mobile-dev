# Лабораторна робота №7 — Native integration для IoT-безпеки

Застосунок продовжує лабораторні роботи про моніторинг диму, газу,
протікання води, дверей і руху. У ЛР 7 додано керування вбудованим
ліхтариком Android через нативний Kotlin-плагін і MethodChannel.

## Архітектура та потік даних

- **Cubit** керує сесією (`SessionCubit`) і станом датчиків (`SensorCubit`).
- `MethodChannel` передає Flutter-команду увімкнення/вимкнення ліхтарика в Kotlin.
- Kotlin використовує Android `CameraManager` для перемикання фонарика.
- UI — `StatelessWidget`-и, які відображають стани через `BlocBuilder` /
  `BlocConsumer` і надсилають команди до Cubit. Віджети не викликають
  репозиторії, HTTP або локальне сховище.
- У проєкті немає `StatefulWidget` або `setState`; Dart-файли не перевищують
  150 рядків.
- `get_it` створює єдині інстанси HTTP-клієнта, кешу та репозиторіїв;
  Cubit-и отримують залежності через конструктори.
- CRUD-команди оновлюють immutable state і зберігають новий список у кеші.

Приклад: натискання «Видалити» → віджет викликає `TaskCubit.deleteTask` →
Cubit формує новий список і передає його репозиторію → репозиторій оновлює
локальний кеш → Cubit емітить новий `TaskState` → `BlocBuilder` перемальовує
список.

## Запуск у VS Code або Android Studio

Відкрийте папку `lab_06` та виконайте:

```powershell
flutter pub get
flutter run
```

Для Android Studio потрібен Flutter plugin. Також можна відкрити
`lab_06/android` після `flutter pub get`, але корінь `lab_06` є рекомендованим
Flutter-проєктом.

## Перевірки

```powershell
flutter test
flutter analyze --fatal-infos --fatal-warnings
flutter build apk --debug
```
