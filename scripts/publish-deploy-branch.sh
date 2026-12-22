#!/usr/bin/env bash
# Replaces the contents of the `deploy` branch with the built web app in dist/.
# History is kept (no force push) so Hostinger can pull each new commit.
set -euo pipefail

: "${REPO_URL:?REPO_URL is required}"
: "${GITHUB_SHA:?GITHUB_SHA is required}"

publish_dir="$(mktemp -d)"

# Start from the existing deploy branch, or create it the first time.
if git ls-remote --exit-code --heads "$REPO_URL" deploy > /dev/null; then
  git clone --quiet --depth 1 --branch deploy "$REPO_URL" "$publish_dir"
else
  git init --quiet --initial-branch deploy "$publish_dir"
  git -C "$publish_dir" remote add origin "$REPO_URL"
fi

# Make the branch match dist/ exactly: remove old files, copy the new ones.
find "$publish_dir" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -R dist/. "$publish_dir"/

cd "$publish_dir"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git add --all

if git diff --cached --quiet; then
  echo "Nothing changed in the web build; deploy branch left as is."
  exit 0
fi

git commit --quiet --message "Deploy ${GITHUB_SHA}"
git push --quiet origin deploy
echo "Published ${GITHUB_SHA} to the deploy branch."
