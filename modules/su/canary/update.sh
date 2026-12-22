#!/usr/bin/env bash

check_pcgbuild() {
	local pkg="${1//\//__}"
	local state_dir="$PACGIT_REPOS/.pcgbuilded"
	local old_hash_file="$state_dir/$pkg.sha256"
	local path_file="$state_dir/$pkg.pcgpath"

	[ ! -f "$old_hash_file" ] && return 0

	local disp="${pkg//__/\/}"
	echo ":: Checking PCGBUILD for '$disp'..."

	local pcg_file=""
	[ -f "$path_file" ] && pcg_file="$PACGIT_REPOS/$(cat "$path_file")"
	if [ -z "$pcg_file" ] || [ ! -f "$pcg_file" ]; then
		pcg_file=$(find "$PACGIT_REPOS" -maxdepth 8 \( \
			-path "$PACGIT_REPOS/$disp/PCGBUILD" -o \
			-ipath "*/pcgbuild/$disp" -o \
			-ipath "*/pcgbuild/$disp.pcgbuild" -o \
			-ipath "*/pcgbuild/$disp/pcgbuild" -o \
			-ipath "*/pcgbuild/*/${disp##*/}.pcgbuild" \
		\) -type f 2>/dev/null | head -n1)
	fi

	if [ -z "$pcg_file" ] || [ ! -f "$pcg_file" ]; then
		echo "ERROR: PCGBUILD file is missing for '$disp'!"
		return 1
	fi

	if [ "$(cat "$old_hash_file")" == "$(sha256sum "$pcg_file" | awk '{print $1}')" ]; then
		echo "-> PCGBUILD hash matches, up to date."
	else
		echo "-> PCGBUILD changed, reinstalling '$disp'..."
		pacgit -m --remove "$disp"
		pacgit -m "$disp"
	fi
}

check_all_pcgbuilds() {
	local state_dir="$PACGIT_REPOS/.pcgbuilded"
	[ ! -d "$state_dir" ] && return 0

	for hash_file in "$state_dir"/*.sha256; do
		[ ! -f "$hash_file" ] && continue
		local pkg=$(basename "$hash_file" .sha256)
		check_pcgbuild "$pkg"
	done
}

update_bin() {
	local dir="${1%/}"
	local repo=$(basename "$dir")
	local slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
	local file=$(ls "$dir/.pacgit"/*.txt | xargs -n1 basename | grep -v -E '^(source|updated_at)\.txt$' | sed 's/\.txt$//')
	local local_updated=$(cat "$dir/.pacgit/updated_at.txt" 2>/dev/null)

	echo "-> Checking \"$repo\"..."
	local response=$(curl -sL -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$slug/releases/latest")
	local assets=$(echo "$response" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4 | xargs -n1 basename 2>/dev/null)

	if [ -z "$assets" ]; then
		echo "Failed to check $repo"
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
		echo "Already up to date"
	else
		echo "New release found for $repo!"
		bash pacgit -Sb "$slug"
	fi
}

if [[ "$1" == "-Syu" ]] || [[ "$1" == "--update" && $# -eq 1 ]]; then
	echo ":: Sync all repositories in $PACGIT_REPOS..."
	for dir in "$PACGIT_REPOS"/*/; do
		[ "$(basename "$dir")" == ".pcgbuilded" ] && continue

		if [ -d "$dir/.git" ]; then
			repo=$(basename "$dir")
			echo "-> Updating $repo..."
			git -C "$dir" pull
		elif [ -d "$dir/.pacgit" ]; then
			update_bin "$dir"
		fi
	done

	check_all_pcgbuilds
fi

if [[ "$1" == "-Su" ]] || [[ "$1" == "--update" && $# -gt 1 ]]; then
	shift
	if [[ $# -eq 0 ]]; then
		echo "Usage: pacgit -Su <repo> [repo ...]."
		exit 1
	fi

	echo ":: Sync specified repositories in $PACGIT_REPOS..."
	for repo in "$@"; do
		dir="$PACGIT_REPOS/$repo"
		if [[ -d "$dir/.git" ]]; then
			echo "-> Updating $repo..."
			git -C "$dir" pull
			check_pcgbuild "$repo"
		elif [[ -d "$dir/.pacgit" ]]; then
			update_bin "$dir"
			check_pcgbuild "$repo"
		elif compgen -G "$PACGIT_REPOS/.pcgbuilded/${repo//\//__}.sha256" >/dev/null || compgen -G "$PACGIT_REPOS/.pcgbuilded/*__${repo##*/}.sha256" >/dev/null; then
			for hf in "$PACGIT_REPOS/.pcgbuilded/${repo//\//__}.sha256" "$PACGIT_REPOS/.pcgbuilded"/*__"${repo##*/}".sha256; do
				[ -f "$hf" ] && check_pcgbuild "$(basename "$hf" .sha256)"
			done
		else
			echo "-> Repository $repo not found in $PACGIT_REPOS"
		fi
	done
fi
