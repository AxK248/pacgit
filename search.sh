#!/usr/bin/env bash

if [ $# -eq 0 ]; then
	echo "Usage: pacgit -Ss <query>"
	exit 1
fi

shift

QUERY="${*// /+}"
if [[ -z "$LIMIT_QUERY" ]]; then
	LIMIT_QUERY=15
fi
URL="https://api.github.com/search/repositories?q=${QUERY}&per_page=$LIMIT_QUERY"

echo ":: Searching GitHub for '$*'..."
curl -sL "$URL" | awk -F'"' '
	/"full_name":/ { name=$4 }
	/"description":/ {
		if ($0 ~ /"description": null/) desc="No description"
		else desc=$4
	}
	/"stargazers_count":/ {
		match($0, /[0-9]+/)
		stars=substr($0, RSTART, RLENGTH)
		printf "\033[1;32m%s\033[0m [★ %s]\n    %s\n", name, stars, desc
	}
'
