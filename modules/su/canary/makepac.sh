#!/usr/bin/env bash

MODE="make"
[[ "$1" =~ ^(-Sm|--sync-make|-Sbm|--sync-bin-make)$ ]] && MODE="sync"
[[ "$1" =~ ^(-m|--make|-Sm|--sync-make|-Sbm|--sync-bin-make)$ ]] && shift

ACTION="install"
[[ "$1" == "--remove" ]] && ACTION="remove" && shift

[ $# -eq 0 ] && echo "Usage: pacgit -m <repo1> [repo2 ...]" && exit 1

STATE_DIR="$PACGIT_REPOS/.pcgbuilded"
USER_BIN="$HOME/.local/bin"
gsudo="$PACGIT_REPOS/module-extra/modules/su/dev/gsudo.exe"
mkdir -p "$STATE_DIR" "$USER_BIN"

pac_install() {
    local src="$1" dst="$2" dst_dir
    dst_dir=$(dirname "$dst")

    if [[ "$PACGIT_OS" == "linux" ]]; then
        if [ -w "$dst_dir" ] || { [ ! -e "$dst_dir" ] && [ -w "$(dirname "$dst_dir")" ]; }; then
            mkdir -p "$dst_dir" && cp -rf "$src" "$dst"
            [ -f "$dst" ] && chmod +x "$dst"
        else
            echo ":: Root privileges required to install into $dst_dir"
            sudo mkdir -p "$dst_dir" && sudo cp -rf "$src" "$dst"
            [ -f "$dst" ] && sudo chmod +x "$dst"
        fi
    elif [[ "$PACGIT_OS" == "windows" ]]; then
        if [ -w "$dst_dir" ] || { [ ! -e "$dst_dir" ] && [ -w "$(dirname "$dst_dir")" ]; }; then
            mkdir -p "$dst_dir" && cp -rf "$src" "$dst"
        else
            echo ":: Root privileges required to install into $dst_dir"
            $gsudo mkdir -p "$dst_dir" && $gsudo cp -rf "$src" "$dst"
        fi
    fi
}

pac_remove() {
    local target="$1"
    [ ! -e "$target" ] && return 0
    local target_dir
    target_dir=$(dirname "$target")

    if [[ "$PACGIT_OS" == "linux" ]]; then
        if [ -w "$target_dir" ]; then
            rm -rf "$target"
        else
            echo ":: Root privileges required to remove $target"
            sudo rm -rf "$target"
        fi
    elif [[ "$PACGIT_OS" == "windows" ]]; then
        if [ -w "$target_dir" ]; then
            rm -rf "$target"
        else
            echo ":: Root privileges required to remove $target"
            $gsudo rm -rf "$target"
        fi
    fi
}

pac_link() {
    local target_bin="$1"
    local cmd_name="${2:-$(basename "$target_bin")}"
    local abs_target
    abs_target=$(readlink -f "$target_bin" 2>/dev/null || echo "$target_bin")

    if [[ "$PACGIT_OS" == "linux" ]]; then
        ln -sf "$abs_target" "$USER_BIN/$cmd_name"
        echo ":: Linked '$cmd_name' -> $abs_target"
    elif [[ "$PACGIT_OS" == "windows" ]]; then
        local target_dir=$(dirname "$abs_target")
        "$PACGIT_REPOS/windows/register-make.bat" "$abs_target"
    fi

}

pac_unlink() {
    local target_bin="$1"
    local cmd_name="${2:-$(basename "$target_bin")}"
    local abs_target
    abs_target=$(readlink -f "$target_bin" 2>/dev/null || echo "$target_bin")
    if [[ "$PACGIT_OS" == "linux" ]]; then
        if [ -L "$USER_BIN/$cmd_name" ] || [ -e "$USER_BIN/$cmd_name" ]; then
            rm -f "$USER_BIN/$cmd_name"
            echo ":: Unlinked '$cmd_name' from $USER_BIN"
        fi
    elif [[ "$PACGIT_OS" == "windows" ]]; then
        local target_dir=$(dirname "$1")
        "$PACGIT_REPOS/windows/register-unmake.bat" "$abs_target"
    fi

}

export -f pac_install pac_remove pac_link pac_unlink

process_one() {
    local REPO="$1" REPO_DIR="$PACGIT_REPOS/$1"
    local PCG_FILE="$REPO_DIR/PCGBUILD"
    [ "$ACTION" == "remove" ] && PCG_FILE="$STATE_DIR/$REPO.PCGBUILD"

    [ ! -f "$PCG_FILE" ] && echo "ERROR: PCGBUILD not found for '$REPO'" && return 1

    if [ "$ACTION" == "install" ]; then
        echo "=== Preview: PCGBUILD ($REPO) ==="
        cat "$PCG_FILE"
        echo "=================================="
        read -p "Build and install '$REPO' on $PACGIT_OS? [y/N]: " confirm
        [[ ! "$confirm" =~ ^[yY]([eE][sS])?$ ]] && echo "Skipped '$REPO'." && return 0
    fi

    (
        cd "$REPO_DIR" 2>/dev/null || cd "$STATE_DIR" || exit 1
        source "$PCG_FILE"

        if [ "$ACTION" == "install" ]; then
            declare -f "prepare" >/dev/null && { echo ":: [$REPO] prepare()..."; prepare || exit 1; }
            declare -f "build_${PACGIT_OS}" >/dev/null && { echo ":: [$REPO] build_${PACGIT_OS}()..."; "build_${PACGIT_OS}" || exit 1; }
            declare -f "package_${PACGIT_OS}" >/dev/null || { echo "ERROR: package_${PACGIT_OS}() missing"; exit 1; }

            echo ":: [$REPO] package_${PACGIT_OS}()..."
            "package_${PACGIT_OS}" || exit 1

            cp -f "$PCG_FILE" "$STATE_DIR/$REPO.PCGBUILD"
            sha256sum "$PCG_FILE" | awk '{print $1}' > "$STATE_DIR/$REPO.sha256"
            echo ":: Installed '$REPO'!"
        else
            declare -f "remove_${PACGIT_OS}" >/dev/null || { echo "WARNING: remove_${PACGIT_OS}() missing"; exit 1; }
            echo ":: [$REPO] remove_${PACGIT_OS}()..."
            "remove_${PACGIT_OS}" || exit 1
            rm -f "$STATE_DIR/$REPO.PCGBUILD" "$STATE_DIR/$REPO.sha256"
            echo ":: Removed '$REPO'."
        fi
    )
}

TARGETS=()
if [ "$MODE" == "sync" ]; then
    if [[ "$1" == */* ]]; then
        for arg in "$@"; do REST="${arg#*/}"; TARGETS+=("${REST%%@*}"); done
    else
        [ -n "$2" ] && TARGETS+=("$2")
    fi
else
    TARGETS=("$@")
fi

for repo in "${TARGETS[@]}"; do process_one "$repo"; done
