#!/usr/bin/env bash

_bench_root() {
  git rev-parse --show-toplevel
}

BENCH_SUITE="${NESD_PERF_SUITE:-$(_bench_root)/bin/perf/suite.json}"

case "$BENCH_SUITE" in
  /*) ;;
  *) BENCH_SUITE="$PWD/$BENCH_SUITE" ;;
esac

suite_prepare() {
  local out="$1" root label rom path items="[]"

  root="$(_bench_root)" || return 1

  while IFS=$'\t' read -r label rom; do
    case "$rom" in
      /*) path="$rom" ;;
      *) path="$root/$rom" ;;
    esac

    if [ ! -f "$path" ]; then
      echo "Skipping $label: $path not found" >&2
      continue
    fi

    items="$(jq -c --arg label "$label" --arg rom "$path" '. + [{label: $label, rom: $rom}]' <<<"$items")" || return 1
  done < <(jq -r '.items[] | [.label, .rom] | @tsv' "$BENCH_SUITE")

  if [ "$(jq length <<<"$items")" -eq 0 ]; then
    echo "None of the ROMs in $BENCH_SUITE were found" >&2
    return 1
  fi

  jq --argjson items "$items" '.items = $items' "$BENCH_SUITE" >"$out" || return 1
  BENCH_SUITE="$out"
}

suite_marker_json() {
  jq -c '{
    suite: [.items[] | {label: .label, rom: (.label + ".nes")}],
    frames: .defaults.frames,
    warmup: .defaults.warmup
  }' "$BENCH_SUITE"
}

suite_size() {
  jq '.items | length' "$BENCH_SUITE"
}

suite_runs() {
  jq '.defaults.runs' "$BENCH_SUITE"
}

suite_copy_roms() {
  local dest="$1" label rom

  mkdir -p "$dest" || return 1

  while IFS=$'\t' read -r label rom; do
    cp "$rom" "$dest/$label.nes" || return 1
  done < <(jq -r '.items[] | [.label, .rom] | @tsv' "$BENCH_SUITE")
}

suite_remove_roms() {
  local dest="$1" label

  while read -r label; do
    rm -f "$dest/$label.nes"
  done < <(jq -r '.items[].label' "$BENCH_SUITE")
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

build_in_worktree() {
  local worktree="$1"
  shift

  (
    cd "$worktree"
    fvm install >&2
    fvm flutter pub get
    cd packages/nesd
    fvm flutter clean
    fvm flutter build "$@"
  )
}

open_chart() {
  local chart="$1"

  if command -v open >/dev/null; then
    open "$chart"
  elif command -v xdg-open >/dev/null; then
    xdg-open "$chart"
  else
    echo "Chart written to $chart"
  fi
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
