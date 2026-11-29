#!/usr/bin/env bash

echo ":: Sync all cloned repositories in $PACGIT_REPOS..."
for dir in "$PACGIT_REPOS"/*/; do
	if [ -d "$dir/.git" ] ; then
		echo "-> Updating $(basename "$dir")..."
		git -C "$dir" pull
	fi
done
