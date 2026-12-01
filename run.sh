#!/usr/bin/env bash

MODULE_REPO="$1"
MODULE_PACKAGE="$2"
MODULE_INSTALL="$PACGIT_REPOS/$MODULE_REPO"

if [[ -z "$MODULE_REPO" ]]; then
    echo "WARNING: No chosen repository. Use: pacgit --run <repo> [file.sh]"
    exit 1
fi

# 1. Если имя файла указали — ищем и запускаем его
if [[ -n "$MODULE_PACKAGE" ]]; then
    TARGET_FILE="$MODULE_INSTALL/$MODULE_PACKAGE"
    if [[ ! -f "$TARGET_FILE" ]]; then
        echo "ERROR: File '$MODULE_PACKAGE' not found in '$MODULE_REPO'"
        exit 1
    else
        echo "=== Preview: $MODULE_PACKAGE ==="
        cat "$TARGET_FILE"
        echo "================================"

        read -p "Do you want to start this package? [y/N]: " choice

        case "$choice" in
            [yY]|[yY][eE][sS])
                echo "Starting script..."
                cd "$MODULE_INSTALL" && bash "$MODULE_PACKAGE" "${@:3}"
                exit 0
                ;;
            *)
                echo "Canceled."
                exit 0
                ;;
        esac
    fi
fi

# 2. Если имя файла НЕ указали — запускаем стандартный pacgit.sh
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
        cd "$MODULE_INSTALL" && bash "pacgit.sh" "${@:2}"
        ;;
    *)
        echo "Canceled."
        exit 0
        ;;
esac
