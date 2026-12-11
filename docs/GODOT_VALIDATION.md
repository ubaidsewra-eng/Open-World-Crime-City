# Godot 4.3 validation environment

The project uses a pinned Godot 4.3 CI image so the engine version does not depend on a separate installer action.

## Run all checks locally with Docker

From the repository root:

```bash
docker run --rm \
  -v "$PWD:/project" \
  -w /project \
  barichello/godot-ci:4.3 \
  bash tools/validate-godot.sh
```

The validation script checks the engine version, imports the editor project, starts the main scene in headless mode, and runs the project regression audits. Logs are written to `.validation-logs/`.

## Run with a locally installed Godot 4.3

```bash
GODOT_BIN=godot bash tools/validate-godot.sh
```

The executable must report a 4.3.x version. A different major/minor engine version is rejected to avoid false results.

## GitHub Actions

Both Godot workflows use `barichello/godot-ci:4.3` on `ubuntu-24.04` and call the same validation script. This removes duplicated install logic and makes the two workflows use the same engine environment. Each workflow uploads its logs even when validation fails.

## Important limitation

A workflow that fails before its first step has not run Godot and has not tested project code. If GitHub cannot allocate a hosted runner, the workflow must be retried or run locally with Docker. A successful workflow is required before claiming the project passed engine validation.
