#!/usr/bin/env bash

update_bin() {
	local dir="${1%/}"
	local repo=$(basename "$dir")
	local slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
	local file=$(ls "$dir/.pacgit"/*.txt | xargs -n1 basename | grep -v -E '^(source|updated_at)\.txt$' | sed 's/\.txt$//')
	local local_updated=$(cat "$dir/.pacgit/updated_at.txt" 2>/dev/null)

	echo "-> Checking $repo ($slug)..."
	local response=$(curl -sL -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$slug/releases/latest")
	local assets=$(echo "$response" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4 | xargs -n1 basename 2>/dev/null)

	if [ -z "$assets" ]; then
		echo "-> Failed to check $repo"
		return 1
	fi

	local remote_updated=$(echo "$response" | awk -v target="$file" '
		index($0, "\"name\": \"" target "\"") { found=1 }
		found && index($0, "\"updated_at\":") {
			sub(/.*"updated_at":[[:space:]]*"/, "")
			sub(/".*/, "")
			print
			exit
		}
	')
	if echo "$assets" | grep -Fxq "$file" && [ "$local_updated" == "$remote_updated" ]; then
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
