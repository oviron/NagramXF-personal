#!/bin/sh
# Сборка NagramXF своей подписью из текущего worktree: build.sh <пакет> [gradle-задача].
# Ключ и пароль лежат только локально (SIGN), наружу не уходят.
set -eu
SIGN=/Users/oviron/Developer/fork/NagramXF/.meta/dev-signing/signing.properties
PKG=$1
TASK=${2:-assembleNormalDebug}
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
export JAVA_HOME=/opt/homebrew/opt/openjdk@21
export ANDROID_HOME="$HOME/Library/Android/sdk"
export NATIVE_TARGET=arm64-v8a
./gradlew "TMessagesProj:$TASK" \
  -PAPP_PACKAGE="$PKG" \
  -Pandroid.injected.signing.store.file="$(prop storeFile)" \
  -Pandroid.injected.signing.store.password="$(prop password)" \
  -Pandroid.injected.signing.key.alias="$(prop alias)" \
  -Pandroid.injected.signing.key.password="$(prop password)"
