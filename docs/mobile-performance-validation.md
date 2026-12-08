# Mobile performance validation

This checklist separates automated project checks from measurements that require an Android device. Do not report a device result until the build has actually been installed and measured.

## Automated checks

Run the Godot 4.3 validation workflow and the mobile performance audit:

```sh
godot --headless --editor --path . --quit
godot --headless --path . --script res://tests/mobile_performance_audit.gd
```

The adaptive quality manager only changes `MultiMeshInstance3D` nodes in the `adaptive_visual_batches` group. Do not add gameplay actors, collision geometry, navigation, mission objects, or save-state nodes to that group.

## Adaptive quality behavior

- The manager samples elapsed frame time over a three-second window and derives average FPS from frame count divided by total frame time.
- Sustained FPS below 36 lowers decorative quality by one tier.
- Sustained FPS above 48 raises decorative quality by one tier.
- The 36–48 FPS band prevents rapid switching around a single threshold.
- Quality tiers retain 25%, 50%, 75%, or 100% of instances in managed decorative batches.
- These values are tuning thresholds, not a claim that any particular phone reaches a target frame rate.

## Android device test procedure

1. Export the same ARM64 debug APK used by the Android validation workflow.
2. Install it on the target phone and record the exact device model, Android version, renderer, APK commit SHA, and graphics settings.
3. Run a repeatable 10-minute route: city spawn, dense central streets, traffic, pedestrian crowd, rain, night lighting, and a police pursuit.
4. Record average FPS and 1% low FPS (or frame-time percentiles if available) for each scene.
5. Record peak memory, loading time, battery percentage change, and whether thermal throttling occurs.
6. Repeat once after the phone has cooled. Note crashes, freezes, missing touch input, and lifecycle problems after app background/resume.
7. Compare the same route and settings between builds. Do not compare unrelated routes or different graphics presets.

## Results record

| Field | Result |
|---|---|
| Device / chipset | Not measured |
| Android version | Not measured |
| Build commit / APK | Not measured |
| Renderer / preset | Not measured |
| Average FPS | Not measured |
| 1% low FPS | Not measured |
| Peak memory | Not measured |
| Loading time | Not measured |
| Battery change over 10 minutes | Not measured |
| Thermal throttling | Not measured |
| Background / resume | Not measured |

A successful headless audit or APK export does not prove Android installation, launch, sustained performance, thermal stability, or battery efficiency. Complete this record only from a real device run.
