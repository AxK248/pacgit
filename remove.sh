#!/usr/bin/env bash


if [ $# -eq 0 ]; then
	echo "Using: pacgit -R <repo_name> [repo_name]"
	exit 1
fi


for name in "$@"; do
	TARGET="$REPOS_DIR/$name"
	if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
		rm -rf "${TARGET%/}"
		echo ":: Reposetory '$name' deleted."
	else
		echo "WARNING: repository '$name' not found in $REPOS_DIR."
	fi
done
