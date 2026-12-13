#!/usr/bin/env bash
# 写真の画像は data/assets に置き、FDL のアセットとして上げる（fdl commit --assets）。フォルダが無いと止まるので先に作る
mkdir -p data/assets
export FDL_ASSETS="${FDL_ASSETS:-$PWD/data/assets}"
exec "$(dirname "$0")/../shared/scripts/build-fdl.sh" "$@"
