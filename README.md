# NagramXF personal

Личная сборка [NagramXF](https://github.com/Keeperorowner/NagramXF) для телефона: свежий Telegram с функциями AyuGram и exteraGram, собранный из открытого кода. Obtainium на телефоне следит за релизами этого репозитория.

## Как устроено

Сборка не отдельный форк, а canary XF плюс наши ветки, которые XF ещё не влила. Любое изменение сначала уходит PR в Keeperorowner/NagramXF. Пока PR открыт, его ветка из `oviron/NagramXF` записана в `branches` и попадает в личную сборку. После слияния в canary строка удаляется, и сборка снова совпадает с XF.

`personal.sh` каждый раз собирает ветку `personal` заново:

1. Берёт свежий `upstream/canary` в worktree `NagramXF-build`.
2. Сливает по порядку ветки из `branches`. Ветку, которая уже есть в canary, пропускает и просит убрать её из списка.
3. Сверяет версию Telegram в XF с последним `update to` в DrKLO/Telegram и шлёт уведомление, если XF отстала.
4. Собирает `normalRelease` под arm64 с пакетом `fork.risin42.nagramx.dev` и подписывает локальным ключом.
5. Выпускает релиз с APK. Если состав сборки не изменился, релиз уже есть и скрипт выходит.

Версия и тег релиза: `<версия Telegram>-<7 символов хеша>`, например `13.0.2-1a2b3c4`; хеш считается от дерева кода и api_id. Одинаковый код с тем же api_id даёт одинаковый тег, поэтому повторный запуск без изменений ничего не выпускает. versionCode у XF постоянный (1252), Android ставит такую сборку поверх как обновление.

## Новый Telegram раньше XF

XF обычно вливает новый Telegram за 2–7 дней. Если ждать не хочется:

1. Ветка `update/<код Telegram>` от `upstream/canary` в `oviron/NagramXF`, в неё merge тега DrKLO, конфликты руками.
2. PR в Keeperorowner/NagramXF.
3. Строка `update/<код>` в `branches`.

Когда XF выпустит своё слияние, `personal.sh` увидит, что её код Telegram не меньше кода ветки, и попросит убрать строку.

## Подпись

Ключ и пароль лежат только на Mac (`NagramXF/.meta/dev-signing`), в этот репозиторий и в GitHub не попадают. Поэтому собирает и выпускает Mac, а не GitHub Actions. Тем же ключом подписаны тестовые сборки `.test`.

## Пуши

Telegram шлёт FCM через проект Firebase, привязанный к api_id клиента. `google-services.json` в коде XF — проект XF, поэтому `build.sh` собирает с api_id и hash официальной сборки XF (`NagramXF/.meta/xf-api.properties`, вынуты из её APK). С api_id по умолчанию (6, официальный Telegram) FCM не доходит совсем, уведомления приходят только пока жив процесс. Сервер смотрит на api_id, с которым входили: после смены api_id нужно выйти и войти заново. Проект Firebase Telegram для своей сборки не годится: его ключ пускает только их пакеты (403).

## Файлы

- `personal.sh [--no-release]`: полный цикл. С `--no-release` только собирает и печатает путь к APK.
- `build.sh <пакет> [gradle-задача]`: сборка текущего worktree своей подписью под другой applicationId. Годится и для тестовых сборок PR (пакет `fork.risin42.nagramx.test`).
- `test/`: оверлей для пакета `.test`, его подключает `build.sh`. Имя «XF Test», оранжевая иконка, без уведомлений, пушей и автозапуска.
- `test-quiet.sh`: усыпить `.test` на телефоне (force-stop и bucket restricted) после установки и каждой проверки.
- `branches`: наши ветки, которые XF ещё не влила.
- `com.oviron.nagramxf-personal.plist`: запуск `personal.sh` каждый день в 06:00, лог последнего запуска в `~/Library/Logs/nagramxf-personal.log`. Ставится копией в `~/Library/LaunchAgents` и `launchctl bootstrap gui/$(id -u) <plist>`.

## Obtainium

Запись создаёт `mods.py obtainium nagramxf` из `~/cl/projects/android-mods` (фильтр `^NagramXF-.*\.apk$`, тег сравнивается с versionName как есть). Репозиторий приватный, а GitHub-токен в Obtainium один на все записи: этот репозиторий должен входить в его fine-grained доступ (Contents: read). Без доступа запись показывает «Не удалось найти подходящий выпуск».
