#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Run in a clean, disposable checkout of custom. The input is an already
# fetched stable release commit. No pushes and no upstream build execution.
set -euo pipefail
base=$(git rev-parse HEAD)
upstream=$(git rev-parse --verify "$1^{commit}")
if git merge-base --is-ancestor "$upstream" HEAD; then
    exit 0
fi
git diff --quiet && git diff --cached --quiet || exit 1
if ! git merge --no-ff --no-commit "$upstream"; then
    git rev-parse --verify MERGE_HEAD >/dev/null || exit 1
fi
# Workflows are deliberately maintained by this fork. Never automatically
# accept upstream edits to a scheduled job or its merge script.
git rm -rf --ignore-unmatch -- .github/workflows tools/merge_weekly.sh >/dev/null
git restore --source="$base" --staged --worktree -- .github/workflows tools/merge_weekly.sh
if [[ -n $(git ls-files -u) ]]; then
    echo "::error::Upstream conflicts require manual resolution on custom"
    git diff --name-only --diff-filter=U
    exit 1
fi
git commit -m "Merge upstream stable firmware ${upstream:0:12}"
