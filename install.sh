#!/usr/bin/env bash

AUTHOR="$1"
REPO="$2"
BRANHC="$3"

if [ -z "$AUTHOR" ] || [ -z "$REPO" ]; then
	echo "Author and/or repository from github not printed. For installing use: pacgit -S <author> <repo> [branch]"
	exit 1
fi


URL="https://github.com/$AUTHOR/$REPO"


cd "$REPOS_DIR" || exit 1


if [ -n "$BRANCH" ]; then
	echo ":: Cloning $AUTHOR/$REPO (branch: $BRANCH)..."
	git clone -b "$BRANCH" "URL"
else
	echo ":: Cloning $AUTHOR/$REPO..."
	git clone "$URL"
fi
