#!/usr/bin/env bash


if [ -z "$(ls -A "$REPOS_DIR")" ]; then
	echo "Not found installed repositorys."
	exit 0
fi


for dir in "$REPOS_DIR"/*/; then do
	if [ -d "$dir/.git" ]; then
		NAME=$(basename "$dir")
		BRANCH=$(git -C "$dir" ver-parse --abbrev-ref HEAD 2>/dev/null
		echo "$NAME ($BRANCH)"
	fi
done
