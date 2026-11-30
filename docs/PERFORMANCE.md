# Performance

## Budgets

| Budget | Value | How it is checked |
|---|---|---|
| Cold start to first frame of the shell | at most 10% above the baseline below | `startup_metrics.dart`, profile build, the reference Android device |
| Effect of enabling a module on cold start | none | the same measurement with the module flag on and off |
| Frame time while scrolling Home, News, a module list | 99th percentile of build plus raster at most 16 ms | `addTimingsCallback`, profile build |
| Work at startup per module | zero network calls, zero storage reads, no controller created | a widget test with counting fakes |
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

The size check sums the compressed entries of the arm64 APK. While the baseline is the `0`
sentinel, the `size` job fails after printing `apkDownloadBytes=<n>`. Write that number with the
date and the `pubspec.yaml` version into `scripts/size_baseline.txt` (the format
`./scripts/check_size_budget.sh --record` writes) and commit it. Record the first baseline before
marking `size` a required check. Commit an intentional increase in the same pull request and
explain it in the commit.
