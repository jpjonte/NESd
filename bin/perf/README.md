# Performance tools

Performance benchmarks for the emulator core. Each benchmark is an AOT
release build running the 14 ROMs in `suite.json`. It runs 60 warmup frames and 
1200 measured frames, launched 3 times per commit.

Results are stored in the local `perf-data` branch and are plotted by commit.

Requirements: `fvm`, `jq`, `perl`. `adb` for Android.

Linux also needs Flutter's Linux build dependencies (`clang`, `cmake`,
`ninja-build`, `pkg-config`, `libgtk-3-dev`), plus `lld` and `llvm` for the Flutter
versions whose native-asset builds need them.

## ROMs

`suite.json` lists ROM paths relative to the repository root. Only the two
test ROMs are in the repository. To use your own ROMs, write a suite file in the
same format (paths may be absolute) and set it with `NESD_PERF_SUITE`.

## Benchmark a commit (macOS, Linux)

    bin/perf/benchmark_commit.sh [--force] [<rev>]

Builds `<rev>` (default `origin/main`) in a temporary worktree, runs the suite, records
the points, and then regenerates and opens the chart. A commit already recorded 
for the machine is skipped unless `--force` is set.

On Linux without a display, the app runs under `Xvfb`, recorded as
`display=xvfb`.

- `NESD_PERF_MACHINE`: machine name stored with the points (default: the CPU name)
- `NESD_PERF_SUITE`: suite file (default: `bin/perf/suite.json`)
- `NESD_PERF_RUNS`: launches per commit (default: `runs` in the suite)
- `NESD_PERF_TIMEOUT`: seconds allowed per launch (default 900)

## Benchmark an Android device

    bin/perf/device_benchmark.sh [--force] [--no-pin] [-s <serial>] [<rev>]

Runs a release build on an attached device. The device model is the machine
name.

Pinning the CPU frequency makes runs comparable. It needs root and a profile for
the device model in `devices.json`. Without either, or with `--no-pin`, the run
is unpinned and recorded as `cpu_freq=unpinned`.

The APK is signed with `packages/nesd/android/key.properties` if present,
otherwise with the Android debug key. If the installed dev app has another
signature, uninstall it first.

`NESD_PERF_SUITE`, `NESD_PERF_RUNS` and `NESD_PERF_TIMEOUT` apply.

## Results

Results are stored in `results.jsonl` in the `perf-data` branch as one row per 
ROM and launch. The branch is checked out as a worktree at 
`bin/perf/results/perf-data` by default. If there is no local `perf-data`
branch, it starts from `origin/perf-data` when that exists.

`prune.dart` lists or deletes a commit's rows in that file.

## Chart

    fvm dart run bin/perf/plot.dart [--ref origin/main] [--out <file>]

Writes `bin/perf/results/chart.html`. The benchmark scripts call it themselves.

A change in the recorded setup (Flutter minor version, OS version, CPU pin,
display, harness) starts a new line segment.

## Backfill older commits

    bin/perf/backfill.sh [--force] (--tags | --all | <rev>...)

Benchmarks old commits and regenerates the chart once at the end. With `--tags`,
it benchmarks every release tag on `main`. With `--all`, it benchmarks every
commit on `main`'s first-parent history that changes emulator code. Commits
already recorded for the machine are skipped.
