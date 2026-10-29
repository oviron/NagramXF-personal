#!/bin/sh
# Усыпить пакет .test на телефоне: после установки и после каждой проверки.
# Остановленное приложение не получает широковещательных событий, пока его не откроют руками,
# а bucket restricted режет задания и будильники. Остальное убрано в сборке (test/).
set -eu
PKG=fork.risin42.nagramx.test
for s in $(adb devices | awk 'NR > 1 && $2 == "device" { print $1 }'); do
  [ "$(adb -s "$s" shell getprop ro.product.model)" = CPH2747 ] && SERIAL=$s && break
done
[ -n "${SERIAL:-}" ] || { echo "test-quiet: телефон CPH2747 не подключён"; exit 1; }
adb -s "$SERIAL" shell am set-standby-bucket "$PKG" restricted
adb -s "$SERIAL" shell am force-stop "$PKG"
echo "test-quiet: $PKG остановлен, bucket $(adb -s "$SERIAL" shell am get-standby-bucket "$PKG")"
