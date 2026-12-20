#!/usr/bin/env bash

MODE="make"
ACTION="install"
NOCONFIRM=false
ARGS=()

for arg in "$@"; do
    case "$arg" in
        -Sm|--sync-make|-Sbm|--sync-bin-make)
            MODE="sync"
            ;;
        -lm|--local-make)
            MODE="local"
            ;;
        -m|--make)
            MODE="make"
            ;;
        --remove)
            ACTION="remove"
            ;;
        --noconfirm|-y)
            NOCONFIRM=true
            ;;
        *)
            ARGS+=("$arg")
            ;;
    esac
done

set -- "${ARGS[@]}"

[ "$MODE" != "local" ] && [ $# -eq 0 ] && echo "Usage: pacgit -m <repo> [repo ...]" && exit 1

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
        fast-path add "$abs_target"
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
        fast-path rm "$abs_target"
    fi
}

download_with_bar() {
    local url="$1"
    local out="$2"

    echo "[::] Downloading $out..."
    if command -v stdbuf >/dev/null 2>&1; then
        curl -fL --progress-bar "$url" -o "$out" 2>&1 \
            | stdbuf -o0 tr '\r' '\n' \
            | awk '
                /#+/ {
                    match($0, /#+/)
                    len = RLENGTH
                    pct = int((len / 72) * 100)
                    if (pct > 100) pct = 100
                    filled = int((pct * 30) / 100)
                    bar = ""
                    for (i = 0; i < 30; i++) {
                        if (i < filled) bar = bar "="
                        else if (i == filled && pct < 100) bar = bar ">"
                        else bar = bar " "
                    }
                    printf "\r  [%s] %3d%%", bar, pct
                    fflush()
                }
                END { printf "\n" }
            '
        return "${PIPESTATUS[0]}"
    else
        curl -fL --progress-bar "$url" -o "$out"
        return $?
    fi
}

fetch_source() {
    local base_dir="$1"
    local src_type="${source:-local}"

    if [ "$src_type" == "local" ]; then
        local target_src
        target_src=$(readlink -f "$base_dir/${path:-.}" 2>/dev/null)
        [ -z "$target_src" ] || [ ! -e "$target_src" ] && echo "ERROR: Path '${path:-.}' not found" && return 1

        if [ -d "$target_src" ]; then
            cp -rf "$target_src"/. . 2>/dev/null || true
        else
            cp -rf "$target_src" .
        fi
    elif [ "$src_type" == "url" ]; then
        local u_var="url_${PACGIT_OS}"; local a_var="archive_${PACGIT_OS}"
        local target_url="${!u_var:-$url}"
        local target_arch="${!a_var:-$archive}"
        [ -z "$target_url" ] && echo "ERROR: 'url' is not set" && return 1

        local fname=$(basename "${target_url%%\?*}")
        [ -z "$fname" ] && fname="download.bin"
        download_with_bar "$target_url" "$fname" || {
            echo "[!] Failed to download $fname."
            return 1
        }

        [ "$target_arch" == "none" ] && return 0
        [ -z "$target_arch" ] && case "$fname" in *.tar.gz|*.tgz) target_arch="tar.gz";; *.tar.xz) target_arch="tar.xz";; *.zip) target_arch="zip";; *.7z) target_arch="7z";; *.rar) target_arch="rar";; esac
        case "$target_arch" in
            tar.gz|tgz) tar -xzf "$fname" && rm -f "$fname" ;;
            tar.xz)     tar -xJf "$fname" && rm -f "$fname" ;;
            tar.bz2)    tar -xjf "$fname" && rm -f "$fname" ;;
            zip)        unzip -q "$fname" && rm -f "$fname" ;;
            7z)         7z x "$fname" -y >/dev/null && rm -f "$fname" ;;
            rar)        unrar x -o+ "$fname" >/dev/null && rm -f "$fname" ;;
        esac
    elif [ "$src_type" == "git" ]; then
        local u_var="url_${PACGIT_OS}"
        local target_url="${!u_var:-$url}"
        [ -z "$target_url" ] && echo "ERROR: 'url' is not set" && return 1
        git clone ${branch:+-b "$branch"} "$target_url" _git_src || return 1
        mv _git_src/* _git_src/.* . 2>/dev/null || true
        rmdir _git_src 2>/dev/null || true
    fi
}

locate_pcgbuild() {
    local target="${1%.pcgbuild}"
    if [ "$MODE" == "local" ]; then
        find "$PWD" -maxdepth 3 \( -iname "PCGBUILD" -o -iname "$target" -o -iname "$target.pcgbuild" \) -type f 2>/dev/null | head -n1
    else
        [ -f "$PACGIT_REPOS/$target/PCGBUILD" ] && echo "$PACGIT_REPOS/$target/PCGBUILD" && return 0
        find "$PACGIT_REPOS" -maxdepth 5 \( -ipath "*/pcgbuild/$target" -o -ipath "*/pcgbuild/$target.pcgbuild" -o -ipath "*/pcgbuild/$target/pcgbuild" \) -type f 2>/dev/null | head -n1
    fi
}

export -f pac_install pac_remove pac_link pac_unlink

process_one() {
    local REPO="$1"
    local FILE_ID="${REPO%.pcgbuild}"
    local PCG_FILE

    if [ "$ACTION" == "remove" ]; then
        PCG_FILE="$STATE_DIR/$FILE_ID.PCGBUILD"
    else
        PCG_FILE=$(locate_pcgbuild "$FILE_ID")
    fi

    [ ! -f "$PCG_FILE" ] && echo "ERROR: PCGBUILD not found for '$REPO'" && return 1
    local ORIGIN_DIR=$(dirname "$PCG_FILE")
    [[ "$(basename "$ORIGIN_DIR")" =~ ^[Pp][Cc][Gg][Bb][Uu][Ii][Ll][Dd]$ ]] && ORIGIN_DIR=$(dirname "$ORIGIN_DIR")

    if [ "$ACTION" == "install" ]; then
        echo "=== Preview: PCGBUILD ($FILE_ID) ==="
        cat "$PCG_FILE"
        echo "=================================="
        if [ "$NOCONFIRM" = false ]; then
            read -p "Build and install '$FILE_ID' on $PACGIT_OS? [y/N]: " confirm
            [[ ! "$confirm" =~ ^[yY]([eE][sS])?$ ]] && echo "Skipped '$FILE_ID'." && return 0
        fi
    fi

    (
        local WORK_DIR=$(mktemp -d "${TMPDIR:-/tmp}/pacgit-${FILE_ID}.XXXXXX")
        trap 'chmod -R +w "$WORK_DIR" 2>/dev/null; rm -rf "$WORK_DIR"' EXIT

        source="local"; path="."; url=""; branch=""; archive=""; depends=()
        . "$PCG_FILE"
        local DISPLAY_NAME="${pkgname:-$FILE_ID}"

        if [ "$ACTION" == "install" ]; then
            for dep in "${depends[@]}"; do
                [ ! -f "$STATE_DIR/${dep%.pcgbuild}.sha256" ] && { MODE="make" process_one "$dep" || exit 1; }
            done

            cd "$WORK_DIR" || exit 1
            fetch_source "$ORIGIN_DIR" || exit 1

            declare -f "prepare" >/dev/null && { echo ":: [$DISPLAY_NAME] prepare()..."; prepare || exit 1; }
            declare -f "build_${PACGIT_OS}" >/dev/null && { echo ":: [$DISPLAY_NAME] build_${PACGIT_OS}()..."; "build_${PACGIT_OS}" || exit 1; }
            declare -f "package_${PACGIT_OS}" >/dev/null || { echo "ERROR: package_${PACGIT_OS}() missing"; exit 1; }

            echo ":: [$DISPLAY_NAME] package_${PACGIT_OS}()..."
            "package_${PACGIT_OS}" || exit 1

            cp -f "$PCG_FILE" "$STATE_DIR/$FILE_ID.PCGBUILD"
            sha256sum "$PCG_FILE" | awk '{print $1}' > "$STATE_DIR/$FILE_ID.sha256"
            echo ":: Installed '$DISPLAY_NAME'!"
        else
            cd "$STATE_DIR" || exit 1
            declare -f "remove_${PACGIT_OS}" >/dev/null || { echo "WARNING: remove_${PACGIT_OS}() missing"; exit 1; }
            echo ":: [$DISPLAY_NAME] remove_${PACGIT_OS}()..."
            "remove_${PACGIT_OS}" || exit 1
            rm -f "$STATE_DIR/$FILE_ID.PCGBUILD" "$STATE_DIR/$FILE_ID.sha256"
            echo ":: Removed '$DISPLAY_NAME'."
        fi
    )
}

TARGETS=()
if [ "$MODE" == "local" ]; then
    [ $# -eq 0 ] && TARGETS=("$(basename "$PWD")") || TARGETS=("$@")
elif [ "$MODE" == "sync" ]; then
    if [[ "$1" == */* ]]; then
        for arg in "$@"; do REST="${arg#*/}"; TARGETS+=("${REST%%@*}"); done
    else
        [ -n "$2" ] && TARGETS+=("$2")
    fi
else
    TARGETS=("$@")
fi

for repo in "${TARGETS[@]}"; do process_one "$repo"; done
