#!/usr/bin/env bash

_perf_data_branch="perf-data"
_perf_data_legacy_path="bin/perf/results/results.jsonl"

_perf_data_create_branch() {
  local empty root_tree commit
  empty="$(git hash-object -w --stdin </dev/null)" || return 1

  if git cat-file -e "main:$_perf_data_legacy_path" 2>/dev/null; then
    local legacy_blob legacy_tree
    legacy_blob="$(git show "main:$_perf_data_legacy_path" | git hash-object -w --stdin)" || return 1
    legacy_tree="$(printf '100644 blob %s\tresults.jsonl\n' "$legacy_blob" | git mktree)" || return 1
    root_tree="$(printf '100644 blob %s\tresults.jsonl\n040000 tree %s\tlegacy\n' "$empty" "$legacy_tree" | git mktree)" || return 1
  else
    root_tree="$(printf '100644 blob %s\tresults.jsonl\n' "$empty" | git mktree)" || return 1
  fi

  commit="$(git commit-tree "$root_tree" -m "Initialize perf-data")" || return 1
  git update-ref "refs/heads/$_perf_data_branch" "$commit"
}

_perf_data_worktree() {
  git worktree list --porcelain | awk -v ref="refs/heads/$_perf_data_branch" '
    /^worktree / { path = substr($0, 10) }
    $0 == "branch " ref { print path; exit }
  '
}

perf_data_init() {
  local root dir
  root="$(git rev-parse --show-toplevel)" || return 1

  git -C "$root" worktree prune

  if ! git -C "$root" rev-parse -q --verify "refs/heads/$_perf_data_branch" >/dev/null; then
    (cd "$root" && _perf_data_create_branch) || return 1
  fi

  dir="$(cd "$root" && _perf_data_worktree)"
  [ -n "$dir" ] && return 0

  git -C "$root" worktree add -q "$root/bin/perf/results/perf-data" "$_perf_data_branch"
}

_perf_data_dir() {
  local root dir
  root="$(git rev-parse --show-toplevel)" || return 1
  dir="$(cd "$root" && _perf_data_worktree)"

  if [ -z "$dir" ]; then
    echo "perf-data worktree missing. Run perf_data_init" >&2
    return 1
  fi

  printf '%s\n' "$dir"
}

perf_data_file() {
  local dir
  dir="$(_perf_data_dir)" || return 1
  printf '%s/results.jsonl\n' "$dir"
}

perf_data_has() {
  local file
  file="$(perf_data_file)" || return 1
  [ -f "$file" ] || return 1

  grep -F "\"commit\":\"$1\"" "$file" | grep -F "\"machine\":\"$2\"" >/dev/null
}

perf_data_commit() {
  local dir
  dir="$(_perf_data_dir)" || return 1

  git -C "$dir" add results.jsonl
  git -C "$dir" diff --cached --quiet && return 0

  git -C "$dir" commit -q -m "$1" || return 1
  echo "Committed to perf-data"
}
