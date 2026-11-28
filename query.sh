#!/usr/bin/env bash


if [ -z "$(ls -A "$REPOS_DIR")" ]; then
	echo "No installed repositorys found"
	exit 0
fi

echo

for dir in "$REPOS_DIR"/*/; do
	if [ -d "$dir/.git" ]; then
		NAME=$(basename "$dir")
		echo "$NAME"
	fi
done
