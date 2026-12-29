#!/bin/bash
set -e
source "$(dirname "$0")/_common.sh"
app="$PROJ/build/BioShockInfiniteRecomp.app/Contents/MacOS/BioShock3"
if [ ! -x "$app" ] || [ ! -f "$GAME/GameData/XGame/Config/DefaultEngine.ini" ]; then
    echo "Missing app or original game data. Run setup.sh and build_app.sh first." >&2
    exit 1
fi
deps=$(otool -L "$app")
if grep -Fq 'OpenGL.framework/' <<< "$deps"; then
    echo "This bundle still links OpenGL. Rebuild with the native Metal framework." >&2
    exit 1
fi
mkdir -p logs
log="$PROJ/logs/native-$(date +%Y-%m-%d_%H-%M-%S)-$$.log"
echo "Logging to $log"
export RT32_HUD="${RT32_HUD:-1}"
export RT32_METAL_STATS="${RT32_METAL_STATS:-1}"
"$app" "$PROJ/orig.bin" "$GAME/Resources" >"$log" 2>&1 || {
    code=$?
    tail -25 "$log" >&2
    exit "$code"
}
