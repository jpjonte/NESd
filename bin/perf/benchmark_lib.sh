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

    items="$(jq -c --arg l "$label" --arg r "$path" '. + [{"label": $l, "rom": $r}]' <<<"$items")" || return 1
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
    suite: [.items[] | {"label": .label, "rom": (.label + ".nes")}],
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
    cd "$(app_dir_for "$worktree")"
    fvm flutter clean
    fvm flutter build "$@"
  )
}

open_chart() {
  local chart="$1"

  if command -v open >/dev/null; then
    open "$chart"
  elif command -v xdg-open >/dev/null && [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    xdg-open "$chart" || echo "Chart written to $chart"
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

app_dir_for() {
  if [ -f "$1/packages/nesd/pubspec.yaml" ]; then
    printf '%s\n' "$1/packages/nesd"
  else
    printf '%s\n' "$1"
  fi
}

pin_flutter_version() {
  local worktree="$1" commit_time="$2" version releases

  version="$(jq -r '.flutter // .flutterSdkVersion // empty' "$worktree/.fvmrc" 2>/dev/null)" || version=""

  if [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    printf '%s\n' "$version"
    return 0
  fi

  releases="$(_flutter_releases)" || return 1
  version="$(jq -r --arg before "$commit_time" '
    [.releases[]
      | select(.channel == "stable" and (.version | test("^[0-9]+\\.[0-9]+\\.[0-9]+$")))
      | select(.release_date <= ($before | sub("(?<z>[+-][0-9:]+|Z)$"; "")))]
    | max_by(.release_date) | .version // empty' "$releases")"

  if [ -z "$version" ]; then
    echo "No stable Flutter release before $commit_time" >&2
    return 1
  fi

  printf '{\n  "flutter": "%s"\n}\n' "$version" >"$worktree/.fvmrc"
  printf '%s\n' "$version"
}

_flutter_releases() {
  local cache="${XDG_CACHE_HOME:-$HOME/.cache}/nesd-perf/flutter_releases.json"

  if [ -z "$(find "$cache" -mtime -1 2>/dev/null)" ]; then
    mkdir -p "$(dirname "$cache")" || return 1
    curl -fsSL https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json \
      -o "$cache.tmp" || return 1
    mv "$cache.tmp" "$cache"
  fi

  printf '%s\n' "$cache"
}

write_backfill_entry() {
  local lib="$1/lib" imports create cartridge nes clear_entry=""

  if [ ! -f "$lib/nes/nes.dart" ] || [ ! -f "$lib/nes/cartridge/cartridge.dart" ]; then
    echo "No emulator core at $lib/nes" >&2
    return 1
  fi

  imports="import 'package:nesd/nes/cartridge/cartridge.dart';
import 'package:nesd/nes/nes.dart';"

  if grep -q 'databaseEntry;' "$lib/nes/cartridge/cartridge.dart" &&
    ! grep -qE '\.databaseEntry *=' "$lib/nes/cartridge/cartridge_factory.dart" 2>/dev/null; then
    clear_entry="..databaseEntry = null"
  fi

  if grep -qE 'class (const )?CartridgeFactory' "$lib/nes/cartridge/cartridge_factory.dart" 2>/dev/null; then
    imports="$imports
import 'package:nesd/nes/cartridge/cartridge_factory.dart';
import 'package:nesd/nes/database/database.dart';
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';"
    cartridge="const CartridgeFactory(database: _NoDatabase()).fromFile(
    FilesystemFile(path: path, name: path.split('/').last, type: FilesystemFileType.file),
    File(path).readAsBytesSync(),
  )$clear_entry"
  elif grep -qE 'Cartridge\.fromFile\(FilesystemFile file, Uint8List' "$lib/nes/cartridge/cartridge.dart"; then
    imports="$imports
import 'package:nesd/ui/file_picker/file_system/filesystem_file.dart';"
    cartridge="Cartridge.fromFile(
    FilesystemFile(path: path, name: path.split('/').last, type: FilesystemFileType.file),
    File(path).readAsBytesSync(),
  )$clear_entry"
  elif grep -qE 'Cartridge\.fromFile\(String path, Uint8List' "$lib/nes/cartridge/cartridge.dart"; then
    cartridge="Cartridge.fromFile(path, File(path).readAsBytesSync())$clear_entry"
  else
    cartridge="Cartridge.fromFile(path)$clear_entry"
  fi

  if grep -qE '^(  |class )NES\(\{' "$lib/nes/nes.dart"; then
    imports="$imports
import 'package:nesd/nes/event/event_bus.dart';"
    nes="NES(cartridge: cartridge, eventBus: EventBus())"
  else
    nes="NES(cartridge)"
  fi

  create="NES _createNes(String path) {
  final cartridge = $cartridge;

  return $nes;
}"

  if [[ "$cartridge" == *_NoDatabase* ]]; then
    create="$create

class _NoDatabase implements NesDatabase {
  const _NoDatabase();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}"
  fi

  IMPORTS="$imports" CREATE_NES="$create" perl -pe 's/\@\@IMPORTS\@\@/$ENV{IMPORTS}/; s/\@\@CREATE_NES\@\@/$ENV{CREATE_NES}/' \
    "$(_bench_root)/bin/perf/backfill_entry.dart.tmpl" >"$lib/bench_backfill.dart"
}

suite_backfill_config() {
  jq -c '{
    items: [.items[] | {"label": .label, "rom": .rom}],
    frames: .defaults.frames,
    warmup: .defaults.warmup
  }' "$BENCH_SUITE" | base64 | tr -d '\n'
}
