#!/usr/bin/env bash


if [ -z "$(ls -A "$REPOS_DIR")" ]; then
	echo "No installed repositorys found"
	exit 0
fi


for dir in "$REPOS_DIR"/*/; do
	if [ -d "$dir/.git" ]; then
		NAME=$(basename "$dir")
		BRANCH=$(git -C "$dir" ver-parse --abbrev-ref HEAD 2>/dev/null
		echo "$NAME ($BRANCH)"
	fi
done
