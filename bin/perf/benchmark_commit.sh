#!/usr/bin/env bash
# Usage: bin/perf/benchmark_commit.sh [--force] [--backfill] [--no-chart] [<rev>]
#   <rev>       commit to benchmark (default: origin/main, fetched first)
#   --force     bench even if the commit is already recorded for this machine
#   --backfill  bench a commit that predates the suite runner by building it
#               with an injected entry point (bin/perf/backfill_entry.dart.tmpl)
#   --no-chart  skip regenerating the chart
#
# Environment:
#   NESD_PERF_SUITE    suite file (default: bin/perf/suite.json)
#   NESD_PERF_RUNS     number of launches per commit (default: runs in the suite)
#   NESD_PERF_TIMEOUT  seconds allowed per launch (default: 900)
#   NESD_PERF_MACHINE  machine name recorded with the points (default: the CPU
#                      name, e.g. "Apple M1 Pro")
#
# Runs on macOS and Linux. On Linux without a display, the app runs under Xvfb.

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=bin/perf/perf_data.sh
source "$script_dir/perf_data.sh"
# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

force=0
backfill=0
chart=1
rev=""

for arg in "$@"; do
  case "$arg" in
    --force) force=1 ;;
    --backfill) backfill=1 ;;
    --no-chart) chart=0 ;;
    -*)
      echo "Unknown option: $arg" >&2
      exit 2
      ;;
    *) rev="$arg" ;;
  esac
done

if [ -z "$rev" ]; then
  git fetch origin
  rev="origin/main"
fi

linux_cpu_name() {
  local name

  name="$(sed -n 's/^model name[[:space:]]*:[[:space:]]*//p' /proc/cpuinfo | head -n 1)"

  if [ -z "$name" ] && command -v lscpu >/dev/null; then
    name="$(lscpu | sed -n 's/^Model name:[[:space:]]*//p' | head -n 1)"
  fi

  if { [ -z "$name" ] || [ "$name" = - ]; } && [ -r /sys/firmware/devicetree/base/model ]; then
    name="$(tr -d '\0' </sys/firmware/devicetree/base/model)"
  fi

  if [ -z "$name" ] || [ "$name" = - ]; then
    name="$(uname -m)"
  fi

  printf '%s\n' "$name"
}

linux_os_version() {
  (
    # shellcheck source=/dev/null
    . /etc/os-release
    printf '%s-%s\n' "$ID" "${VERSION_ID:-rolling}"
  )
}

case "$(uname)" in
  Darwin)
    os=macos
    os_version="$(sw_vers -productVersion | cut -d. -f1)"
    default_machine="$(sysctl -n machdep.cpu.brand_string)"
    bench_dir="$HOME/Library/Application Support/dev.jpj.nesd.dev/bench"
    ;;
  Linux)
    os=linux
    os_version="$(linux_os_version)"
    default_machine="$(linux_cpu_name)"
    bench_dir="${XDG_DATA_HOME:-$HOME/.local/share}/dev.jpj.nesd.dev/bench"
    ;;
  *)
    echo "benchmark_commit.sh runs on macOS and Linux; use device_benchmark.sh for Android" >&2
    exit 1
    ;;
esac

machine="${NESD_PERF_MACHINE:-$default_machine}"
timeout_seconds="${NESD_PERF_TIMEOUT:-900}"
runs="${NESD_PERF_RUNS:-$(suite_runs)}"
root="$(git rev-parse --show-toplevel)"
display_params=()
xvfb_pid=""

sha="$(git rev-parse --verify "$rev^{commit}")"
short="${sha:0:8}"
commit_time="$(git show -s --format=%cI "$sha")"

perf_data_init

if [ "$force" -eq 0 ] && perf_data_has "$sha" "$machine"; then
  echo "Already benchmarked $short on $machine"
  exit 0
fi

mode=suite

if ! require_suite_mode "$sha" 2>/dev/null; then
  if [ "$backfill" -eq 0 ]; then
    echo "$short predates benchmark suite mode; use --backfill" >&2
    exit 1
  fi

  mode=backfill
fi

warn_if_off_main "$sha"

if [ "$mode" = suite ] && [ -e "$bench_dir/bench.json" ]; then
  echo "$bench_dir/bench.json already exists" >&2
  exit 1
fi

tmp="$(mktemp -d "${TMPDIR:-/tmp}/nesd-bench.XXXXXX")"
worktree=""
roms_copied=0

cleanup() {
  set +e

  if [ -n "$xvfb_pid" ]; then
    kill "$xvfb_pid" 2>/dev/null
  fi

  if [ "$mode" = suite ]; then
    rm -f "$bench_dir/bench.json"
  fi

  if [ "$roms_copied" -eq 1 ]; then
    suite_remove_roms "$bench_dir"
  fi

  if [ -n "$worktree" ]; then
    bench_worktree_remove "$worktree" >/dev/null 2>&1 || true
  fi

  rm -rf "$tmp"
  git -C "$root" worktree prune
}
trap cleanup EXIT

suite_prepare "$tmp/suite.json"

worktree="$(bench_worktree "$sha")"
app="$(app_dir_for "$worktree")"
flutter_version="$(pin_flutter_version "$worktree" "$commit_time")"

start_xvfb() {
  if ! command -v Xvfb >/dev/null; then
    echo "No display and no Xvfb: set DISPLAY or install Xvfb" >&2
    return 1
  fi

  Xvfb -displayfd 3 -screen 0 1280x800x24 -nolisten tcp 3>"$tmp/display" >/dev/null 2>&1 &
  xvfb_pid=$!

  for _ in $(seq 1 50); do
    if [ -s "$tmp/display" ]; then
      DISPLAY=":$(cat "$tmp/display")"
      export DISPLAY
      unset WAYLAND_DISPLAY
      display_params=(--param display=xvfb)
      return 0
    fi

    sleep 0.1
  done

  echo "Xvfb did not start" >&2
  return 1
}

find_executable() {
  local build="$app/build" bundle binary exe_name

  if [ "$os" = linux ]; then
    binary="$(sed -n 's/^set(BINARY_NAME "\(.*\)")/\1/p' "$app/linux/CMakeLists.txt")"
    find "$build/linux" -path "*/release/bundle/$binary" -type f | head -n 1
    return
  fi

  bundle="$(find "$build/macos/Build/Products" -maxdepth 2 -name '*.app' -path '*Release*' | head -n 1)"

  if [ -n "$bundle" ]; then
    exe_name="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$bundle/Contents/Info.plist")"
    printf '%s\n' "$bundle/Contents/MacOS/$exe_name"
  fi
}

build_args=(--release)
flavor=dev

if [ "$mode" = backfill ]; then
  if [ ! -d "$app/$os" ]; then
    echo "$short has no $os runner" >&2
    exit 1
  fi

  flavor=none

  if [ "$os" = macos ] && [ -f "$app/macos/Runner.xcodeproj/xcshareddata/xcschemes/dev.xcscheme" ]; then
    flavor=dev
  fi

  write_backfill_entry "$app"
  (
    cd "$root"
    fvm flutter pub get >/dev/null
    fvm dart run bin/perf/backfill_deps.dart "$app" lib/bench_backfill.dart \
      "${XDG_CACHE_HOME:-$HOME/.cache}/nesd-perf/git"
  )
  build_args+=(-t lib/bench_backfill.dart "--dart-define=NESD_BENCH_CONFIG=$(suite_backfill_config)")
fi

if [ "$flavor" != none ]; then
  build_args+=(--flavor "$flavor")
fi

echo "Building $short with Flutter $flutter_version ($mode)"
build_in_worktree "$worktree" "$os" "${build_args[@]}"

exe="$(find_executable)"

if [ -z "$exe" ]; then
  echo "No release build found for $short" >&2
  exit 1
fi

if [ "$os" = linux ] && [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
  start_xvfb
fi

if [ "$mode" = suite ]; then
  mkdir -p "$bench_dir"
  roms_copied=1
  suite_copy_roms "$bench_dir"
fi

for i in $(seq 1 "$runs"); do
  log="$tmp/run-$i.log"
  status=0

  echo "Run $i of $runs"
  if [ "$mode" = suite ]; then
    suite_marker_json >"$bench_dir/bench.json"
  fi

  run_with_timeout "$timeout_seconds" "$exe" >"$log" 2>&1 || status=$?

  if [ "$status" -ne 0 ] && grep -q 'NESD_BENCH_DONE count=' "$log"; then
    echo "Ignoring exit status $status after NESD_BENCH_DONE" >&2
    status=0
  fi

  if [ "$status" -ne 0 ] || ! grep -q 'NESD_BENCH_DONE count=' "$log"; then
    kept="${TMPDIR:-/tmp}/nesd-bench-failed-$short-run-$i.log"
    cp "$log" "$kept"

    if [ "$status" -eq 124 ]; then
      echo "Timed out after ${timeout_seconds}s benchmarking $short (see $kept)" >&2
      exit 1
    fi

    echo "No NESD_BENCH_DONE from $short (exit status $status, see $kept)" >&2
    exit 1
  fi
done

expect="$(suite_size)"
mode_params=()

if [ "$mode" = backfill ]; then
  expect="$(grep -c 'NESD_BENCH label=' "$tmp/run-1.log")" || true
  mode_params=(--param harness=backfill)

  grep -h 'NESD_BENCH_SKIP' "$tmp/run-1.log" | sed 's/^.*NESD_BENCH_SKIP /Skipped /' >&2 || true

  if [ "$expect" -eq 0 ]; then
    echo "No ROM in the suite ran on $short" >&2
    exit 1
  fi
fi

(
  cd "$root"
  fvm dart run bin/perf/record.dart \
    --results "$(perf_data_file)" \
    --commit "$sha" \
    --commit-time "$commit_time" \
    --expect "$expect" \
    --param bench=suite \
    --param "machine=$machine" \
    --param "os=$os" \
    --param "os_version=$os_version" \
    --param build=aot-release \
    --param "flavor=$flavor" \
    --param "flutter=$flutter_version" \
    ${display_params[@]+"${display_params[@]}"} \
    ${mode_params[@]+"${mode_params[@]}"} \
    "$tmp"/run-*.log
)

perf_data_commit "Bench $short on $machine"

if [ "$chart" -eq 1 ]; then
  (
    cd "$root"
    fvm dart run bin/perf/plot.dart && open_chart bin/perf/results/chart.html
  )
fi
