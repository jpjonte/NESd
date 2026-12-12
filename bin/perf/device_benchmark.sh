#!/usr/bin/env bash
# Usage: bin/perf/device_benchmark.sh [--force] [--no-pin] [-s <serial>] [<rev>]
#   <rev>        commit to benchmark (default: origin/main, fetched first)
#   --force      benchmark even if the commit is already recorded for this device
#   --no-pin     do not pin the CPU frequency, even if the device supports it
#   -s <serial>  adb serial (default: the single attached device)
#
# Environment:
#   NESD_PERF_SUITE    suite file (default: bin/perf/suite.json)
#   NESD_PERF_RUNS     number of launches per commit (default: runs in the suite)
#   NESD_PERF_TIMEOUT  seconds allowed per launch (default: 900)

set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# shellcheck source=bin/perf/perf_data.sh
source "$script_dir/perf_data.sh"
# shellcheck source=bin/perf/benchmark_lib.sh
source "$script_dir/benchmark_lib.sh"

pkg="dev.jpj.nesd.dev"
bench_dir="/sdcard/Android/data/$pkg/files/bench"
cpufreq="/sys/devices/system/cpu/cpufreq"

force=0
pin=1
serial=""
rev=""

while [ $# -gt 0 ]; do
  case "$1" in
    --force) force=1 ;;
    --no-pin) pin=0 ;;
    -s)
      if [ $# -lt 2 ]; then
        echo "-s needs a serial" >&2
        exit 2
      fi

      serial="$2"
      shift
      ;;
    -*)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
    *) rev="$1" ;;
  esac

  shift
done

adb_s() {
  if [ -n "$serial" ]; then
    adb -s "$serial" "$@"
    return
  fi

  adb "$@"
}

root_sh() {
  case "$root_mode" in
    su) adb_s shell "su -c '$1'" ;;
    *) adb_s shell "$1" ;;
  esac
}

detect_root() {
  local su_uid

  if [ "$(adb_s shell id -u | tr -d '\r')" = 0 ]; then
    root_mode=shell
    return 0
  fi

  su_uid="$(run_with_timeout 20 adb -s "$serial" shell "su -c 'id -u'" 2>/dev/null | tr -d '\r')" || true

  if [ "$su_uid" = 0 ]; then
    root_mode=su
    return 0
  fi

  adb_s root >/dev/null 2>&1 || return 1
  adb_s wait-for-device

  if [ "$(adb_s shell id -u | tr -d '\r')" = 0 ]; then
    root_mode=adb-root
    rooted=1
    return 0
  fi

  return 1
}

read_sys() {
  root_sh "cat $policy_dir/$1" | tr -d '\r'
}

write_sys() {
  root_sh "echo $2 > $policy_dir/$1"
}

use_signing_key() {
  local dest="$1/packages/nesd/android/key.properties"
  local own="$root/packages/nesd/android/key.properties"
  local debug_keystore="$HOME/.android/debug.keystore"

  if [ -f "$own" ]; then
    cp "$own" "$dest"
    return 0
  fi

  if [ ! -f "$debug_keystore" ]; then
    mkdir -p "$(dirname "$debug_keystore")"
    keytool -genkeypair -keystore "$debug_keystore" -storepass android \
      -alias androiddebugkey -keypass android -keyalg RSA -validity 10000 \
      -dname "CN=Android Debug,O=Android,C=US" >/dev/null
  fi

  printf '%s\n' \
    "storeFile=$debug_keystore" \
    storePassword=android \
    keyAlias=androiddebugkey \
    keyPassword=android >"$dest"
}

if [ -z "$serial" ]; then
  attached=()

  while read -r line_serial state _; do
    if [ "$state" = "device" ]; then
      attached+=("$line_serial")
    fi
  done < <(adb devices | tail -n +2)

  case "${#attached[@]}" in
    0)
      echo "No device attached" >&2
      exit 1
      ;;
    1) serial="${attached[0]}" ;;
    *)
      echo "Several devices attached (${attached[*]}). Pick one with -s <serial>" >&2
      exit 1
      ;;
  esac
fi

model="$(adb_s shell getprop ro.product.model | tr -d '\r')"
os_version="$(adb_s shell getprop ro.build.version.release | tr -d '\r' | cut -d. -f1)"
device_json="$(jq -c --arg m "$model" '.[$m] // empty' "$script_dir/devices.json")"
policy=""
freq=""

if [ "$pin" -eq 1 ] && [ -z "$device_json" ]; then
  echo "No CPU profile for '$model' in devices.json; running unpinned"
  pin=0
fi

if [ "$pin" -eq 1 ]; then
  policy="$(jq -r '.policy' <<<"$device_json")"
  freq="$(jq -r '.freq' <<<"$device_json")"
fi

policy_dir="$cpufreq/$policy"

if [ -z "$rev" ]; then
  git fetch origin
  rev="origin/main"
fi

timeout_seconds="${NESD_PERF_TIMEOUT:-900}"
runs="${NESD_PERF_RUNS:-$(suite_runs)}"
root="$(git rev-parse --show-toplevel)"

sha="$(git rev-parse --verify "$rev^{commit}")"
short="${sha:0:8}"
commit_time="$(git show -s --format=%cI "$sha")"

perf_data_init

if [ "$force" -eq 0 ] && perf_data_has "$sha" "$model"; then
  echo "Already benchmarked $short on $model"
  exit 0
fi

require_suite_mode "$sha" || exit 1
warn_if_off_main "$sha"

tmp="$(mktemp -d "${TMPDIR:-/tmp}/nesd-bench.XXXXXX")"
worktree=""
root_mode=""
rooted=0
pin_saved=0
saved_min=""
saved_max=""
lowest=""
pushed=0

cleanup() {
  set +e

  if [ "$pin_saved" -eq 1 ]; then
    write_sys scaling_min_freq "$lowest"
    write_sys scaling_max_freq "$saved_max"
    write_sys scaling_min_freq "$saved_min"

    got_min="$(read_sys scaling_min_freq)"
    got_max="$(read_sys scaling_max_freq)"

    if [ "$got_min" != "$saved_min" ] || [ "$got_max" != "$saved_max" ]; then
      {
        echo "WARNING: could not restore the CPU frequency limits on $model."
        echo "  now: min=$got_min max=$got_max, restore by hand as root:"
        echo "  echo $lowest > $policy_dir/scaling_min_freq"
        echo "  echo $saved_max > $policy_dir/scaling_max_freq"
        echo "  echo $saved_min > $policy_dir/scaling_min_freq"
      } >&2
    fi
  fi

  if [ "$pushed" -eq 1 ]; then
    adb_s shell "rm -f $bench_dir/bench.json" >/dev/null 2>&1

    for rom in "$tmp"/roms/*.nes; do
      [ -e "$rom" ] && adb_s shell "rm -f '$bench_dir/$(basename "$rom")'" >/dev/null 2>&1
    done
  fi

  if [ "$rooted" -eq 1 ]; then
    adb_s unroot >/dev/null 2>&1
  fi

  if [ -n "$worktree" ]; then
    bench_worktree_remove "$worktree" >/dev/null 2>&1
  fi

  rm -rf "$tmp"
  git -C "$root" worktree prune
}
trap cleanup EXIT

suite_prepare "$tmp/suite.json"

worktree="$(bench_worktree "$sha")"
flutter_version="$(flutter_version_for "$worktree")"

use_signing_key "$worktree"

echo "Building $short with Flutter $flutter_version"
build_in_worktree "$worktree" apk --release --flavor dev

apk=""
read -r apk < <(find "$worktree/packages/nesd/build/app/outputs/flutter-apk" -name '*dev-release*.apk' 2>/dev/null) || true

if [ -z "$apk" ]; then
  echo "No dev release APK found for $short" >&2
  exit 1
fi

if [ "$pin" -eq 1 ] && ! detect_root; then
  echo "No root access on $model; running unpinned"
  pin=0
fi

if ! adb_s install -r -d "$apk"; then
  echo "Install failed. If the installed $pkg is signed with another key, uninstall it first (this deletes its data)" >&2
  exit 1
fi

if [ "$pin" -eq 1 ]; then
  saved_min="$(read_sys scaling_min_freq)"
  saved_max="$(read_sys scaling_max_freq)"
  available="$(read_sys scaling_available_frequencies)"
  lowest="$(tr ' ' '\n' <<<"$available" | grep -v '^$' | sort -n | head -n 1)"

  if ! grep -qx "$freq" < <(tr ' ' '\n' <<<"$available"); then
    echo "$freq is not an available frequency on $model $policy ($available)" >&2
    exit 1
  fi

  pin_saved=1
  write_sys scaling_min_freq "$lowest"
  write_sys scaling_max_freq "$freq"
  write_sys scaling_min_freq "$freq"

  pinned="$(read_sys scaling_cur_freq)"

  if [ "$pinned" != "$freq" ]; then
    echo "Could not pin $model $policy to $freq (scaling_cur_freq is $pinned)" >&2
    exit 1
  fi
fi

mkdir -p "$tmp/roms"
suite_copy_roms "$tmp/roms"
pushed=1
adb_s shell "mkdir -p $bench_dir"
adb_s push "$tmp"/roms/*.nes "$bench_dir/" >/dev/null

# shellcheck disable=SC2016
capture_script='
adb_args=()
[ -n "$1" ] && adb_args=(-s "$1")
adb "${adb_args[@]}" logcat -v raw >"$2" 2>&1 &
pid=$!
trap "kill $pid 2>/dev/null" EXIT
trap "exit 124" ALRM TERM
start=$SECONDS
until grep -q "NESD_BENCH_DONE count=" "$2"; do
  if [ $((SECONDS - start)) -ge 30 ] &&
    [ -z "$(adb "${adb_args[@]}" shell pidof "$3" | tr -d "\r")" ]; then
    sleep 2
    grep -q "NESD_BENCH_DONE count=" "$2" && exit 0
    exit 3
  fi

  sleep 1
done
'

for i in $(seq 1 "$runs"); do
  log="$tmp/run-$i.log"
  status=0

  echo "Run $i of $runs"
  suite_marker_json | adb_s shell "cat > $bench_dir/bench.json"
  adb_s logcat -c
  adb_s shell am force-stop "$pkg"
  adb_s shell monkey -p "$pkg" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  run_with_timeout "$timeout_seconds" bash -c "$capture_script" _ "$serial" "$log" "$pkg" || status=$?

  if [ "$status" -ne 0 ] || ! grep -q 'NESD_BENCH_DONE count=' "$log"; then
    kept="${TMPDIR:-/tmp}/nesd-bench-failed-$short-run-$i.log"
    cp "$log" "$kept"

    if [ "$status" -eq 124 ]; then
      echo "Timed out after ${timeout_seconds}s benching $short (see $kept)" >&2
      exit 1
    fi

    echo "No NESD_BENCH_DONE from $short (exit status $status, see $kept)" >&2
    exit 1
  fi
done

if [ "$pin" -eq 1 ]; then
  after="$(read_sys scaling_cur_freq)"

  if [ "$after" != "$freq" ]; then
    echo "CPU left its pin during the run (scaling_cur_freq is $after, expected $freq)" >&2
    exit 1
  fi
fi

(
  cd "$root"
  fvm dart run bin/perf/record.dart \
    --results "$(perf_data_file)" \
    --commit "$sha" \
    --commit-time "$commit_time" \
    --expect "$(suite_size)" \
    --param bench=suite \
    --param "machine=$model" \
    --param os=android \
    --param "os_version=$os_version" \
    --param "cpu_freq=${freq:-unpinned}" \
    --param build=aot-release \
    --param flavor=dev \
    --param "flutter=$flutter_version" \
    "$tmp"/run-*.log
)

perf_data_commit "Bench $short on $model"

(
  cd "$root"
  fvm dart run bin/perf/plot.dart && open_chart bin/perf/results/chart.html
)
