#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/su" || exit 1

case "$1" in
	patch)     exec bash ./patch.sh "${@:2}" ;;
	unpatch)   exec bash ./unpatch.sh "${@:2}" ;;
	install)   exec bash ./install.sh "${@:2}" ;;
	uninstall) exec bash ./uninstall.sh "${@:2}" ;;
	info)      exec bash ./info.sh "${@:2}" ;;
	""|" ")    echo "Nothing..." ;;
	*)
		echo "WARNING: Command '$1' not found"
		exit 1
		;;
esac
