#!/usr/bin/env bash
# Emulator proof for issue #100 item 6: a RELEASE build launched in Arabic and in English,
# with a screenshot and a UI dump for each, before any APK leaves this repo.
set -uo pipefail

PKG=com.roidnet.ccnaprep
APK=build/app/outputs/flutter-apk/app-release.apk
OUT=build/proof
fail=0

mkdir -p "$OUT"
[ -f "$APK" ] || { echo "PROOF FAIL: $APK missing — the release build produced no APK"; exit 1; }
echo "APK size: $(stat -c%s "$APK") bytes"

adb root >/dev/null 2>&1 || echo "note: adb root unavailable, continuing without it"
adb wait-for-device

wait_boot() {
  for _ in $(seq 1 80); do
    [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ] && return 0
    sleep 3
  done
  return 1
}

set_locale() {
  adb shell "setprop persist.sys.locale $1" >/dev/null 2>&1
  adb shell "setprop ctl.restart zygote" >/dev/null 2>&1
  adb wait-for-device
  wait_boot || { echo "PROOF FAIL: emulator did not come back after locale $1"; return 1; }
  sleep 8
}

shoot() { # $1 label, $2 expected script: arabic|latin
  adb shell am force-stop "$PKG" >/dev/null 2>&1
  adb logcat -c >/dev/null 2>&1 || true
  # A zygote restart leaves the package manager briefly unable to resolve the activity,
  # so wait until it can see the package before blaming the app for not starting.
  for _ in $(seq 1 30); do
    [ -n "$(adb shell pm path "$PKG" 2>/dev/null | tr -d '\r')" ] && break
    sleep 2
  done
  for attempt in 1 2 3; do
    adb shell am start -W -n "$PKG/.MainActivity" > "$OUT/$1.start.txt" 2>&1
    sleep 10
    [ -n "$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r')" ] && break
    echo "$1 launch attempt $attempt did not leave the app running"
    sleep 5
  done
  sleep 3

  # The app has to be the app. A launcher screenshot with Arabic text on it is not proof,
  # so the package has to be alive and focused before anything is captured.
  pid=$(adb shell pidof "$PKG" 2>/dev/null | tr -d '\r')
  focus=$(adb shell dumpsys window 2>/dev/null | grep -E 'mCurrentFocus|mFocusedApp' | tr -d '\r')
  printf '%s\n' "$focus" > "$OUT/$1.focus.txt"
  echo "$1 pid: ${pid:-none} | focus: $(printf '%s' "$focus" | head -1)"
  if [ -z "$pid" ]; then
    echo "PROOF FAIL: $1 — the app process is not running after launch"
    adb logcat -d > "$OUT/$1.logcat.txt" 2>/dev/null || true
    adb logcat -d -b crash > "$OUT/$1.crash.txt" 2>/dev/null || true
    adb shell dumpsys dropbox --print data_app_crash > "$OUT/$1.dropbox.txt" 2>/dev/null || true
    adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null
    fail=1
    return
  fi
  case "$focus" in
    *"$PKG"*) ;;
    *) echo "PROOF FAIL: $1 — the focused window is not $PKG"
       adb logcat -d > "$OUT/$1.logcat.txt" 2>/dev/null || true
       adb logcat -d -b crash > "$OUT/$1.crash.txt" 2>/dev/null || true
       adb shell dumpsys dropbox --print data_app_crash > "$OUT/$1.dropbox.txt" 2>/dev/null || true
       fail=1
       return ;;
  esac

  adb exec-out screencap -p > "$OUT/$1.png" 2>/dev/null
  adb shell uiautomator dump /sdcard/window_dump.xml >/dev/null 2>&1
  adb pull /sdcard/window_dump.xml "$OUT/$1.ui.xml" >/dev/null 2>&1
  size=$(stat -c%s "$OUT/$1.png" 2>/dev/null || echo 0)
  echo "$1 screenshot: $size bytes"
  [ "$size" -gt 20000 ] || { echo "PROOF FAIL: $1 screenshot is only $size bytes"; fail=1; }
  grep -q "package=\"$PKG\"" "$OUT/$1.ui.xml" 2>/dev/null \
    || { echo "PROOF FAIL: $1 UI dump is not the app"; fail=1; }
  if [ "$2" = arabic ]; then
    grep -qP '[\x{0600}-\x{06FF}]' "$OUT/$1.ui.xml" 2>/dev/null \
      || { echo "PROOF FAIL: no Arabic text in the $1 UI dump"; fail=1; }
  else
    grep -qE '[A-Za-z]{4,}' "$OUT/$1.ui.xml" 2>/dev/null \
      || { echo "PROOF FAIL: no Latin text in the $1 UI dump"; fail=1; }
  fi
}

set_locale ar-SA
adb install -r -t "$APK" || { echo "PROOF FAIL: release APK did not install"; exit 1; }
adb shell pm clear "$PKG" >/dev/null 2>&1
shoot 01-release-arabic arabic

set_locale en-US
adb install -r -t "$APK" >/dev/null 2>&1 || true
adb shell pm clear "$PKG" >/dev/null 2>&1
shoot 02-release-english latin

[ "$fail" -eq 0 ] && echo "PROOF OK: release build launched in Arabic and English; screenshots and UI dumps in $OUT"
exit "$fail"
