# Задания по темам 1-5

## Тема 1

### 1. Расшифровка диапазонов
- `^2.1.0` = `>=2.1.0 <3.0.0`
- `^0.4.5` = `>=0.4.5 <0.5.0`
- `>=1.0.0 <=1.5.0` = все версии от 1.0.0 до 1.5.0 включительно

### 2. build_runner в dev_dependencies
build_runner нужен только на этапе разработки: он запускается в терминале и создаёт `*.g.dart` файлы. Готовый сгенерированный код лежит в `lib/` и является частью приложения, а сам раннер во время работы приложения не вызывается. В `dependencies` он бы попал в рантайм-граф, увеличил дерево транзитивных зависимостей (analyzer, build и др.) и мог бы вызвать лишние конфликты версий.

### 3. Фиксация path_provider
Файл `dependency_lab/pubspec.yaml`, секция `dependencies`:
```yaml
  path_provider: 2.1.2
```
(без каретки)

### 4. Конфликт crypto
Файл `dependency_lab/pubspec.yaml`, в конец:
```yaml
dependency_overrides:
  crypto: 3.0.0
```
(в готовом проекте стоит `crypto: ^3.0.3` для стресс-теста, для этого задания временно замените)

### 5. Версия any
`package_name: any` разрешает любую версию, включая мажорные с ломающими изменениями. Риски: после `flutter pub upgrade` проект может перестать собираться или сломаться в рантайме, сборки на разных машинах и в CI становятся невоспроизводимыми, пакет может получить уязвимую или несовместимую версию, pub.dev ругается на `any` при публикации.

## Тема 2

### 1. Git, ветка feature
`dependency_lab/pubspec.yaml`, секция `dependencies`:
```yaml
  custom_ui_kit:
    git:
      url: https://github.com/company/custom_ui_kit.git
      ref: feature/dark-theme
```

### 2. Фиксация по SHA
```yaml
  custom_ui_kit:
    git:
      url: https://github.com/company/custom_ui_kit.git
      ref: 3f2a9c1d8b7e6f5a4c3b2a1908f7e6d5c4b3a291
```

### 3. Локальный пакет my_math
Терминал в папке `dependency_lab`:
```
dart create -t package packages/my_math
```
(в архиве уже готов). Подключение в `dependency_lab/pubspec.yaml`:
```yaml
  my_math:
    path: packages/my_math
```

### 4. Override на локальный форк
Скачайте форк: `git clone https://github.com/dart-lang/http.git` рядом с проектом (нужная папка пакета: `http/pkgs/http`). В `pubspec.yaml`:
```yaml
dependency_overrides:
  http:
    path: ../http/pkgs/http
```

### 5. hosted для JFrog Artifactory
```yaml
  internal_auth:
    hosted:
      name: internal_auth
      url: https://company.jfrog.io/artifactory/api/pub/dart-repo
    version: ^2.0.0
```
Токен: `dart pub token add https://company.jfrog.io/artifactory/api/pub/dart-repo`

## Тема 3

### 1. pub deps
```
flutter pub deps --style=compact
```
Глубина пути считается по выводу: в `--style=tree` вложенность отступов = глубина. Найдите самую длинную цепочку (например, `dependency_demo_app -> flutter_bloc -> provider -> nested`) и посчитайте уровни.

### 2. Эксперимент с обновлением
1. В `pubspec.yaml` оставить `shared_preferences: ^2.0.0` (уже стоит)
2. `flutter pub get`
3. Открыть `pubspec.lock`, найти блок `shared_preferences:` и посмотреть `version:` (будет самая свежая 2.x, поскольку lock создаётся впервые)
4. `flutter pub upgrade` — версия в lock поднимется до максимальной в рамках `<3.0.0`

### 3. pub outdated
```
flutter pub outdated
```
- Current: версия, зафиксированная сейчас в pubspec.lock
- Upgradable: максимальная версия, доступная по ограничениям pubspec.yaml (`pub upgrade`)
- Resolvable: максимальная версия, которая подойдёт, если изменить ограничения в pubspec.yaml с учётом совместимости с остальными пакетами
- Latest: последняя опубликованная версия на pub.dev

### 4. Очистка кэша
```
dart pub cache clean
flutter pub get
```

### 5. Хэш в pubspec.lock
В `pubspec.lock` у пакета `flutter_lints` в блоке `description` хранится поле `sha256` (в старых описаниях его называют integrity). Это контрольная сумма архива пакета. При `pub get` Dart сравнивает хэш скачанного архива с записанным; если злоумышленник подменит содержимое на сервере или по пути, хэш не совпадёт, и установка будет отклонена. Так защищаются от атак на цепочку поставок.

## Тема 4

### 1. json_serializable и user.g.dart
```
flutter pub add json_annotation
flutter pub add --dev build_runner json_serializable
```
(в `dependency_lab` уже добавлено). Файл `dependency_lab/lib/models/user.dart` создан. Генерация:
```
dart run build_runner build --delete-conflicting-outputs
```
Появится `lib/models/user.g.dart`.

### 2. build.yaml
Файл `dependency_lab/build.yaml` (создан):
```yaml
targets:
  $default:
    builders:
      json_serializable:
        generate_for:
          - lib/models/**
        options:
          field_rename: snake
```
`firstName` будет сериализоваться как `first_name`.

### 3. Очистка
```
dart run build_runner clean
```

### 4. .gitignore
В `dependency_lab/.gitignore` добавлена строка:
```
.dart_tool/build/
```

### 5. Замер времени
PowerShell (Windows):
```
Measure-Command { dart run build_runner build --delete-conflicting-outputs }
```
Linux/macOS:
```
time dart run build_runner build --delete-conflicting-outputs
```
Директива `part 'product.g.dart'` объединяет основной и сгенерированный файл в одну библиотеку: сгенерированный код видит приватные члены (`_$ProductFromJson`). Для инкрементального анализатора это значит, что изменение любого из файлов библиотеки перезапускает анализ всей библиотеки целиком, а `part of` в сгенерированном файле только указывает, к какой библиотеке он принадлежит. Чем больше частей у одной библиотеки, тем больше повторного анализа при каждом изменении.

## Тема 5

### 1. geolocator
```
flutter pub add geolocator
```
Затем откройте `android/app/build.gradle(.kts)`: сам файл `pub get` не меняет, но плагин регистрируется через `android/app/src/main/java/.../GeneratedPluginRegistrant.java`, а в Gradle через `android/.flutter-plugins-dependencies` и `settings.gradle` подключается подпроект плагина. Для geolocator нужно, чтобы `compileSdk` был не ниже 34 (иначе ошибка сборки).

### 2. minSdkVersion для local_auth
```
flutter pub add local_auth
```
`android/app/build.gradle` (Groovy), в `defaultConfig`:
```
minSdkVersion 23
```
`android/app/build.gradle.kts` (Kotlin DSL):
```
minSdk = 23
```
(вместо `flutter.minSdkVersion`)

### 3. CocoaPods
```
cd ios
pod outdated
```
В списке найдите `Flutter` (framework Flutter) и пакеты-плагины (например, `geolocator_apple`).

### 4. camera: разрешения
```
flutter pub add camera
```
`android/app/src/main/AndroidManifest.xml`, внутри `<manifest>` перед `<application>`:
```xml
<uses-permission android:name="android.permission.CAMERA"/>
```
`ios/Runner/Info.plist`, внутри `<dict>`:
```xml
<key>NSCameraUsageDescription</key>
<string>Доступ к камере нужен для съёмки</string>
<key>NSMicrophoneUsageDescription</key>
<string>Доступ к микрофону нужен для записи видео</string>
```
Для camera также `minSdkVersion 21` в Android.

### 5. Web без поддержки плагина
```
flutter build web
```
Сборка, как правило, проходит успешно: плагин без веб-реализации просто не регистрируется. Но при вызове его методов в браузере будет `MissingPluginException`. Если плагин содержит `dart:io`-код без защиты, возможна ошибка компиляции.
