#!/usr/bin/env bash

echo ":: Sync all cloned repositorys in $REPOS_DIR..."
for dir in "$REPOS_DIR"/*/; do
	if [ -d "$dir/.git" ] ; then
		echo "-> Updating $(basename "$dir")..."
		git -c "$dir" pull
	fi
done
