#!/usr/bin/env bash
# Fails on any failed check or any engine error.
cd "$(dirname "$0")/.." || exit 1
GODOT="${GODOT:-godot}"
log=$(mktemp)
"$GODOT" --headless --path . --import >"$log" 2>&1
if grep -E "SCRIPT ERROR|^ERROR|Parse Error" "$log"; then echo "IMPORT FAILED"; exit 1; fi
timeout 1500 "$GODOT" --headless --fixed-fps 60 --path . -s tests/autotest.gd >"$log" 2>&1
code=$?
cat "$log"
if [ $code -ne 0 ]; then echo "TESTS FAILED (exit $code)"; exit 1; fi
if grep -E "SCRIPT ERROR|^ERROR|Parse Error" "$log"; then echo "ENGINE ERRORS FOUND"; exit 1; fi
