# Лабораторна робота №7 — нативні Flutter-плагіни

## Мета

Інтегрувати нативну Android-функцію з Flutter-застосунком через окремий
Flutter-плагін, який поширюється у власному GitHub-репозиторії.

## Структура та репозиторії

- Основний застосунок: [labs-mobile-dev, гілка `feature/lab-7`](https://github.com/AndriySmoliak02/labs-mobile-dev/tree/feature/lab-7).
- Плагін: [flashlight-plugin](https://github.com/AndriySmoliak02/flashlight-plugin).
- Застосунок залежить від плагіна через Git, а не через локальний шлях:

```yaml
dependencies:
  flashlight_plugin:
    git:
      url: https://github.com/AndriySmoliak02/flashlight-plugin.git
      ref: main
```

`pubspec.lock` фіксує конкретний commit плагіна, використаний під час
розв'язання залежностей.

## Архітектура плагіна

Публічний Dart API — статичний метод:

```dart
final enabled = await FlashlightPlugin.toggle();
```

Основний застосунок викликає лише цей API. `MethodChannel`, обробник
платформних викликів і код `CameraManager` ізольовані у репозиторії плагіна.
На Android плагін:

1. Перевіряє `PackageManager.FEATURE_CAMERA_FLASH`.
2. За потреби запитує дозвіл `CAMERA`.
3. Знаходить камеру, яка має спалах, і перемикає ліхтарик через
   `CameraManager.setTorchMode`.
4. Повертає новий стан або помилку, яку застосунок показує користувачу.

Для запит-відповідь використано `MethodChannel`. Для потокових подій, які
постійно надходять від платформи, доречніший `EventChannel`. Обробники
`MethodChannel` на Android викликаються на platform thread; тривалі блокувальні
операції слід виносити в executor і повертати результат у Flutter після їх
завершення. `dart:ffi` призначений для викликів C ABI, тоді як
`CameraManager` — Android API, тому для нього підходить platform channel.

## Прихований тригер і fallback

На екрані моніторингу довго натисніть заголовок «Моніторинг безпеки» — це
прихований UI-тригер ліхтарика. Звичайної кнопки керування на екрані немає.

Плагін підтримує Android. На iOS, Web та інших непідтримуваних платформах
публічний API кидає `FlashlightUnsupportedPlatformException` до виклику
нативного каналу; застосунок показує попереджувальний діалог замість падіння.
Якщо Android-пристрій не має спалаху або дозвіл відхилено, користувач отримує
повідомлення про помилку.

## Запуск

В Android Studio відкрийте корінь цієї гілки — папку з `pubspec.yaml`, а не
підпапку `android`. Потрібні Flutter і Dart plugins, а для перевірки
ліхтарика — Android-пристрій із LED-спалахом.

```powershell
flutter pub get
flutter run
```

## Перевірки

Основний застосунок:

```powershell
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter build apk --debug
```

Плагін і його приклад перевіряються окремо в репозиторії
`flashlight-plugin`:

```powershell
flutter analyze --fatal-infos --fatal-warnings
flutter test
cd example
flutter analyze --fatal-infos --fatal-warnings
flutter test
flutter build apk --debug
```

## Демонстрація

Для звіту запишіть відео з реального Android-пристрою: покажіть прихований
тригер і фактичне вмикання ліхтарика. Окремо продемонструйте fallback на
непідтримуваній платформі без аварійного завершення застосунку.
