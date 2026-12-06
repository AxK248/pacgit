#!/usr/bin/env bash

QUIET=false
if [ "$1" == "-Qq" ] || [ "$2" == "-q" ]; then
	QUIET=true
fi

if [ -z "$(ls -A "$PACGIT_REPOS")" ]; then
	[ "$QUIET" = false ] && echo "No installed repositories found"
	exit 0
fi

[ "$QUIET" = false ] && echo

for dir in "$PACGIT_REPOS"/*/; do
	[ -d "$dir" ] || continue
	NAME=$(basename "$dir")

	if [ -d "$dir/.git" ]; then
		if [ "$QUIET" = true ]; then
			echo "$NAME"
		else
			BRANCH=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
			COMMIT=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)
			URL=$(git -C "$dir" remote get-url origin 2>/dev/null)
			echo "$NAME ($COMMIT) --> '$BRANCH' in '$URL'"
		fi
	elif [ -d "$dir/.pacgit" ]; then
		if [ "$QUIET" = true ]; then
			echo "$NAME"
		else
			SOURCE=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
			MARKER=$(find "$dir/.pacgit" -maxdepth 1 -name "*.txt" ! -name "source.txt" | head -n 1)
			ASSET=$(basename "$MARKER" .txt)
			echo "$NAME [bin: $ASSET] --> 'https://github.com/$SOURCE'"
		fi
	fi
done
