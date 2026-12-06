#!/usr/bin/env bash

LINK_PATH="$PACGIT_ROOT/bin"
DEFAULT_PATH="$PACGIT_REPOS/kernel"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ ! -d "$DEFAULT_PATH" ]; then
	echo "ERROR: Default 'kernel' not found in $PACGIT_REPOS"
	exit 1
fi

if [ -f "$PACGIT_ROOT/.sudo" ]; then
	echo "ERROR: .sudo already exists in $PACGIT_ROOT (uninstall custom kernel first)"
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

cp -r "$DEFAULT_PATH" "$LINK_PATH"
rm -rf "$LINK_PATH/.git"

rm -f "$LINK_PATH/pacgit"
cp "$SCRIPT_DIR/pacgit" "$LINK_PATH/pacgit"
chmod +x "$LINK_PATH/pacgit"

touch "$PACGIT_ROOT/.su"
echo "Developer kernel patched!"
