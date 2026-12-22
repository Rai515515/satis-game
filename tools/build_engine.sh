#!/usr/bin/env bash
# Rebuilds tools/web_template.zip, a slim Godot web engine (about half the stock download).
# Needs: emscripten 4.0.11 active (emsdk), scons, and ~30 minutes.
set -e
cd "$(dirname "$0")"
here=$PWD
work=$(mktemp -d)
cd "$work"
curl -sSfLO https://github.com/godotengine/godot/releases/download/4.7.2-stable/godot-4.7.2-stable.tar.xz
tar xf godot-4.7.2-stable.tar.xz
cd godot-4.7.2-stable
scons platform=web target=template_release profile="$here/engine_profile.py" -j"$(nproc)"
cp bin/godot.web.template_release.wasm32.nothreads.zip "$here/web_template.zip"
