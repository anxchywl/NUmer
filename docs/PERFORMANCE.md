# Performance

## Budgets

| Budget | Value | How it is checked |
|---|---|---|
| Cold start to first frame of the shell | at most 10% above the baseline below | `startup_metrics.dart`, profile build, the reference Android device |
| Effect of enabling a module on cold start | none | the same measurement with the module flag on and off |
| Frame time while scrolling Home, a module list | 99th percentile of build plus raster at most 16 ms | `addTimingsCallback`, profile build |
| Launch picture | nothing before the first frame; Home delayed by at most 0.9 s when ready at once and 0.8 s otherwise; recording a frame under 8 ms in tests | `test/app/launch/launch_timeline_test.dart`, `test/app/launch/sky_cost_test.dart` |
| Work at startup per module | zero network calls, zero storage reads, no controller created; the Marketplace widget reads its offers only while it is on Home | a widget test with counting fakes |
| Download size added by one module | at most 1.0 MB on the arm64 release download | `scripts/measure_size.sh` before and after the mount, in the task report |
| Arm64 release download size | at most 1,048,576 bytes (1.0 MB) above the recorded baseline | CI runs `scripts/check_size_budget.sh` |
| Reaction to a tap | visible within 100 ms | review; optimistic update or the button's loading state |
| A wait longer than 1 s | shows a skeleton or cached content | review |

## Baseline

| Measure | Value | Device | Date | App version |
|---|---|---|---|---|
| Cold start (ms) | not measured | not measured | not measured | not measured |
| APK download size (bytes) | [`scripts/size_baseline.txt`](../scripts/size_baseline.txt) | Ubuntu CI, Flutter 3.38.5 | baseline file | baseline file |

The reference device is a Samsung Galaxy S23. For cold start, take the median of three runs:

```bash
./scripts/measure_startup.sh <device id>
```

The launch picture draws up to about 9,400 stars as one `drawRawAtlas` call from reused
buffers, plus one small image for the gas and two gradients; no custom shader. The first frame is
one flat colour. The galaxy is computed in an isolate at every start. The Dart part of a frame, compiled ahead of time with the engine calls stubbed, took a
median of at most 0.25 ms on the development Mac (2026-12-23). Its raster time on a phone is not
measured yet; check it with `addTimingsCallback` in a profile build on the reference device.

A character avatar is about 150 paths. The live ones repaint alone, at most 30 times a second; the
parts are about 27 KB compressed. Its frame time on a phone is not measured yet.

The stars of the streak repaint alone in two layers, at most 30 times a second, and stop on tabs
and pages that are not in front.

The size check sums the compressed entries of the arm64 APK. While the baseline is the `0`
sentinel, the `size` job fails after printing `apkDownloadBytes=<n>`. Write that number with the
date and the `pubspec.yaml` version into `scripts/size_baseline.txt` (the format
`./scripts/check_size_budget.sh --record` writes) and commit it. Record the first baseline before
marking `size` a required check. Commit an intentional increase in the same pull request and
explain it in the commit.
