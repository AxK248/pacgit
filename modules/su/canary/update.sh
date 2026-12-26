#!/usr/bin/env bash

NOCONFIRM=""
ARGS=()

for arg in "$@"; do
	if [[ "$arg" == "--noconfirm" ]]; then
		NOCONFIRM="--noconfirm"
	else
		ARGS+=("$arg")
	fi
done

set -- "${ARGS[@]}"

check_pcgbuild() {
	local pkg="${1//\//__}"
	local state_dir="$PACGIT_REPOS/.pcgbuilded"
	local old_hash_file="$state_dir/$pkg.sha256"
	local path_file="$state_dir/$pkg.pcgpath"

	[ ! -f "$old_hash_file" ] && return 0

	local disp="${pkg//__/\/}"
	echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Checking PCGBUILD for '$disp'... $PACGIT_COLOR_RESET"

	local pcg_file=""
	if [ -f "$path_file" ]; then
		local rel_path
		rel_path=$(tr -d '\r\n' < "$path_file")
		pcg_file="$PACGIT_REPOS/$rel_path"
	fi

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
		echo -e "$PACGIT_COLOR_RED[::] ERROR: PCGBUILD file is missing for '$disp'! $PACGIT_COLOR_RESET"
		return 1
	fi

	local old_hash
	old_hash=$(awk '{print $1}' "$old_hash_file" | tr -d '\\\r\n')
	local new_hash
	new_hash=$(sha256sum "$pcg_file" | awk '{print $1}' | tr -d '\\\r\n')

	if [ "$old_hash" == "$new_hash" ]; then
		echo "-> PCGBUILD hash matches, up to date."
	else
		echo "-> PCGBUILD changed ($old_hash != $new_hash), reinstalling '$disp'..."
		if [[ -n "$NOCONFIRM" ]]; then
			pacgit -m --noconfirm "$disp"
		else
			pacgit -m "$disp"
		fi
	fi
}

check_all_pcgbuilds() {
	local state_dir="$PACGIT_REPOS/.pcgbuilded"
	[ ! -d "$state_dir" ] && return 0

	for hash_file in "$state_dir"/*.sha256; do
		[ ! -f "$hash_file" ] && continue
		local pkg
		pkg=$(basename "$hash_file" .sha256)
		check_pcgbuild "$pkg"
	done
}

update_bin() {
	local dir="${1%/}"
	local repo
	repo=$(basename "$dir")
	local slug
	slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
	local file
	file=$(ls "$dir/.pacgit"/*.txt | xargs -n1 basename | grep -v -E '^(source|updated_at)\.txt$' | sed 's/\.txt$//')
	local local_updated
	local_updated=$(cat "$dir/.pacgit/updated_at.txt" 2>/dev/null)

	echo "-> Checking \"$repo\"..."
	local response
	response=$(curl -sL -H "Accept: application/vnd.github+json" "https://api.github.com/repos/$slug/releases/latest")
	local assets
	assets=$(echo "$response" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4 | xargs -n1 basename 2>/dev/null)

	if [ -z "$assets" ]; then
		echo -e "$PACGIT_COLOR_RED[::] Failed to check $repo $PACGIT_COLOR_RESET"
		return 1
	fi

	local remote_updated
	remote_updated=$(echo "$response" | awk -v target="$file" '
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
	echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Sync all repositories in $PACGIT_REPOS... $PACGIT_COLOR_RESET"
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
		echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -Su <repo> [repo ...]. $PACGIT_COLOR_RESET"
		exit 1
	fi

	echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Sync specified repositories in $PACGIT_REPOS... $PACGIT_COLOR_RESET"
	for repo in "$@"; do
		dir="$PACGIT_REPOS/$repo"
		pkg_escaped="${repo//\//__}"

		if [[ -d "$dir/.git" ]]; then
			echo "-> Updating $repo..."
			git -C "$dir" pull
		elif [[ -d "$dir/.pacgit" ]]; then
			update_bin "$dir"
		elif [[ -f "$PACGIT_REPOS/.pcgbuilded/$pkg_escaped.sha256" ]]; then
			check_pcgbuild "$repo"
		else
			echo -e "$PACGIT_COLOR_YELLOW -> Repository $repo not found in $PACGIT_REPOS $PACGIT_COLOR_RESET"
		fi
	done
fi
