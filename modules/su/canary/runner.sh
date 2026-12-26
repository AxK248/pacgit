#!/usr/bin/env bash

MODULE_REPO="$2"
MODULE_PACKAGE="$3"
MODULE_INSTALL="$PACGIT_REPOS/$MODULE_REPO"

if [[ -z "$MODULE_REPO" ]]; then
    echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit --run <repo> [file on bash] $PACGIT_COLOR_RESET"
    exit 1
fi

if [[ -n "$MODULE_PACKAGE" ]]; then
    TARGET_FILE="$MODULE_INSTALL/$MODULE_PACKAGE"
    if [[ ! -f "$TARGET_FILE" ]]; then
        echo -e "$PACGIT_COLOR_RED[::] ERROR: File '$MODULE_PACKAGE' not found in '$MODULE_REPO' $PACGIT_COLOR_RESET"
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
                cd "$MODULE_INSTALL" && bash "$MODULE_PACKAGE" "${@:4}"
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
    echo -e "$PACGIT_COLOR_RED[::] ERROR: Default 'pacgit.sh' not found in '$MODULE_REPO' $PACGIT_COLOR_RESET"
    exit 1
fi

echo "=== Preview: pacgit.sh from $MODULE_REPO ==="
echo
cat "$MODULE_INSTALL/pacgit.sh"
echo
echo "============================================"

read -p "Do you want to start this package? [y/N]: " standard

case "$standard" in
    [yY]|[yY][eE][sS])
        echo "Starting script..."
        cd "$MODULE_INSTALL" && bash "pacgit.sh" "${@:4}"
        ;;
    *)
        echo "Canceled."
        exit 0
        ;;
esac
