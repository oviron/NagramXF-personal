#!/bin/sh
# Сборка NagramXF своей подписью из текущего worktree: build.sh <пакет> [gradle-задача].
# Ключ и пароль лежат только локально (SIGN), наружу не уходят.
# api_id и hash берутся из сборки XF (API): Telegram шлёт FCM через проект Firebase,
# привязанный к api_id, и только с api_id XF он совпадает с google-services.json XF.
set -eu
SIGN=/Users/oviron/Developer/fork/NagramXF/.meta/dev-signing/signing.properties
API=/Users/oviron/Developer/fork/NagramXF/.meta/xf-api.properties
PKG=$1
TASK=${2:-assembleNormalDebug}
HERE=$(cd "$(dirname "$0")" && pwd)
# .test — отдельная тихая сборка: своё имя и иконка, без уведомлений, пушей и автозапуска.
INIT=
case $PKG in *.test) INIT=$HERE/test/init.gradle ;; esac
REPO=$(git rev-parse --show-toplevel)
GS=$REPO/TMessagesProj/google-services.json
cd "$REPO"

# Плагину google-services нужен клиент под пакет; файл возвращается на выходе.
cp "$GS" "$GS.orig"
trap 'mv "$GS.orig" "$GS"' EXIT
python3 -I - "$GS" "$PKG" <<'PY'
import copy, json, sys
path, pkg = sys.argv[1:]
d = json.load(open(path))
if all(c['client_info']['android_client_info']['package_name'] != pkg for c in d['client']):
    c = copy.deepcopy(d['client'][0])
    c['client_info']['android_client_info']['package_name'] = pkg
    d['client'].append(c)
    json.dump(d, open(path, 'w'), indent=2)
PY

prop() { sed -n "s/^$1=//p" "$SIGN"; }
LOCAL_PROPERTIES=$(base64 < "$API" | tr -d '\n')
export LOCAL_PROPERTIES
export JAVA_HOME=/opt/homebrew/opt/openjdk@21
export ANDROID_HOME="$HOME/Library/Android/sdk"
export NATIVE_TARGET=arm64-v8a
./gradlew ${INIT:+-I "$INIT"} "TMessagesProj:$TASK" \
  -PAPP_PACKAGE="$PKG" \
  -Pandroid.injected.signing.store.file="$(prop storeFile)" \
  -Pandroid.injected.signing.store.password="$(prop password)" \
  -Pandroid.injected.signing.key.alias="$(prop alias)" \
  -Pandroid.injected.signing.key.password="$(prop password)"
