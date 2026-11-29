#!/usr/bin/env bash

AUTHOR="$2"
REPO="$3"
BRANCH="$4"

if [ -z "$AUTHOR" ] || [ -z "$REPO" ]; then
        echo "Author and/or repository from github not printed. For installing use: pacgit -S <author> <repo> [branch]"
        exit 1
fi

URL="https://github.com/$AUTHOR/$REPO"

cd "$PACGIT_REPOS" || exit 1

if [ -n "$BRANCH" ]; then
        echo ":: Cloning $AUTHOR/$REPO (branch: $BRANCH)..."
        git clone -b "$BRANCH" "$URL"
else
        echo ":: Cloning $AUTHOR/$REPO..."
        git clone "$URL"
fi
