#!/bin/sh
# Finishes one small step: commits it, brings in what others saved, checks and tests the result
# once, and saves it on GitHub. Nothing is saved that was not tested as a whole.
# Works from the main checkout or from a task's worktree. It never touches main, which only takes
# reviewed work. Saves take turns: one full test run already fills most of the machine.
# Usage: tools/step.sh -m "Message" [-m "Trailers"]   (the arguments go to git commit)
# Exit 3: committed here but not saved, because of a conflict. Any other failure leaves the
# changes staged and uncommitted, as they were.
set -eu
target=claude/exciting-allen-vpty7j
PATH="$HOME/.blood/bin:$PATH"
cd "$(git rev-parse --show-toplevel)"
branch=$(git branch --show-current)
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
if [ "$(git -C "$main" branch --show-current)" != "$target" ]; then echo "$main is not on $target" >&2; exit 3; fi

# Downloaded headers are not in git, so a new worktree borrows the main checkout's.
if [ ! -d native/vendor ] && [ -d "$main/native/vendor" ]; then cp -r "$main/native/vendor" native/vendor; fi

exec 9> "$main/.git/step.lock"
flock 9
before=$(git rev-parse HEAD)
git add -A
if ! git diff --cached --quiet; then git commit -q "$@"; fi
mine=$(git rev-parse HEAD)

if [ "$branch" != "$target" ] && ! git merge-base --is-ancestor "$target" HEAD; then
    if ! git merge -q --no-edit "$target"; then
        git merge --abort || true
        echo "NOT SAVED: $branch conflicts with $target" >&2
        exit 3
    fi
fi
# What the target holds was tested when it was saved, so a change of documents alone is not tested again.
if [ "$branch" != "$target" ] && [ -z "$(git diff --name-only "$target" HEAD -- . ':!docs')" ]; then
    echo "only documents changed: not tested again"
elif ! blood check || ! blood test; then
    # Everything is in $mine, so undoing the merge and then the commit loses nothing.
    git reset -q --hard "$mine"
    git reset -q --soft "$before"
    echo "NOT SAVED: checks or tests fail; the changes are staged, uncommitted" >&2
    exit 1
fi
if [ "$branch" != "$target" ] && ! git -C "$main" merge -q --ff-only "$branch"; then
    echo "NOT SAVED: $main has changes in the way" >&2
    exit 3
fi
git push -q origin "$target"
echo "saved: $(git log --oneline -1)"
