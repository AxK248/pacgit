#!/usr/bin/env bash
shift

if [ $# -eq 0 ]; then
	echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -Ss <query> $PACGIT_COLOR_RESET"
	exit 1
fi

QUERY="${*// /+}"
if [[ -z "$LIMIT_QUERY" ]]; then
	LIMIT_QUERY=15
fi
URL="https://api.github.com/search/repositories?q=${QUERY}&per_page=$LIMIT_QUERY"

INSTALLED_LIST=""
if [ -n "$PACGIT_REPOS" ] && [ -d "$PACGIT_REPOS" ]; then
	for dir in "$PACGIT_REPOS"/*/; do
		[ ! -d "$dir" ] && continue
		repo=$(basename "$dir")
		[ "$repo" == ".pcgbuilded" ] && continue

		slug=""
		type=""

		if [ -f "$dir/.pacgit/source.txt" ]; then
			slug=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
			type="release"
		elif [ -d "$dir/.git" ]; then
			remote_url=$(git -C "$dir" remote get-url origin 2>/dev/null)
			slug=$(echo "$remote_url" | sed -E 's#.*github\.com[:/]([^/]+/[^/.]+)(\.git)?$#\1#')
			type="repository"
		fi

		if [ -f "$PACGIT_REPOS/.pcgbuilded/$repo.sha256" ]; then
			type="PCGBUILD"
		fi

		if [ -n "$slug" ] && [ -n "$type" ]; then
			INSTALLED_LIST+="${slug,,}|${type}"$'\n'
		fi
	done
fi

echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Searching GitHub for '$*'... $PACGIT_COLOR_RESET"
curl -sL "$URL" | awk -F'"' -v inst="$INSTALLED_LIST" '
	BEGIN {
		n = split(inst, lines, "\n")
		for (i = 1; i <= n; i++) {
			if (lines[i] != "") {
				split(lines[i], kv, "|")
				installed[kv[1]] = kv[2]
			}
		}
	}
	/"full_name":/ { name=$4 }
	/"description":/ {
		if ($0 ~ /"description": null/) desc="No description"
		else desc=$4
	}
	/"stargazers_count":/ {
		match($0, /[0-9]+/)
		stars=substr($0, RSTART, RLENGTH)
		
		tag=""
		lname=tolower(name)
		if (lname in installed) {
			tag = sprintf(" \033[1;36m[installed: %s]\033[0m", installed[lname])
		}
		
		printf "\033[1;32m%s\033[0m [★ %s]%s\n    %s\n", name, stars, tag, desc
	}
'
