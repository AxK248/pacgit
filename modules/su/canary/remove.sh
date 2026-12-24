#!/usr/bin/env bash

if [ $# -eq 0 ]; then
	echo "$PACGIT_YELLOW[::] Usage: pacgit -R <repo_name> [repo_name] $PACGIT_RESET"
	exit 1
fi


for name in "${@:2}"; do
	TARGET="$PACGIT_REPOS/$name"
	if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
		rm -rf "${TARGET%/}"
		echo "$PACGIT_GREEN[::] Repository '$name' deleted. $PACGIT_RESET"
	else
		echo "$PACGIT_YELLOW[::] WARNING: repository '$name' not found in $PACGIT_REPOS. $PACGIT_RESET"
	fi
done
