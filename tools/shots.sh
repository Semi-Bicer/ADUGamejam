#!/usr/bin/env bash
# Oyunu gerçek tuş olaylarıyla görünmez bir ekranda oynar ve görüntü alır. Kullanım: tools/shots.sh <çıktı klasörü>
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
godot="${GODOT:-$HOME/dev/gamedev/Godot/Godot_v4.6.1-stable_linux.x86_64/Godot_v4.6.1-stable_linux.x86_64}"
mkdir -p "$1"; out="$(cd "$1" && pwd)"
socket="adu-shots-$$"
dbus-run-session -- kwin_wayland --virtual --width 1280 --height 720 --no-lockscreen --socket "$socket" >/dev/null 2>&1 &
kwin=$!
trap 'pkill -f -- "--socket $socket\b" 2>/dev/null || true; kill "$kwin" 2>/dev/null || true' EXIT
for _ in $(seq 50); do [ -S "$XDG_RUNTIME_DIR/$socket" ] && break; sleep 0.1; done
WAYLAND_DISPLAY="$socket" timeout -k 2 90 "$godot" --display-driver wayland --audio-driver Dummy --path "$project" \
	--resolution 1280x720 --fixed-fps 60 --disable-vsync -s res://tools/shots.gd -- "$out" >"$out/log.txt" 2>&1 || true
grep -E 'SORUN|BITTI|ERROR|kesim|tasinan' "$out/log.txt" || { tail -20 "$out/log.txt"; exit 1; }
