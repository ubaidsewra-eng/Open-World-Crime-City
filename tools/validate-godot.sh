#!/usr/bin/env bash
# Reproducible headless validation for Open World Crime City (Godot 4.3).
set -Eeuo pipefail

GODOT_BIN="${GODOT_BIN:-godot}"
if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot executable not found: $GODOT_BIN" >&2
  exit 127
fi

VERSION="$("$GODOT_BIN" --version)"
echo "Godot version: $VERSION"
case "$VERSION" in
  4.3*) ;;
  *)
    echo "ERROR: Expected Godot 4.3.x, found $VERSION" >&2
    exit 2
    ;;
esac

mkdir -p .validation-logs
run_checked() {
  local label="$1"
  shift
  local log_file=".validation-logs/${label//[^a-zA-Z0-9_-]/_}.log"
  echo
  echo "===== $label ====="
  if ! "$@" 2>&1 | tee "$log_file"; then
    echo "FAILED: $label (command returned non-zero)" >&2
    return 1
  fi
  # Godot 4.3's headless dummy renderer emits this known null-mesh diagnostic
  # while tearing down the scene. It is not a script/scene startup failure; keep
  # every other engine error fatal so real regressions are still caught.
  if [[ "$label" == "headless-game-smoke" ]]; then
    if grep -E 'SCRIPT ERROR:|Parse Error:|Compile Error:|Failed to load script|ERROR:' "$log_file" | grep -Fv 'ERROR: Parameter "m" is null.'; then
      echo "FAILED: $label (engine error detected)" >&2
      return 1
    fi
  elif grep -E 'SCRIPT ERROR:|Parse Error:|Compile Error:|Failed to load script|ERROR:' "$log_file"; then
    echo "FAILED: $label (engine error detected)" >&2
    return 1
  fi
  echo "PASSED: $label"
}

run_checked "editor-import" "$GODOT_BIN" --headless --editor --path . --quit
run_checked "headless-game-smoke" "$GODOT_BIN" --headless --path . --quit-after 5

AUDITS=(
  tests/map_audit.gd
  tests/gameplay_audit.gd
  tests/achievement_audit.gd
  tests/side_job_career_audit.gd
  tests/world_activity_career_audit.gd
  tests/faction_system_audit.gd
  tests/mission_checkpoint_audit.gd
  tests/mission_campaign_records_audit.gd
  tests/mission_heist_branch_audit.gd
  tests/mobile_performance_audit.gd
  tests/async_save_audit.gd
  tests/fleet_audit.gd
  tests/save_data_guard_audit.gd
  tests/integration_release_audit.gd
  tests/graphics_asset_audit.gd
  tests/player_character_audit.gd
)

for audit in "${AUDITS[@]}"; do
  if [[ ! -f "$audit" ]]; then
    echo "ERROR: Required audit is missing: $audit" >&2
    exit 3
  fi
  run_checked "${audit%.gd}" "$GODOT_BIN" --headless --path . --script "res://$audit"
done

echo
echo "ALL GODOT 4.3 VALIDATION CHECKS PASSED."
