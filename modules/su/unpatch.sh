#!/usr/bin/env bash

LINK_PATH="$PACGIT_ROOT/bin"
DEFAULT_PATH="$PACGIT_REPOS/kernel"
DELETED_KERNEL="$(gitpac su info kernel)"

if [ ! -d "$DEFAULT_PATH" ]; then
	echo "ERROR: Default 'kernel' not found in $PACGIT_REPOS"
	exit 1
fi

if [ -L "$LINK_PATH" ] || [ -d "$LINK_PATH" ]; then
	if [[ "$PACGIT_OS" == "windows" ]]; then
		WIN_LINK=$(cygpath -w "$LINK_PATH")
		cmd.exe //c "rmdir "$WIN_LINK"" 2>/dev/null || rm -rf "$LINK_PATH"
	else
		rm -rf "$LINK_PATH"
	fi
fi

rm -f "$PACGIT_ROOT/.su" "$PACGIT_ROOT/.sudo" "$PACGIT_ROOT/.canary"

case "$PACGIT_OS" in
	windows)
		WIN_LINK=$(cygpath -w "$LINK_PATH")
		WIN_DEFAULT=$(cygpath -w "$DEFAULT_PATH")
		cmd.exe //c "mklink /J "$WIN_LINK" "$WIN_DEFAULT"" >/dev/null
		;;
	linux)
		ln -s "$DEFAULT_PATH" "$LINK_PATH"
		;;
	*)
		echo "ERROR: Unknown OS ($PACGIT_OS)"
		exit 1
		;;
esac

rm -f "$PACGIT_ROOT/.su" "$PACGIT_ROOT/.canary"
echo "$DELETED_KERNEL kernel unpatched, standard kernel restored!"
