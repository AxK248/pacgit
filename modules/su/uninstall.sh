#!/usr/bin/env bash

LINK_PATH="$PACGIT_ROOT/bin"
DEFAULT_PATH="$PACGIT_REPOS/kernel"

if [ ! -d "$DEFAULT_PATH" ]; then
	echo "ERROR: Default 'kernel' not found in $PACGIT_REPOS"
	exit 1
fi

if [ -L "$LINK_PATH" ] || [ -d "$LINK_PATH" ]; then
	rm -rf "$LINK_PATH"
fi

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

rm -f "$PACGIT_ROOT/.sudo"
echo "Restored standard kernel!"
