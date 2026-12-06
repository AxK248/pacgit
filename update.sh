#!/usr/bin/env bash

update_bin() {
	local dir="${1%/}"
	local repo=$(basename "$dir")
	local slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
	local file=$(basename "$(ls "$dir/.pacgit"/*.txt | grep -v source.txt)" .txt)

	echo "-> Checking $repo ($slug)..."
	local assets=$(curl -sL "https://api.github.com/repos/$slug/releases/latest" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4 | xargs -n1 basename 2>/dev/null)

	if [ -z "$assets" ]; then
		echo "-> Failed to check $repo"
	elif echo "$assets" | grep -Fxq "$file"; then
		echo "-> $repo is up to date"
	else
		echo "-> New release found for $repo!"
		bash "$PACGIT_BIN/install-bin.sh" -Sb "$slug"
	fi
}

if [[ "$1" == "-Syu" ]] || [[ "$1" == "--update" && $# -eq 1 ]]; then
	echo ":: Sync all cloned repositories in $PACGIT_REPOS..."
	for dir in "$PACGIT_REPOS"/*/; do
		if [ -d "$dir/.git" ]; then
			echo "-> Updating $(basename "$dir")..."
			git -C "$dir" pull
		fi
	done

	echo ":: Sync all releases in $PACGIT_REPOS..."
	for dir in "$PACGIT_REPOS"/*/; do
		if [ -d "$dir/.pacgit" ]; then
			update_bin "$dir"
		fi
	done
fi

if [[ "$1" == "-Su" ]] || [[ "$1" == "--update" && $# -gt 1 ]]; then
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

if [[ "$1" == "-Sub" ]] || [[ "$1" == "--update-bin" ]]; then
	shift
	if [[ $# -eq 0 ]]; then
		echo "WARNING: print name of repositories."
		exit 1
	fi

	echo ":: Sync specified releases in $PACGIT_REPOS..."
	for repo in "$@"; do
		dir="$PACGIT_REPOS/$repo"
		if [[ -d "$dir/.pacgit" ]]; then
			update_bin "$dir"
		else
			echo "-> Release $repo not found in $PACGIT_REPOS"
		fi
	done
fi
