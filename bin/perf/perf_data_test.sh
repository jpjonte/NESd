#!/usr/bin/env bash
set -u

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
tmp="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$tmp"' EXIT

fail() {
  echo "FAIL: $1"
  exit 1
}

new_repo() {
  local dir="$1"
  mkdir -p "$dir/bin/perf/results"
  git -C "$dir" init -q -b main
  git -C "$dir" config user.email test@example.com
  git -C "$dir" config user.name test
  git -C "$dir" config commit.gpgsign false
  printf 'bin/perf/results/*\n' >"$dir/.gitignore"
  git -C "$dir" add .gitignore
  git -C "$dir" commit -q -m init
}

sha_a="$(printf 'a%.0s' {1..40})"
sha_b="$(printf 'b%.0s' {1..40})"

repo="$tmp/repo"
new_repo "$repo"
cd "$repo" || exit 1
# shellcheck source=/dev/null
source "$here/perf_data.sh"

head_before="$(git rev-parse main)"

perf_data_init || fail "perf_data_init failed"

git rev-parse -q --verify refs/heads/perf-data >/dev/null || fail "perf-data branch missing"
[ -z "$(git log -1 --format=%P perf-data)" ] || fail "perf-data is not an orphan"
[ -z "$(git show perf-data:results.jsonl)" ] || fail "results.jsonl not empty"
[ "$(git rev-parse main)" = "$head_before" ] || fail "main HEAD moved"
[ -z "$(git status --porcelain)" ] || fail "main working tree not clean"
[ -d "$repo/bin/perf/results/perf-data" ] || fail "worktree not created"

tip="$(git rev-parse perf-data)"
perf_data_init || fail "second perf_data_init failed"
[ "$(git rev-parse perf-data)" = "$tip" ] || fail "second init created a commit"

file="$(perf_data_file)"
[ "$file" = "$repo/bin/perf/results/perf-data/results.jsonl" ] || fail "unexpected perf_data_file: $file"

printf '{"commit":"%s","commit_time":"t","ts":"t","params":{"bench":"suite","machine":"mbp","rom":"x"},"values":{}}\n' "$sha_a" >>"$file"
perf_data_commit "test" >/dev/null || fail "perf_data_commit failed"

perf_data_has "$sha_a" mbp || fail "has a/mbp should be 0"
perf_data_has "$sha_a" SM-T720 && fail "has a/SM-T720 should be 1"
perf_data_has "$sha_b" mbp && fail "has b/mbp should be 1"
[ "$(git rev-list --count perf-data)" = "2" ] || fail "perf-data should have 2 commits"

perf_data_commit "noop" >/dev/null || fail "no-op commit failed"
[ "$(git rev-list --count perf-data)" = "2" ] || fail "no-op commit created a commit"

# An existing perf-data worktree elsewhere is reused.
repo2="$tmp/repo2"
new_repo "$repo2"
cd "$repo2" || exit 1
git branch perf-data main
other="$tmp/elsewhere"
git worktree add -q "$other" perf-data || fail "could not add other worktree"
perf_data_init || fail "init with external worktree failed"
[ "$(perf_data_file)" = "$other/results.jsonl" ] || fail "perf_data_file not in external worktree: $(perf_data_file)"
[ ! -d "$repo2/bin/perf/results/perf-data" ] || fail "created a second worktree"

clone="$tmp/clone"
git clone -q "$repo" "$clone" || fail "clone failed"
cd "$clone" || exit 1
git config user.email test@example.com
git config user.name test
perf_data_init || fail "init in clone failed"
[ "$(git rev-parse perf-data)" = "$(git rev-parse origin/perf-data)" ] ||
  fail "perf-data in clone does not start from origin/perf-data"
perf_data_has "$sha_a" mbp || fail "clone does not see origin's rows"

echo PASS
