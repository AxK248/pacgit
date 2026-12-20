#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	echo "Removing pacgit on Windows (Git Bash)"
	PACGIT_ROOT="$LOCALAPPDATA/Programs/pacgit"
	reg-path rm "$PACGIT_ROOT/windows;$LOCALAPPDATA/Programs/fast-path"
	rm -rf "$PACGIT_ROOT"
	rm -f "$USERPROFILE/pacgit"
	echo "Complete removing"
	exit 0
elif [[ "$OSTYPE" == "linux"* ]]; then
	echo "Removing pacgit on Linux"
	PACGIT_ROOT="$HOME/.local/share/pacgit"
	rm -rf "$PACGIT_ROOT"
	rm -f "$HOME/pacgit"
	rm -f "$HOME/.local/bin/pacgit" "$HOME/.local/bin/gitpac"
	echo "Removing complete!"
	exit 0
fi

echo "WARNING: script can't get information about your system."
