#!/usr/bin/env bash

_bench_root() {
  git rev-parse --show-toplevel
}

_bench_suite_file() {
  printf '%s/bin/perf/suite.json\n' "$(_bench_root)"
}

suite_marker_json() {
  jq -c '{
    suite: [.items[] | {label: .label, rom: (.label + ".nes")}],
    frames: .defaults.frames,
    warmup: .defaults.warmup
  }' "$(_bench_suite_file)"
}

suite_size() {
  jq '.items | length' "$(_bench_suite_file)"
}

suite_runs() {
  jq '.defaults.runs' "$(_bench_suite_file)"
}

suite_copy_roms() {
  local dest="$1" root label rom missing=0

  root="$(_bench_root)" || return 1
  mkdir -p "$dest" || return 1

  while IFS=$'\t' read -r label rom; do
    if [ ! -f "$root/$rom" ]; then
      echo "Missing ROM for $label: $root/$rom" >&2
      missing=1
      continue
    fi

    cp "$root/$rom" "$dest/$label.nes" || return 1
  done < <(jq -r '.items[] | [.label, .rom] | @tsv' "$(_bench_suite_file)")

  return "$missing"
}

suite_remove_roms() {
  local dest="$1" label

  while read -r label; do
    rm -f "$dest/$label.nes"
  done < <(jq -r '.items[].label' "$(_bench_suite_file)")
}

bench_worktree() {
  local dir

  dir="$(mktemp -d "${TMPDIR:-/tmp}/nesd-bench-wt.XXXXXX")" || return 1
  rmdir "$dir"

  git -C "$(_bench_root)" worktree add -q --detach "$dir" "$1" >&2 || return 1
  printf '%s\n' "$dir"
}

bench_worktree_remove() {
  git -C "$(_bench_root)" worktree remove --force "$1"
}

flutter_version_for() {
  jq -r '.flutter' "$1/.fvmrc"
}

flutter_for() {
  local version flutter

  version="$(flutter_version_for "$1")" || return 1
  flutter="$HOME/fvm/versions/$version/bin/flutter"

  if [ ! -x "$flutter" ]; then
    fvm install "$version" >&2 || return 1
  fi

  printf '%s\n' "$flutter"
}

run_with_timeout() {
  local seconds="$1" status=0
  shift

  perl -e 'alarm shift; exec @ARGV or exit 127' "$seconds" "$@" || status=$?

  [ "$status" -eq 142 ] && return 124

  return "$status"
}

require_suite_mode() {
  local sha="$1" short="${1:0:8}" runner

  runner="$(git -C "$(_bench_root)" show "$sha:packages/nesd/lib/bench/bench_runner.dart" 2>/dev/null)" || runner=""

  if grep -q 'NESD_BENCH_DONE' <<<"$runner"; then
    return 0
  fi

  echo "$short predates benchmark suite mode" >&2

  return 1
}

warn_if_off_main() {
  local sha="$1" short="${1:0:8}"

  if git -C "$(_bench_root)" merge-base --is-ancestor "$sha" origin/main 2>/dev/null; then
    return 0
  fi

  echo "Warning: $short is not on origin/main. Its results will not appear on the chart until it is" >&2
}
