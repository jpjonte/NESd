# Performance tools

Performance benchmarks for the emulator core. Each benchmark is an AOT
release build running the 14 ROMs in `suite.json`. It runs 60 warmup frames and 
1200 measured frames, launched 3 times per commit.

Results are stored in the local `perf-data` branch and are plotted by commit.

Requirements: `fvm`, `jq` and `perl`; `adb` for Android. Linux also needs
Flutter's Linux build dependencies (`clang`, `cmake`, `ninja-build`,
`pkg-config`, `libgtk-3-dev`).

## ROMs

`suite.json` lists ROM paths relative to the repository root. Only the two
test ROMs are in the repository; the other ROMs are skipped with a warning if
they are missing. To use your own ROMs, write a suite file in the same format
(paths may be absolute) and set `NESD_PERF_SUITE` to it. Keep the labels
stable: each label is one series on the chart.

## Benchmark a commit (macOS, Linux)

    bin/perf/benchmark_commit.sh [--force] [<rev>]

Builds `<rev>` (default `origin/main`) in a temporary worktree, runs the suite, records
the points, and then regenerates and opens the chart. A commit already recorded 
for the machine is skipped unless `--force` is set.

On Linux without a display (`DISPLAY` and `WAYLAND_DISPLAY` unset), the app
runs under `Xvfb`, recorded as `display=xvfb`. The OS version is recorded as
the distribution and its version, e.g. `ubuntu-24.04`.

- `NESD_PERF_MACHINE`: machine name stored with the points (default: the CPU
  name, e.g. `Apple M1 Pro`)
- `NESD_PERF_SUITE`: suite file (default: `bin/perf/suite.json`)
- `NESD_PERF_RUNS`: launches per commit (default: `runs` in the suite)
- `NESD_PERF_TIMEOUT`: seconds allowed per launch (default 900)

## Benchmark an Android device

    bin/perf/device_benchmark.sh [--force] [--no-pin] [-s <serial>] [<rev>]

Runs a release build on an attached device. The device model is the machine
name.

Pinning the CPU frequency makes runs comparable. It needs root (`adb root` or
`su`) and a profile for the device model in `devices.json`: the cpufreq policy
of the cluster to pin and a frequency the device sustains without throttling.
Without either, or with `--no-pin`, the run is unpinned and recorded as
`cpu_freq=unpinned`, a separate series.

The APK is signed with `packages/nesd/android/key.properties` if present,
otherwise with the Android debug key. If the installed dev app has another
signature, uninstall it first.

`NESD_PERF_SUITE`, `NESD_PERF_RUNS` and `NESD_PERF_TIMEOUT` apply.

## Where the data lives

Results are stored in `results.jsonl` in the `perf-data` branch as one row per 
ROM and launch. The branch is checked out as a worktree at 
`bin/perf/results/perf-data` by default. The scripts commit there but never 
push. If there is no local `perf-data` branch, it starts from `origin/perf-data`
when that exists.

`prune.dart` lists or deletes a commit's rows in that file.

## Chart

    fvm dart run bin/perf/plot.dart [--ref origin/main] [--out <file>]

Writes `bin/perf/results/chart.html`. The benchmark scripts call it themselves.
Clicking a point opens the commit on the `origin` remote's host.

## Known limit

For now, only commits that contain the benchmark code can be benchmarked.
