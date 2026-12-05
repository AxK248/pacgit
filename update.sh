#!/usr/bin/env bash

if [[ "$1" == "-Syu" ]] || [[ "$1" == "--update" && $# -eq 1 ]]; then

	echo ":: Sync all cloned repositories in $PACGIT_REPOS..."
	for dir in "$PACGIT_REPOS"/*/; do
		if [ -d "$dir/.git" ] ; then
			echo "-> Updating $(basename "$dir")..."
			git -C "$dir" pull
		fi
	done
fi

if [[ "$1" == "-Su" ]] || [[ $1 == "--update" && $# -gt 1 ]]; then
	shift
	
	if [[ $# -eq 0 ]]; then
		echo "WARNING: print name of repositories."
		exit 1
	fi
	
	echo ":: Sync specified repositories in $PACGIT_REPOS..."
	for repo in "$@"; do
		dir="$PACGIT_REPOS/$repo"
		if [[ -d "$dir/.git" ]]; then
			echo "-> Updating $repo..."
			git -C "$dir" pull
		else
			echo "-> Repository $repo not found in $PACGIT_REPOS"
		fi
	done
fi