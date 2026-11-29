#!/usr/bin/env bash


if [ -z "$(ls -A "$PACGIT_REPOS")" ]; then
	echo "No installed repositories found"
	exit 0
fi

echo

for dir in "$PACGIT_REPOS"/*/; do
	if [ -d "$dir/.git" ]; then
		NAME=$(basename "$dir")
		echo "$NAME"
	fi
done
