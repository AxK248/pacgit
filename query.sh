#!/usr/bin/env bash

update_release() {
	local dir="${1%/}"
	local repo_name=$(basename "$dir")
	local slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
	local marker=$(find "$dir/.pacgit" -maxdepth 1 -name "*.txt" ! -name "source.txt" | head -n 1)
	local current_asset=$(basename "$marker" .txt)

	if [[ -z "$slug" || -z "$current_asset" ]]; then
		echo "-> Metadata missing for $repo_name"
		return
	fi

	echo "-> Checking release for $repo_name ($slug)..."
	local api_url="https://github.com"
	local latest_assets=$(curl -sL "$api_url" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4 | xargs -n1 basename 2>/dev/null)

	if [[ -z "$latest_assets" ]]; then
		echo "   WARNING: Failed to fetch releases for $slug"
		return
	fi

	if echo "$latest_assets" | grep -Fxq "$current_asset"; then
		echo "   Already up to date ($current_asset)."
	else
		echo "   :: New release found! (Old: $current_asset)"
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

	echo ":: Sync all binary releases in $PACGIT_REPOS..."
	for dir in "$PACGIT_REPOS"/*/; do
		if [ -d "$dir/.pacgit" ]; then
			update_release "$dir"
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
		echo "WARNING: print name of release repositories."
		exit 1
	fi

	echo ":: Sync specified binary releases in $PACGIT_REPOS..."
	for repo in "$@"; do
		dir="$PACGIT_REPOS/$repo"
		if [[ -d "$dir/.pacgit" ]]; then
			update_release "$dir"
		else
			echo "-> Release repository $repo not found in $PACGIT_REPOS"
		fi
	done
fi
