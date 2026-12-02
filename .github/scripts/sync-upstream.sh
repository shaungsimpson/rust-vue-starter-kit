#!/usr/bin/env bash
# Fast-forwards the mirror branch to upstream, then proposes the upstream changes
# for the Vue branch in a pull request. Conflicts are reported in one open issue.
# Never force-pushes and never merges into the Vue branch itself.
set -euo pipefail

upstream_url=${UPSTREAM_URL:-https://github.com/laravel/rust.git}
mirror=${MIRROR_BRANCH:-0.x}
target=${TARGET_BRANCH:-vue/0.x}
label=${ISSUE_LABEL:-upstream-sync}

report() {
    local sha=$1 body=$2 issue
    issue=$(gh issue list --label "$label" --state open --json number --jq '.[0].number // empty')

    if [ -z "$issue" ]; then
        gh label create "$label" --color D93F0B --description 'Automated upstream sync' >/dev/null 2>&1 || true
        gh issue create --label "$label" --title 'Upstream sync needs attention' --body "$body"
    elif ! gh issue view "$issue" --json body,comments --jq '[.body, .comments[].body] | join("\n")' | grep -q "$sha"; then
        gh issue comment "$issue" --body "$body"
    fi
}

resolve() {
    local issue
    for issue in $(gh issue list --label "$label" --state open --json number --jq '.[].number'); do
        gh issue close "$issue" --comment "$1"
    done
}

git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$upstream_url"
git fetch --no-tags upstream "$mirror"
git fetch --no-tags origin "$mirror" "$target"

sha=$(git rev-parse "upstream/$mirror")
short=$(git rev-parse --short "upstream/$mirror")

if ! git merge-base --is-ancestor "origin/$mirror" "upstream/$mirror"; then
    report "$sha" "\`$mirror\` has commits that upstream doesn't, so it can't be fast-forwarded to upstream $sha. \`$mirror\` must only ever mirror upstream: move the extra commits to a feature branch, then reset \`$mirror\` by hand."
    exit 1
fi

# A plain push, so the remote rejects anything other than a fast-forward.
git push origin "upstream/$mirror:refs/heads/$mirror"

if git merge-base --is-ancestor "upstream/$mirror" "origin/$target"; then
    echo "$target already includes upstream $short."
    resolve "\`$target\` now includes upstream $short."
    exit 0
fi

branch="sync/upstream-$short"

if git ls-remote --exit-code --heads origin "$branch" >/dev/null; then
    echo "$branch already exists."
else
    git switch --quiet --create "$branch" "origin/$target"

    if ! git merge --no-ff --no-edit -m "chore: merge upstream $short" "upstream/$mirror"; then
        conflicts=$(git diff --name-only --diff-filter=U | sed 's/^/- `/; s/$/`/')
        git merge --abort
        report "$sha" "$(printf 'Merging upstream %s into `%s` has conflicts in:\n\n%s\n\nResolve them on a branch from `%s` with `git merge upstream/%s`, porting any React changes to Vue, then open a pull request.' "$sha" "$target" "$conflicts" "$target" "$mirror")"
        exit 1
    fi

    git push origin "$branch"
fi

for stale in $(gh pr list --base "$target" --state open --json headRefName --jq '.[].headRefName | select(startswith("sync/upstream-"))'); do
    [ "$stale" = "$branch" ] || gh pr close "$stale" --comment "Superseded by \`$branch\`."
done

if [ -z "$(gh pr list --head "$branch" --state open --json number --jq '.[0].number // empty')" ]; then
    gh pr create --base "$target" --head "$branch" --title "chore: merge upstream $short" \
        --body "Merges upstream \`$mirror\` up to $sha into \`$target\`. Review it, port any React changes to Vue, and merge once CI passes."
fi

resolve "Upstream $short merges cleanly; see the pull request from \`$branch\`."
