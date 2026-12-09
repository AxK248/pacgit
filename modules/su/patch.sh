#!/usr/bin/env bash
set -e

MODE="$1"

: "${PACGIT_ROOT:?ERROR: PACGIT_ROOT is not set}"
: "${PACGIT_REPOS:?ERROR: PACGIT_REPOS is not set}"

LINK_PATH="$PACGIT_ROOT/bin"
DEFAULT_PATH="$PACGIT_REPOS/kernel"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

check_env() {
	if [ ! -d "$DEFAULT_PATH" ]; then
		echo "ERROR: Default 'kernel' not found in $PACGIT_REPOS"
		exit 1
	fi

	if [ -f "$PACGIT_ROOT/.sudo" ] || [ -f "$PACGIT_ROOT/.su" ] || [ -f "$PACGIT_ROOT/.canary" ]; then
		echo "ERROR: Custom kernel marker already exists in $PACGIT_ROOT (uninstall first)"
		exit 1
	fi
}

clean_link_path() {
	if [ -L "$LINK_PATH" ] || [ -d "$LINK_PATH" ]; then
		if [[ "$PACGIT_OS" == "windows" ]]; then
			WIN_LINK=$(cygpath -w "$LINK_PATH")
			cmd.exe //c "rmdir "$WIN_LINK"" 2>/dev/null || rm -rf "$LINK_PATH"
		else
			rm -rf "$LINK_PATH"
		fi
	fi
}

case "$MODE" in
	[dD][eE][vV])
		gitpac su unpatch > /dev/null
		check_env
		clean_link_path

		cp -r "$DEFAULT_PATH" "$LINK_PATH"
		rm -rf "$LINK_PATH/.git"
		rm -f "$LINK_PATH/pacgit"
		cp "$SCRIPT_DIR/dev/pacgit" "$LINK_PATH/pacgit"
		chmod +x "$LINK_PATH/pacgit" &
		touch "$PACGIT_ROOT/.su"
		echo "Developer kernel patched!"
		;;
	[cC][aA][nN][aA][rR][yY])
		gitpac su unpatch > /dev/null
		check_env
		clean_link_path

		CANARY_TARGET="$PACGIT_REPOS/module-extra/modules/su/canary"
		if [[ "$PACGIT_OS" == "windows" ]]; then
			WIN_LINK=$(cygpath -w "$LINK_PATH")
			WIN_TARGET=$(cygpath -w "$CANARY_TARGET")
			cmd.exe //c "mklink /J "$WIN_LINK" "$WIN_TARGET"" > /dev/null
		else
			ln -s "$CANARY_TARGET" "$LINK_PATH"
		fi
		chmod +x "$CANARY_TARGET/pacgit" &
		touch "$PACGIT_ROOT/.canary"
		echo "Canary kernel patched!"
		;;
	[sS][tT][aA][nN][dD][aA][rR][dD])
		gitpac su unpatch > /dev/null
		echo "Standard kernel patched!"
		;;
	*)
		echo "Usage: pacgit su patch <dev|canary|standard>"
		exit 1
		;;
esac
