#!/usr/bin/env bash


if [ -z "$(ls -A "$PACGIT_REPOS")" ]; then
	echo "No installed repositories found"
	exit 0
fi

echo

for dir in "$PACGIT_REPOS"/*/; do
	if [ -d "$dir/.git" ]; then
		NAME=$(basename "$dir")
		BRANCH=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
		COMMIT=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)
		URL=$(git -C "$dir" remote get-url origin 2>/dev/null)
		echo "$NAME ("$COMMIT") --> '$BRANCH' in '$URL'"
	fi
done
