#!/bin/sh
# Finishes one small step: checks and tests it, commits it, and saves it on GitHub.
# Works from the main checkout or from a task's worktree; a task's branch is merged into the
# development branch, never into main, which only takes reviewed work.
# Usage: tools/step.sh -m "Message" [-m "Trailers"]   (the arguments go to git commit)
# Exit 3: committed here but not saved, because it does not merge cleanly or breaks the result.
set -eu
target=claude/exciting-allen-vpty7j
PATH="$HOME/.blood/bin:$PATH"
cd "$(git rev-parse --show-toplevel)"
here=$PWD
branch=$(git branch --show-current)
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")

# Downloaded headers are not in git, so a new worktree borrows the main checkout's.
if [ ! -d native/vendor ] && [ -d "$main/native/vendor" ]; then cp -r "$main/native/vendor" native/vendor; fi

blood check
blood test
git add -A
if ! git diff --cached --quiet; then git commit -q "$@"; fi

# One step at a time is saved, whichever agent it comes from.
exec 9> "$main/.git/step.lock"
flock 9
cd "$main"
if [ "$(git branch --show-current)" != "$target" ]; then echo "$main is not on $target" >&2; exit 3; fi
if [ "$branch" != "$target" ] && ! git merge-base --is-ancestor "$branch" HEAD; then
    if ! git merge -q --no-ff --no-commit "$branch"; then
        git merge --abort || true
        echo "NOT SAVED: $branch conflicts with $target" >&2
        exit 3
    fi
    if ! blood check || ! blood test; then
        git merge --abort
        echo "NOT SAVED: $branch breaks $target" >&2
        exit 3
    fi
    git commit -q -m "Merge a step of $branch"
    git -C "$here" merge -q --ff-only "$target"
fi
git push -q origin "$target"
echo "saved: $(git log --oneline -1)"
