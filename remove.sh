#!/usr/bin/env bash

shift

if [ $# -eq 0 ]; then
	echo "Usage: pacgit -R <repo_name> [repo_name]"
	exit 1
fi


for name in "${@:2}"; do
	TARGET="$PACGIT_REPOS/$name"
	if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
		rm -rf "${TARGET%/}"
		echo ":: Repository '$name' deleted."
	else
		echo "WARNING: repository '$name' not found in $PACGIT_REPOS."
	fi
done
