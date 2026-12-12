#!/usr/bin/env bash
set -eo pipefail

repo_root=$(git rev-parse --show-toplevel)
export NESD_WORKSPACE_ROOT="$repo_root"

pushd "$repo_root/packages/nesd" >/dev/null
fvm flutter test -r compact ../../bin/perf/bench_test.dart
popd >/dev/null
