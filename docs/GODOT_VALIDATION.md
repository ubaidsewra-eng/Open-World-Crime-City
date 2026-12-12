# Godot 4.3 validation without paid GitHub Actions

This repository includes a repeatable local validation script. You do **not** need GitHub Premium, a paid runner, or a larger Actions budget to work on the game source.

## Requirements

- Godot **4.3.x** (standard build; .NET is not required).
- Bash-compatible shell.
- A local clone of this repository.

## Run the complete validation suite

Open a terminal in the repository root and run:

```bash
GODOT_BIN=godot bash tools/validate-godot.sh
```

The script verifies the engine version, imports the project, starts the main scene headlessly, and runs all 16 configured regression audits. It stops on the first failing check and writes command output to `.validation-logs/`.

If your Godot executable is named `godot4`, use:

```bash
GODOT_BIN=godot4 bash tools/validate-godot.sh
```

### Windows

Use Git Bash or WSL, open the repository folder, and run the same Bash command. If Godot is not on PATH, set `GODOT_BIN` to the executable path. In Git Bash, for example:

```bash
GODOT_BIN="/c/Program Files/Godot/Godot_v4.3-stable_win64.exe" bash tools/validate-godot.sh
```

Adjust the path to match the installed executable.

## Optional Docker route

If Docker is already installed, run:

```bash
docker run --rm -v "$PWD:/project" -w /project barichello/godot-ci:4.3 bash tools/validate-godot.sh
```

Docker is optional; installing it is not required if Godot 4.3 is already available locally.

## GitHub Actions status and limits

The repository's workflows request GitHub-hosted runners. The account currently has the Actions product budget set to **$0.00 with Usage blocked**, and the runner jobs have been rejected before their first step. This is an account billing/budget restriction, not a reason to delete repositories and not evidence of a game-code failure.

No budget, payment method, repository, or workflow has been changed to bypass that restriction. Continue source work normally; use local validation when an environment with Godot 4.3 is available.

## How to report results honestly

- A successful script run means the listed headless checks passed in that local environment.
- A failed script run must be diagnosed from its corresponding `.validation-logs/*.log` output.
- A workflow that fails before its first step has **not** run Godot.
- Headless checks do not replace visual play testing, Android export/install checks, or physical-device performance testing.
