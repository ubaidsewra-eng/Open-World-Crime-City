# Android device validation checklist

## Build artifact
The Android CI workflow runs on pushes to `main` that change project, scene, script, asset or workflow files. It first runs the complete Godot 4.3 import, headless startup and regression suite, then creates a **debug-only APK containing ARM64 and x86_64 builds** and performs an Android 14 x86_64 emulator install/launch smoke test. The APK is not a Play Store release build and uses a temporary CI debug key.

Download the `OpenWorldCrimeCity-Android-debug` artifact only from a successful **Android debug APK and emulator smoke test** workflow run. Emulator diagnostics are uploaded separately when available.

## Physical-device installation
1. Copy the APK to the Android phone.
2. Open it from Files and allow installation from that source when Android asks.
3. Install and launch **Open World Crime City**.
4. If Android reports a signature conflict from an older build, uninstall the older test build first. This removes that app's local save data; back up anything important first.
5. Test in landscape and portrait if supported by the device's orientation settings.

## FPS benchmark
Use the same route and test duration for each run:
- Close background apps and let the phone cool to room temperature.
- Run one 2-minute warm-up, then record a 5-minute gameplay sample.
- Repeat at least three times.
- Record average FPS, 1% low FPS if available, frame-time spikes, resolution/graphics settings, and battery percentage before/after.
- Test on foot, driving through dense traffic, and during police pursuit.
- Compare with adaptive visual quality enabled and disabled.

## Low-memory / lifecycle test
- Launch the game, play for 10 minutes, switch to another app for 60 seconds, then return.
- Repeat after opening several other apps to create memory pressure.
- Check for crash, black screen, lost touch input, missing world content, or lost save data.
- Force-stop and relaunch; verify cash, mission progress, vehicle tuning, and world state restore.
- Repeat with repeated background/foreground transitions.

## Battery and thermal test
- Start at a recorded battery percentage and note battery temperature if the phone exposes it.
- Play a fixed 20-minute route with screen brightness, network state, and graphics settings held constant.
- Record battery percentage and battery temperature at 0, 5, 10, 15, and 20 minutes.
- Repeat after the device has cooled. Do not run the test while charging.
- Stop if the device reports an overheating warning or becomes uncomfortably hot.

## Results to send back
Device model, Android version, game build/commit, each run's average FPS and lowest observed FPS, crashes or stutters, battery percentage change, temperature readings, and screenshots of any errors.

**Limitations:** Emulator success is only a packaging/startup check. It does not establish performance, thermal, battery, GPU-driver, or memory behavior on a physical phone. The CI debug signing key is temporary; do not use this APK as a public release.
