# Performance tools

Performance benchmarks for the emulator core. Each benchmark is an AOT
release build running the 14 ROMs in `suite.json`. It runs 60 warmup frames and 
1200 measured frames, launched 3 times per commit.

Results are stored in the local `perf-data` branch and are plotted by commit.

## Benchmark a commit (macOS)

    bin/perf/benchmark_commit.sh [--force] [<rev>]

Builds `<rev>` (default `origin/main`) in a temporary worktree, runs the suite, records
the points, and then regenerates and opens the chart. A commit already recorded 
for the machine is skipped unless `--force` is set.

- `NESD_PERF_MACHINE`: machine name stored with the points
- `NESD_PERF_RUNS`: launches per commit (default: `runs` in `suite.json`)
- `NESD_PERF_TIMEOUT`: seconds allowed per launch (default 900)

## Benchmark an Android device

    bin/perf/device_benchmark.sh [--force] [-s <serial>] [<rev>]

Runs a release build on an attached device. The device model must be a key in 
`devices.json`, which defines the CPU cluster to pin, the frequency, and how to
get root.
`packages/nesd/android/key.properties` must be present.
`NESD_PERF_RUNS` and `NESD_PERF_TIMEOUT` apply.

## Where the data lives

Results are stored in `results.jsonl` in the `perf-data` branch as one row per 
ROM and launch. The branch is checked out as a worktree at 
`bin/perf/results/perf-data` by default. The scripts commit there but never 
push.

`prune.dart` lists or deletes a commit's rows in that file.

## Chart

    fvm dart run bin/perf/plot.dart [--ref origin/main] [--out <file>]

Writes `bin/perf/results/chart.html`. The benchmark scripts call it themselves.

## Known limit

For now, only commits that contain the benchmark code can be benchmarked.
