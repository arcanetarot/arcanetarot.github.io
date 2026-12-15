# Neon Arcane Tarot

Мобильный прототип Таро на Flutter. [Открыть в браузере](https://arcanetarot.github.io/)

- Случайная карта дня с толкованием и вопросами о любви, работе и личном росте. В течение дня повторное открытие показывает сохранённую карту.
- Расклады на 3, 5, 7 и 9 карт с индивидуальными значениями позиций.
- Локальная история с фильтрацией по типу расклада. Записи хранятся в текущем браузере или на устройстве.
- 78 карт из предоставленной колоды, сжатых в WebP для мобильной загрузки. Для Двойки жезлов используется основной файл `wand-2.png`.

Интерфейс на английском языке, как в [макете Figma](https://www.figma.com/design/wGqgFyFh0L80zzbSUqjg7M/Neon-Arcane). Толкования и вопросы написаны для прототипа. Лицензия шрифта Cormorant Garamond лежит в `assets/fonts/OFL.txt`.

## Запуск

Используйте Flutter 3.50.0.

```sh
flutter pub get
flutter run -d chrome
```

Для iOS или Android выберите подключённое устройство в `flutter devices` и запустите `flutter run -d DEVICE_ID`. Публикация в App Store и Google Play требует отдельных настроек подписи и аккаунтов.

## Проверки и публикация

```sh
flutter analyze
flutter test
flutter build web --release --no-web-resources-cdn
```

GitHub Actions запускает проверки и публикует веб-сборку при обновлении ветки `main`. Источник публикации в Settings → Pages — GitHub Actions.
