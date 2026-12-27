#!/usr/bin/env bash

shift

COMMANDD="$@"

if [[ -z "$COMMANDD" ]]; then
	printf "$PACGIT_COLOR_YELLOW[::] Usage: pacgit shell <shell> <commands>\r\n"
fi

bash -c "$COMMANDD"
