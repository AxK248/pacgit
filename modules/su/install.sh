#!/usr/bin/env bash

REPO="$1"
PATH_REPO="$2"
LINK_PATH="$PACGIT_ROOT/bin"
TARGET_PATH="$PACGIT_REPOS/$REPO/$PATH_REPO"
if [[ $REPO == kernel ]]; then
	exec bash gitpac su uninstall
else
	if [ -z "$REPO" ]; then
		echo "Usage: pacgit su install <repo>"
		exit 1
	fi

	if [ ! -d "$TARGET_PATH" ]; then
		echo "ERROR: Repository '$REPO' not found in $PACGIT_REPOS"
		exit 1
	fi

	if [ -f "$PACGIT_ROOT/.su" ]; then
		echo "ERROR: .su already exists in $PACGIT_ROOT (unpatch first)"
		exit 1
	fi

	if [ -L "$LINK_PATH" ] || [ -d "$LINK_PATH" ]; then
		rm -rf "$LINK_PATH" "$PACGIT_ROOT/.su" "$PACGIT_ROOT/.canary"
	fi

	case "$PACGIT_OS" in
		windows)
			WIN_LINK=$(cygpath -w "$LINK_PATH")
			WIN_TARGET=$(cygpath -w "$TARGET_PATH")
			cmd.exe //c "mklink /J "$WIN_LINK" "$WIN_TARGET"" >/dev/null
			;;
		linux)
			ln -s "$TARGET_PATH" "$LINK_PATH"
			;;
		*)
			echo "ERROR: Unknown OS ($PACGIT_OS)"
			exit 1
			;;
	esac

	touch "$PACGIT_ROOT/.sudo"
	echo "Custom kernel '$REPO' installed!"
fi