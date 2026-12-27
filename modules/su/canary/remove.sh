#!/usr/bin/env bash

shift

if [ $# -eq 0 ]; then
	echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -R <repo_name> [repo_name] $PACGIT_COLOR_RESET"
	exit 1
fi


for name in "${@:2}"; do
	TARGET="$PACGIT_REPOS/$name"
	if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
		rm -rf "${TARGET%/}"
		echo -e "$PACGIT_COLOR_GREEN[::] Repository '$name' deleted. $PACGIT_COLOR_RESET"
	else
		echo -e "$PACGIT_COLOR_YELLOW[::] WARNING: repository '$name' not found in $PACGIT_REPOS. $PACGIT_COLOR_RESET"
	fi
done
