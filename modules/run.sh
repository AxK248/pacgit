#!/usr/bin/env bash

SHELLD="$1"
MODULE_REPO="$2"
MODULE_PACKAGE="$3"
MODULE_INSTALL="$PACGIT_REPOS/$MODULE_REPO"

if [[ -z "$MODULE_REPO" ]] || [[ -z "$SHELLD" ]]; then
    echo "Usage: pacgit run <shell> <repo> [file]"
    exit 1
fi

if [[ "$SHELLD" == cmd ]] || [[ "$SHELLD" == cmd.exe ]]; then
	SHELLD="cmd.exe //c"
fi

if [[ -n "$MODULE_PACKAGE" ]]; then
    TARGET_FILE="$MODULE_INSTALL/$MODULE_PACKAGE"
    if [[ ! -f "$TARGET_FILE" ]]; then
        echo "ERROR: File '$MODULE_PACKAGE' not found in '$MODULE_REPO'"
        exit 1
    else
        echo "=== Preview: $MODULE_PACKAGE ==="
        echo
        cat "$TARGET_FILE"
        echo
        echo "================================"

        read -p "Do you want to start this package? [y/N]: " choice

        case "$choice" in
            [yY]|[yY][eE][sS])
                echo "Starting script..."
                cd "$MODULE_INSTALL" && $SHELLD "$MODULE_PACKAGE" "${@:4}"
                exit 0
                ;;
            *)
                echo "Canceled."
                exit 0
                ;;
        esac
    fi
fi

if [[ ! -f "$MODULE_INSTALL/pacgit.sh" ]]; then
    echo "ERROR: Default 'pacgit.sh' not found in '$MODULE_REPO'"
    exit 1
fi

echo "=== Preview: pacgit.sh from $MODULE_REPO ==="
echo
cat "$MODULE_INSTALL/pacgit.sh"
echo
echo "============================================"

read -p "Do you want to start this package? [y/N]: " standard

case "$standard" in
    y|yes)
        echo "Starting script..."
        cd "$MODULE_INSTALL" && $SHELLD "pacgit.sh" "${@:4}"
        ;;
    *)
        echo "Canceled."
        exit 0
        ;;
esac
