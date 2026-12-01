#!/usr/bin/env bash

REPO=$1

if [[ -z "$REPO" ]]; then
    echo "Usage: pacgit reset <repo_name>"
    exit 1
fi

REPO_PATH="$PACGIT_REPOS/$REPO"

if [[ ! -d "$REPO_PATH/.git" ]]; then
    echo "ERROR: Repository '$REPO' not found in $PACGIT_REPOS"
    exit 1
fi

BRANCH=$(git -C "$REPO_PATH" rev-parse --abbrev-ref HEAD)

echo "Resetting '$REPO' to origin/$BRANCH..."
git -C "$REPO_PATH" fetch origin "$BRANCH" && \
git -C "$REPO_PATH" reset --hard "origin/$BRANCH" && \
git -C "$REPO_PATH" clean -fd

echo "Done!"
