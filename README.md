# NagramXF personal

Личная сборка [NagramXF](https://github.com/Keeperorowner/NagramXF) для телефона: свежий Telegram с функциями AyuGram и exteraGram, собранный из открытого кода. Obtainium на телефоне следит за релизами этого репозитория.

## Как устроено

Сборка не отдельный форк, а canary XF плюс наши ветки, которые XF ещё не влила. Любое изменение сначала уходит PR в Keeperorowner/NagramXF. Пока PR открыт, его ветка из `oviron/NagramXF` записана в `branches` и попадает в личную сборку. После слияния в canary строка удаляется, и сборка снова совпадает с XF.

Собирает GitHub Actions этого репозитория (`.github/workflows/build.yml`) каждые 6 часов, при изменении `branches` и по кнопке (или `personal.sh`):

1. Берёт свежий `canary` Keeperorowner/NagramXF.
2. Сливает по порядку ветки из `branches` (из `oviron/NagramXF`). Ветку, которая уже есть в canary, пропускает с предупреждением в логе запуска: её надо убрать из списка. Конфликт останавливает сборку.
3. Если релиз с таким составом уже есть, на этом заканчивает (около минуты).
4. Собирает `normalRelease` под arm64 с пакетом `fork.risin42.nagramx.dev` и подписывает ключом из секретов.
5. Выпускает релиз с APK.

Версия и тег релиза: `<версия Telegram>-g<6 символов хеша>`, например `13.2.1-g1a2b3c`; хеш считается от дерева кода и api_id. Буква `g` нужна Obtainium: с настройкой «Скрывать откаты» он сравнивает цифры после версии Telegram как число, и хеш, начавшийся с меньшего числа, чем у установленной сборки, принимал за откат и не показывал. Одинаковый код с тем же api_id даёт одинаковый тег, поэтому повторный запуск без изменений ничего не выпускает. versionCode сборка ставит свой: 100000 + номер запуска workflow, поэтому он только растёт и Android ставит каждую сборку поверх как обновление (versionCode XF менялся в обе стороны при перезаписи canary: 1252, 1254, 1253).

## Тестовая сборка

Ручной запуск с полем `test` (ветки `oviron/NagramXF` через пробел) собирает canary с этими ветками в debug-APK пакета `fork.risin42.nagramx.test` с оверлеем `test/` и кладёт его артефактом `test-apk` на 7 дней, без релиза:

```bash
gh workflow run build.yml -R oviron/NagramXF-personal -f test="fix/a fix/b"
gh run download <id запуска> -R oviron/NagramXF-personal -n test-apk -D <папка>
```

После установки через adb — `test-quiet.sh`.

## Новый Telegram раньше XF

XF обычно вливает новый Telegram за 2–7 дней. Если ждать не хочется:

1. Ветка `update/<код Telegram>` от `upstream/canary` в `oviron/NagramXF`, в неё merge тега DrKLO, конфликты руками.
2. PR в Keeperorowner/NagramXF.
3. Строка `update/<код>` в `branches`.

Когда XF выпустит своё слияние, сборка увидит, что её код Telegram не меньше кода ветки, пропустит её и предупредит в логе.

## Подпись

Ключ и пароль — оригинал в `NagramXF/.meta/dev-signing` на Mac, копия в секретах этого репозитория (с 09.11.2026): `KEYSTORE_B64`, `KEYSTORE_PASS`, `KEY_ALIAS`; api_id и hash — `LOCAL_PROPERTIES` (base64 `NagramXF/.meta/xf-api.properties`). В git не попадают. Тем же ключом подписаны тестовые сборки `.test`.

## Пуши

Telegram шлёт FCM через проект Firebase, привязанный к api_id клиента. `google-services.json` в коде XF — проект XF, поэтому сборка идёт с api_id и hash официальной сборки XF (секрет `LOCAL_PROPERTIES`, оригинал — `NagramXF/.meta/xf-api.properties`, вынуты из её APK). С api_id по умолчанию (6, официальный Telegram) FCM не доходит совсем, уведомления приходят только пока жив процесс. Сервер смотрит на api_id, с которым входили: после смены api_id нужно выйти и войти заново. Проект Firebase Telegram для своей сборки не годится: его ключ пускает только их пакеты (403).

## Файлы

- `personal.sh`: запустить сборку в Actions сейчас и дождаться результата; на Mac ничего не собирает.
- `test/`: оверлей для пакета `.test`, его подключает тестовая сборка. Имя «XF Test», оранжевая иконка, без уведомлений, пушей и автозапуска.
- `test-quiet.sh`: усыпить `.test` на телефоне (force-stop и bucket restricted) после установки и каждой проверки.
- `branches`: наши ветки, которые XF ещё не влила.

## Obtainium

Запись создаёт `mods.py obtainium nagramxf` из `~/cl/projects/android-mods` (фильтр `^NagramXF-.*\.apk$`, тег сравнивается с versionName как есть). Репозиторий приватный, а GitHub-токен в Obtainium один на все записи: этот репозиторий должен входить в его fine-grained доступ (Contents: read). Без доступа запись показывает «Не удалось найти подходящий выпуск».
