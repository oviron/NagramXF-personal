<div align="center">

<a href="https://github.com/oviron/NagramXF-personal"><img src="https://raw.githubusercontent.com/oviron/oviron/main/brand/banner-NagramXF-personal.jpg" alt="Nagram XF, личная сборка: Nagram XF и исправления, которые ещё ждут принятия" width="100%"></a>

[English](README.md) · **Русский**

<p>
  <a href="https://github.com/oviron/NagramXF-personal/releases/latest"><img src="https://img.shields.io/github/v/release/oviron/NagramXF-personal?style=flat-square&color=5CB3FF" alt="Последний релиз"></a>
  <a href="https://github.com/oviron/NagramXF-personal/actions/workflows/build.yml"><img src="https://img.shields.io/github/actions/workflow/status/oviron/NagramXF-personal/build.yml?branch=main&style=flat-square&label=build" alt="Состояние сборки"></a>
  <img src="https://img.shields.io/badge/Android_8.1%2B-arm64-162B3D?style=flat-square" alt="Android 8.1 и новее, arm64">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-2B6CB0?style=flat-square" alt="Лицензия GPL-3.0"></a>
</p>

</div>

# Nagram XF, личная сборка

Сборка [Nagram XF](https://github.com/Keeperorowner/NagramXF), неофициального клиента Telegram для Android с большинством функций AyuGram и exteraGram. Она берёт свежую ветку `canary` Nagram XF и добавляет исправления, которые туда ещё не приняты. Здесь лежат скрипты сборки и релизы, а код исправлений - в [oviron/NagramXF](https://github.com/oviron/NagramXF).

**Статус:** поддерживаемая сборка, релизы по мере надобности. Один APK для телефонов arm64 с Android 8.1 или новее. Это не официальный релиз Nagram XF или Telegram.

Что добавлено к Nagram XF:

- ветки из файла [`branches`](branches): в основном исправления уведомлений, форумов и режима призрака, почти все - открытые PR в Nagram XF;
- апдейтер, который ставит новые версии из релизов этого репозитория.

Точный состав каждой сборки - в описании [релиза](https://github.com/oviron/NagramXF-personal/releases).

## Установка

1. Скачайте `NagramXF-<тег>-<versionCode>-arm64-v8a.apk` из [последнего релиза](https://github.com/oviron/NagramXF-personal/releases/latest). Его SHA-256 - в файле `SHA256SUMS`.
2. Откройте файл на телефоне и разрешите установку из этого источника.

Пакет - `fork.risin42.nagramx.dev`, поэтому приложение ставится рядом с официальным Telegram и не делит с ним данные. Все сборки подписаны одним ключом, SHA-256 сертификата:

```
f1bb85cb5122a47b1a6cb2a474de32d0878dad004bf3b63cc94a67b83f37a516
```

### Obtainium

Добавьте приложение по адресу `https://github.com/oviron/NagramXF-personal`. В каждом релизе один APK, фильтр не нужен. Тег релиза совпадает с `versionName` приложения. Obtainium с настройкой «Скрывать откаты» сравнивает цифры после версии Telegram как число, поэтому `r10` новее `r9`.

## Обновление и удаление

Строка обновления - первая в «Настройках N», настройках самого Nagram XF: показывает установленную версию и состояние (последняя версия, «Обновить до …», загрузка с процентом, ошибка). Тап при известном обновлении сразу скачивает и ставит его (остаётся только системное подтверждение), иначе проверяет и предлагает установку в диалоге. Долгий тап включает или выключает проверку раз в сутки. Найденное фоновой проверкой обновление предлагается при открытии приложения и остаётся в строке после «Позже».

Релиз считается новее, если `versionCode` в манифесте больше установленного. Перед установкой апдейтер сверяет размер и SHA-256, имя пакета, versionCode и подпись.

Более старую сборку поверх новой Android не ставит. Для отката приложение придётся удалить: вместе с ним удалятся локальные данные, в том числе сохранённые удалённые сообщения, и понадобится войти заново. После удаления завершите сеанс в **Настройки > Устройства** другого клиента Telegram.

## Ограничения и риски

- Режим призрака, сохранение удалённых сообщений и похожие функции Nagram XF могут нарушать [условия использования API Telegram](https://core.telegram.org/api/terms). Telegram может ограничить аккаунт, который ими пользуется.
- Собирается только arm64. Для других архитектур берите [релизы Nagram XF](https://github.com/Keeperorowner/NagramXF/releases).
- Пуши идут через проект Firebase, привязанный к `api_id` клиента. `google-services.json` в коде XF принадлежит проекту XF, поэтому сборка идёт с `api_id` Nagram XF. С другим `api_id` уведомления приходят, только пока жив процесс. Сервер смотрит на `api_id`, с которым входили: после его смены нужно выйти и войти заново.

## Как устроено

Это не отдельный форк, а canary XF плюс наши ветки, которые XF ещё не влила. Большинство изменений сначала уходит PR в Keeperorowner/NagramXF; `personal/about`, экран «О проекте», предназначен только для этой сборки. Пока PR открыт, его ветка из `oviron/NagramXF` записана в `branches` и попадает в сборку. После слияния в canary строка удаляется. Несколько веток остаются здесь и после закрытия PR.

Сборку запускают вручную в GitHub Actions этого репозитория ([`build.yml`](.github/workflows/build.yml)). Workflow:

1. Берёт свежий `canary` Keeperorowner/NagramXF.
2. Сливает по порядку ветки из `branches`. Ветку, которая уже есть в canary, пропускает с предупреждением в логе: её надо убрать из списка. Конфликт останавливает сборку.
3. Если последний релиз собран из того же состава (строка `source <хеш>` в его описании), на этом заканчивает.
4. Собирает `normalRelease` под arm64 с пакетом `fork.risin42.nagramx.dev` и подписывает ключом из секретов репозитория.
5. Выпускает релиз с APK, манифестом `update.json` для апдейтера, файлом `SHA256SUMS` и строкой `versionCode N` в описании.

Версия и тег релиза: `<версия Telegram>-r<N>`, например `13.5.0-r6`; с новой версией Telegram счётчик начинается снова с `r1`. N - следующий за наибольшим опубликованным `r<N>` этой версии. Хеш состава считается от дерева кода и api_id: если он совпадает с последним релизом, повторный запуск ничего не выпускает и N не растёт. versionCode сборка ставит свой: 100000 + номер запуска workflow, поэтому он только растёт и Android ставит каждую сборку поверх прежней.

Апдейтер читает `https://github.com/oviron/NagramXF-personal/releases/latest/download/update.json` (тег, versionCode, описание, имя, размер и SHA-256 APK), APK качается из `releases/download/<тег>/`. `api.github.com` он не трогает: анонимный REST API даёт 60 запросов в час на IP, и на общем VPN-выходе их выбирают другие. Если GitHub всё же ответит лимитом, апдейтер пишет, когда повторить, а суточная проверка откладывается до этого времени (от часа до суток). Код апдейтера - в ветке `feat/github-release-updater`, экран «О проекте» - в `personal/about`. Репозиторий и тег сборка передаёт через `-PGITHUB_UPDATE_REPO` и `-PGITHUB_RELEASE_TAG`; в debug-сборках апдейтер выключен.

## Тестовая сборка

Ручной запуск с полем `test` (ветки `oviron/NagramXF` через пробел) собирает canary с этими ветками в debug-APK пакета `fork.risin42.nagramx.test` с оверлеем `test/` и кладёт его артефактом `test-apk` на 7 дней, без релиза:

```bash
gh workflow run build.yml -R oviron/NagramXF-personal -f test="fix/a fix/b"
gh run download <id запуска> -R oviron/NagramXF-personal -n test-apk -D <папка>
```

После установки через adb - `test-quiet.sh`.

## Новый Telegram раньше XF

XF обычно вливает новый Telegram за 2-7 дней. Если ждать не хочется:

1. Ветка `update/<код Telegram>` (код - это `APP_VERSION_CODE` из `gradle.properties`) от `canary` в `oviron/NagramXF`, в неё cherry-pick коммитов официального Telegram после предыдущей версии и адаптация NagramXF.
2. PR в Keeperorowner/NagramXF.
3. Строка `update/<код>` в начале `branches`. Если какой-то из открытых `fix/*` конфликтует с новым Telegram, его адаптированная копия кладётся в `personal/<тема>-<код>` (чтобы не ломать открытый PR против старой `canary`) и подставляется в `branches`, пока XF не вольёт новый Telegram.

Когда XF выпустит своё слияние, сборка увидит, что её код Telegram не меньше кода `update/<код>`, пропустит ветку и предупредит в логе. После этого нужно убрать `update/<код>`, перебазировать конфликтные `fix/*` и вернуть их в `branches` вместо `personal/*`.

## Секреты сборки

Ключ подписи: `KEYSTORE_B64`, `KEYSTORE_PASS`, `KEY_ALIAS`. `api_id` и hash: `LOCAL_PROPERTIES` (файл `local.properties` в base64). В git они не попадают. Тем же ключом подписаны тестовые сборки `.test`.

## Файлы

- `branches`: ветки, которые накладываются на `canary`.
- `personal.sh`: запустить сборку в Actions и дождаться результата.
- `test/`: оверлей для пакета `.test`. Имя «XF Test», оранжевая иконка, без уведомлений, пушей и автозапуска.
- `test-quiet.sh`: усыпить `.test` на подключённом по adb телефоне (force-stop и bucket restricted). Модель телефона задана в скрипте.

## Участие

Об ошибках самого Nagram XF пишите в [его issues](https://github.com/Keeperorowner/NagramXF/issues), о проблемах этой сборки - [сюда](https://github.com/oviron/NagramXF-personal/issues). Общие правила: [участие](https://github.com/oviron/.github/blob/main/CONTRIBUTING.md), [безопасность](https://github.com/oviron/.github/blob/main/SECURITY.md).

## Связанные проекты

- [taugram](https://github.com/oviron/taugram): Telegram для macOS с режимом призрака, форк kidzyaka/taugram
- [regram](https://github.com/oviron/regram): Telegram для Windows 11 с режимом призрака, форк Unigram
- [AyuGramDesktop](https://github.com/oviron/AyuGramDesktop): сборки AyuGram на свежем Telegram Desktop для Windows и macOS

## Лицензия и авторы

[GPL-3.0](LICENSE), как у Nagram XF. Само приложение - работа [Nagram XF](https://github.com/Keeperorowner/NagramXF), [Nagram X](https://github.com/risin42/NagramX) и проектов, на которых они основаны.
