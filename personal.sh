#!/bin/sh
# Личная сборка NagramXF: ветка personal = upstream/canary + наши ветки из файла branches,
# release-APK своей подписью и релиз в приватном репо, за которым следит Obtainium.
# personal.sh [--no-release]: релиз выходит, только если состав сборки изменился.
set -eu
HERE=$(cd "$(dirname "$0")" && pwd)
MAIN=/Users/oviron/Developer/fork/NagramXF     # клон XF: upstream = Keeperorowner, origin = oviron
WT=/Users/oviron/Developer/fork/NagramXF-build # worktree MAIN, в котором идёт сборка
GH=oviron/NagramXF-personal
PKG=fork.risin42.nagramx.dev
RELEASE=1
[ "${1:-}" = --no-release ] && RELEASE=0

say() {
  echo "personal: $1"
  osascript -e "display notification \"$1\" with title \"NagramXF personal\"" 2>/dev/null || true
}
trap '[ $? = 0 ] || say "сборка остановилась, см. вывод"' EXIT

git -C "$MAIN" fetch -q upstream canary
git -C "$MAIN" fetch -q --prune origin
cd "$WT"
git checkout -q -f -B personal upstream/canary
CODE=$(sed -n 's/^APP_VERSION_CODE=//p' gradle.properties)
NOTES="upstream/canary $(git rev-parse --short=9 HEAD), Telegram $(sed -n 's/^APP_VERSION_NAME=//p' gradle.properties) ($CODE)"

# Ветки update/<код Telegram> несут наше слияние Telegram, пока XF его не сделала сама.
while read -r b; do
  case $b in '' | '#'*) continue ;; esac
  case $b in update/*) if [ "${b#update/}" -le "$CODE" ]; then
    echo "personal: XF уже на Telegram $CODE, $b не нужна, убрать из branches"; continue
  fi ;; esac
  if git merge-base --is-ancestor "origin/$b" HEAD; then
    echo "personal: $b уже в canary, убрать из branches"; continue
  fi
  git merge -q --no-ff --no-edit "origin/$b" || { git merge --abort; say "конфликт при слиянии $b"; exit 1; }
  NOTES="$NOTES
$b $(git rev-parse --short=9 "origin/$b")"
done < "$HERE/branches"

TG=$(gh api 'repos/DrKLO/Telegram/commits?per_page=30' \
  --jq '[.[] | select(.commit.message | startswith("update to")) | .commit.message | split("\n")[0]][0]')
TG_CODE=$(echo "$TG" | sed -n 's/.*(\([0-9]*\)).*/\1/p')
# Код после слияния веток: наша update/<код> уже несёт новый Telegram.
BUILD_CODE=$(sed -n 's/^APP_VERSION_CODE=//p' gradle.properties)
[ -n "$TG_CODE" ] && [ "$TG_CODE" -gt "$BUILD_CODE" ] && say "в DrKLO/Telegram $TG, а сборка на $BUILD_CODE: нужна ветка update/$TG_CODE"

# Хеш состава сборки: дерево кода плюс api_id, с которым build.sh собирает APK.
TREE=$(git rev-parse 'HEAD^{tree}')
API_ID=$(sed -n 's/^TELEGRAM_APP_ID=//p' "$MAIN/.meta/xf-api.properties")
[ -n "$API_ID" ] || { say "нет TELEGRAM_APP_ID в $MAIN/.meta/xf-api.properties"; exit 1; }
ID=$(printf '%s api_id=%s\n' "$TREE" "$API_ID" | git hash-object --stdin)
VER=$(sed -n 's/^APP_VERSION_NAME=//p' gradle.properties)-$(echo "$ID" | cut -c1-7)
if [ $RELEASE = 1 ] && gh release view "$VER" -R "$GH" >/dev/null 2>&1; then
  echo "personal: $VER уже выпущена"; exit 0
fi

git submodule update -q --init --recursive --depth 1 --jobs 8
rm -rf /Users/oviron/Developer/fork/NagramXF-build/TMessagesProj/build/outputs/apk/normal/release
COMMIT_ID=$ID "$HERE/build.sh" "$PKG" assembleNormalRelease
./gradlew -q --stop
set -- TMessagesProj/build/outputs/apk/normal/release/*.apk
[ $# = 1 ] && [ -f "$1" ] || { say "ожидался один APK, найдено: $*"; exit 1; }
APK=$WT/$1

if [ $RELEASE = 0 ]; then echo "personal: $VER собрана: $APK"; exit 0; fi
gh release create "$VER" "$APK" -R "$GH" --target main --title "$VER" --notes "$NOTES"
say "выпущена $VER"
