#!/usr/bin/env bash
set -euo pipefail

ERRORS=0

check_forbidden() {
  local dir="$1"
  local pattern="$2"
  local message="$3"

  if [ -d "$dir" ]; then
    if grep -rnE "$pattern" "$dir"; then
      echo "LAYER VIOLATION: $message"
      ERRORS=$((ERRORS + 1))
    fi
  fi
}

check_forbidden "lib/core" "import ['\"].*features/" "core must not import features"
check_forbidden "lib/features" "import ['\"].*/ui/.*data/" "ui must not import data"

for feature_dir in lib/features/*; do
  [ -d "$feature_dir" ] || continue

  check_forbidden "$feature_dir/models" "import ['\"].*/(data|state|ui)/" "models must not import data, state, or ui"
  check_forbidden "$feature_dir/models" "import ['\"]package:flutter/" "models must remain pure Dart"
  check_forbidden "$feature_dir/data" "import ['\"].*/(state|ui)/" "data must not import state or ui"
  check_forbidden "$feature_dir/state" "import ['\"].*/ui/" "state must not import ui"
  check_forbidden "$feature_dir/ui" "import ['\"].*/data/" "ui must not import data directly"
  check_forbidden "$feature_dir/ui" "import ['\"].*core/network/" "ui must not import core/network directly"
  check_forbidden "$feature_dir/ui" "import ['\"].*core/storage/" "ui must not import core/storage directly"
done

if [ "$ERRORS" -ne 0 ]; then
  echo "Layer check failed with $ERRORS violation(s)."
  exit 1
fi

echo "Layer check passed: all dependencies respect clean boundaries."