#!/usr/bin/env bash

AUTHOR="$2"
REPO="$3"
BRANCH="$4"

if [ "$2/$3" == "AxK248/module-extra" ]; then
        git clone -b module-extra https://github.com/AxK248/pacgit "$PACGIT_REPOS/module-extra"
        exit 0
fi

if [ -z "$AUTHOR" ] || [ -z "$REPO" ]; then
        echo "Author and/or repository from github not printed. For installing use: pacgit -S <author> <repo> [branch]"
        exit 1
fi

URL="https://github.com/$AUTHOR/$REPO"

cd "$PACGIT_REPOS" || exit 1


if [ -n "$BRANCH" ]; then
        echo ":: Cloning $AUTHOR/$REPO (branch: $BRANCH)..."
        git clone -b "$BRANCH" "$URL"
        exit 0
else
        echo ":: Cloning $AUTHOR/$REPO..."
        git clone "$URL"
        exit 0
fi
