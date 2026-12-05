# Блок 5: задания 41-50

### 41. Лицензии
Файл `dependency_lab/lib/tasks/license_demo.dart` создан: функция `registerLicenses()` регистрирует лицензию шрифта через `LicenseRegistry`, виджет `LicenseDemo` открывает `showLicensePage`.

### 42. flutter_oss_licenses
```
flutter pub add --dev flutter_oss_licenses
```
Скрипт `dependency_lab/tool/licenses.sh` (или выполнить команду в терминале):
```
dart run flutter_oss_licenses:generate.dart --json -o assets/oss_licenses.json
```

### 43. Поиск GPL
```
findstr /i "GPL" assets\oss_licenses.json
```
Linux/macOS: `grep -i "gpl" assets/oss_licenses.json`. Совпадения `GPL`/`AGPL` (в том числе `LGPL`, проверьте вручную) означают запрещённую для коммерции лицензию.

### 44. Кэш pub в GitHub Actions
Шаг в `.github/workflows/*.yml`, после checkout:
```yaml
      - uses: actions/cache@v4
        with:
          path: ~/.pub-cache
          key: pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: pub-
```
Ускорение зависит от проекта, ровно в 3 раза не гарантируется.

### 45. PUB_TOKEN
Один раз на машине/в CI:
```
dart pub token add https://pub.internal-company.ru --env-var PUB_TOKEN
```
В workflow:
```yaml
      - run: flutter pub get
        env:
          PUB_TOKEN: ${{ secrets.PUB_TOKEN }}
```
Секрет создаётся в GitHub: Settings -> Secrets and variables -> Actions -> New repository secret.

### 46. Typosquatting
1. `flutter pub deps --style=list`
2. Каждое имя пакета сверить на pub.dev: у настоящих пакетов есть значок Verified publisher, большое число Likes и Downloads, ссылка на репозиторий
3. Подозрительные (`providar` вместо `provider`, `htttp` вместо `http`) удалить: `flutter pub remove providar`

### 47. Offline
```
flutter pub get --offline
```
Успешно проходит, только если все пакеты нужных версий уже есть в `~/.pub-cache` (были скачаны раньше), а `pubspec.lock` согласован с `pubspec.yaml`. Иначе будет ошибка «Could not find package in cache».

### 48. Готовность к новому SDK
`--mode=null-safety` в Dart 3 удалён. Вместо него:
```
flutter pub outdated
flutter pub upgrade --dry-run
```
Столбец Resolvable показывает, какие версии доступны после обновления ограничений; пакеты с пометкой, что новые версии требуют более высокий SDK, не готовы к миграции.

### 49. Dependabot
Файл `dependency_lab/.github/dependabot.yml` создан (еженедельная проверка pub-зависимостей).

### 50. Стресс-тест
Проект `dependency_lab` уже содержит:
- 1 локальный модуль: `my_math` (path)
- 1 Git-зависимость: `state_notifier`
- 1 плагин + кодогенерация: `shared_preferences` (плагин), `json_serializable` + `build_runner`
- 3 публичных пакета: `dio`, `flutter_bloc`, `uuid`
- `dependency_overrides`: `crypto: ^3.0.3`

Команды:
```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart run build_runner watch --delete-conflicting-outputs
```
В watch-режиме при отсутствии изменений повторная сборка показывает `Succeeded after 0.0s`. Проверка без предупреждений:
```
flutter analyze --fatal-warnings
```
