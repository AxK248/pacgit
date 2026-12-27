#!/usr/bin/env bash

MODE="make"; ACTION="install"; NOCONFIRM=false; ARGS=()
for arg in "$@"; do
    case "$arg" in
        -Sm|--sync-make|-Sbm|--sync-bin-make) MODE="sync" ;;
        -lm|--local-make) MODE="local" ;;
        -m|--make) MODE="make" ;;
        --remove) ACTION="remove" ;;
        --noconfirm|-y) NOCONFIRM=true ;;
        *) ARGS+=("$arg") ;;
    esac
done
set -- "${ARGS[@]}"

[ "$MODE" != "local" ] && [ $# -eq 0 ] && echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -m [--remove] <repo|user/pkg> [repo ...]$PACGIT_COLOR_RESET" && exit 1

STATE_DIR="$PACGIT_REPOS/.pcgbuilded"
USER_BIN="$HOME/.local/bin"
SUDO_CMD="sudo"; [ "$PACGIT_OS" == "windows" ] && SUDO_CMD="$PACGIT_ROOT/windows/gsudo.exe"
mkdir -p "$STATE_DIR" "$USER_BIN"

can_write() {
    local d="$1"
    while [ ! -e "$d" ] && [ "$d" != "/" ] && [ "$d" != "." ]; do d=$(dirname "$d"); done
    if [ "$PACGIT_OS" == "windows" ]; then
        local probe="$d/.pacgit_write_test_$$"
        touch "$probe" 2>/dev/null && { rm -f "$probe"; return 0; } || return 1
    else
        [ -w "$d" ]
    fi
}

run_elevated() {
    echo -e "$PACGIT_COLOR_YELLOW$[::] Root privileges required $PACGIT_COLOR_RESET"
    if [ "$PACGIT_OS" == "windows" ]; then
        "$SUDO_CMD" bash -c "$(printf '%q ' "$@")"
    else
        "$SUDO_CMD" "$@"
    fi
}

pac_install() {
    local src="$1" dst="$2" dir; dir=$(dirname "$dst")
    if can_write "$dir"; then
        mkdir -p "$dir" && cp -rf "$src" "$dst" || return 1
        if [[ "$PACGIT_OS" == "linux" && -f "$dst" ]]; then chmod +x "$dst"; fi
    else
        run_elevated mkdir -p "$dir" && run_elevated cp -rf "$src" "$dst" || return 1
        if [[ "$PACGIT_OS" == "linux" && -f "$dst" ]]; then run_elevated chmod +x "$dst"; fi
    fi
}

pac_remove() {
    [ ! -e "$1" ] && return 0
    if can_write "$(dirname "$1")"; then
        rm -rf "$1"
    else
        run_elevated rm -rf "$1"
    fi
}

pac_link() {
    local abs; abs=$(readlink -f "$1" 2>/dev/null || echo "$1")
    local name="${2:-$(basename "$1")}"
    if [ "$PACGIT_OS" == "linux" ]; then
        if [ -d "$abs" ]; then
            shell-path add "$abs"
        else
            ln -sf "$abs" "$USER_BIN/$name" && echo "[::] Linked '$name' -> $abs"
        fi
    elif [ "$PACGIT_OS" == "windows" ]; then
        reg-path add "$abs"
    fi
}

pac_unlink() {
    local abs; abs=$(readlink -f "$1" 2>/dev/null || echo "$1")
    local name="${2:-$(basename "$1")}"
    if [ "$PACGIT_OS" == "linux" ]; then
        if [ -d "$abs" ]; then
            shell-path rm "$abs"
        else
            rm -f "$USER_BIN/$name" && echo "[::] Unlinked '$name' from $USER_BIN"
        fi
    elif [ "$PACGIT_OS" == "windows" ]; then
        reg-path rm "$abs"
    fi
}

download_with_bar() {
    echo -e "$PACGIT_COLOR_BLOW$PACGIT_COLOR_BLUE[::] Downloading $2... $PACGIT_COLOR_RESET"
    if command -v stdbuf >/dev/null 2>&1; then
        curl -fL --progress-bar "$1" -o "$2" 2>&1 | stdbuf -o0 tr '\r' '\n' | awk '
            /#+/ {
                match($0, /#+/); pct = int((RLENGTH / 72) * 100); if (pct > 100) pct = 100
                filled = int((pct * 30) / 100); bar = ""
                for (i = 0; i < 30; i++) bar = bar (i < filled ? "=" : (i == filled && pct < 100 ? ">" : " "))
                printf "\r  [%s] %3d%%", bar, pct; fflush()
            } END { printf "\n" }'
        return "${PIPESTATUS[0]}"
    fi
    curl -fL --progress-bar "$1" -o "$2"
}

fetch_source() {
    local type="${source:-local}"
    if [ "$type" == "local" ]; then
        local src; src=$(readlink -f "$1/${path:-.}" 2>/dev/null)
        [ -z "$src" ] || [ ! -e "$src" ] && echo -e "$PACGIT_COLOR_RED[::] ERROR: Path '${path:-.}' not found $PACGIT_COLOR_RESET" && return 1
        [ -d "$src" ] && cp -rf "$src"/. . 2>/dev/null || cp -rf "$src" .
    elif [ "$type" == "git" ]; then
        local r="${repo:-$url}"; [ -z "$r" ] && echo "$PACGIT_COLOR_RED[::] ERROR: 'repo' or 'url' not set $PACGIT_COLOR_RESET" && return 1
        [[ "$r" != http* ]] && r="https://github.com/$r"
        echo "[::] Cloning $r..."
        git clone --depth 1 ${branch:+-b "$branch"} "$r" . >/dev/null 2>&1 || return 1
    elif [ "$type" == "url" ]; then
        local u_var="url_${PACGIT_OS}" a_var="archive_${PACGIT_OS}"
        local t_url="${!u_var:-$url}" t_arch="${!a_var:-$archive}"
        [ -z "$t_url" ] && echo -e "$PACGIT_COLOR_RED[::] ERROR: 'url' is not set $PACGIT_COLOR_RESET" && return 1
        local fn; fn=$(basename "${t_url%%\?*}"); [ -z "$fn" ] && fn="download.bin"
        download_with_bar "$t_url" "$fn" || return 1
        [ "$t_arch" == "none" ] && return 0
        [ -z "$t_arch" ] && case "$fn" in *.tar.gz|*.tgz) t_arch="tar.gz";; *.tar.xz) t_arch="tar.xz";; *.zip) t_arch="zip";; *.7z) t_arch="7z";; *.rar) t_arch="rar";; esac
        case "$t_arch" in
            tar.gz|tgz) tar -xzf "$fn" && rm -f "$fn" ;;
            tar.xz)     tar -xJf "$fn" && rm -f "$fn" ;;
            tar.bz2)    tar -xjf "$fn" && rm -f "$fn" ;;
            zip)
                if command -v unzip >/dev/null 2>&1; then
                    unzip -q "$fn" && rm -f "$fn"
                elif [ "$PACGIT_OS" == "windows" ]; then
                    powershell.exe -NoProfile -Command "Expand-Archive -Path '$fn' -DestinationPath '.' -Force" && rm -f "$fn"
                else
                    echo -e "$PACGIT_COLOR_RED[::] ERROR: unzip not found $PACGIT_COLOR_RESET" && return 1
                fi
                ;;
            7z)         7z x "$fn" -y >/dev/null && rm -f "$fn" ;;
            rar)        unrar x -o+ "$fn" >/dev/null && rm -f "$fn" ;;
        esac
    fi
    rm -rf .git .github
}

locate_pcgbuild() {
    local t="${1%.pcgbuild}" s="${1##*/}"; s="${s%.pcgbuild}"
    [ "$MODE" == "local" ] && { find "$PWD" -maxdepth 3 \( -iname "PCGBUILD" -o -iname "$t" -o -iname "$t.pcgbuild" \) -type f 2>/dev/null | head -n1; return; }

    for dir in "$t" "$s"; do
        for f in "$PACGIT_REPOS/$dir/PCGBUILD" "$PACGIT_REPOS/$dir/pcgbuild" "$PACGIT_REPOS/$dir/PCGBUILD/PCGBUILD" "$PACGIT_REPOS/$dir/pcgbuild/pcgbuild"; do
            [ -f "$f" ] && echo "$f" && return 0
        done
    done
    [[ "$t" == */* ]] && { find "$PACGIT_REPOS" -maxdepth 8 \( -ipath "*/pcgbuild/$t.pcgbuild" -o -ipath "*/pcgbuild/$t" -o -ipath "*/pcgbuild/$t/pcgbuild" \) -type f 2>/dev/null | sort -u; return; }
    find "$PACGIT_REPOS" -maxdepth 8 \( -ipath "*/pcgbuild/*/$s.pcgbuild" -o -ipath "*/pcgbuild/$s.pcgbuild" -o -ipath "*/pcgbuild/$s" -o -ipath "*/pcgbuild/*/$s/pcgbuild" \) -type f 2>/dev/null | sort -u
}

normalize_id() {
    local d="$1"
    if [[ "$d" =~ /[Pp][Cc][Gg][Bb][Uu][Ii][Ll][Dd]/(.+)$ ]]; then
        d="${BASH_REMATCH[1]}"
    else
        d=$(basename "$d")
    fi
    echo "$d" | sed -E 's/\.[Pp][Cc][Gg][Bb][Uu][Ii][Ll][Dd]$//; s/\/[Pp][Cc][Gg][Bb][Uu][Ii][Ll][Dd]$//'
}

export -f pac_install pac_remove pac_link pac_unlink

process_one() {
    local FILE_ID="${1%.pcgbuild}" SAFE_ID="${1%.pcgbuild}"; SAFE_ID="${SAFE_ID//\//__}"
    local PCG_FILE MATCHES=() DISP=() CHOICE

    if [ "$ACTION" == "remove" ]; then
        PCG_FILE="$STATE_DIR/$SAFE_ID.PCGBUILD"
        if [ ! -f "$PCG_FILE" ]; then
            mapfile -t MATCHES < <(find "$STATE_DIR" -maxdepth 1 \( -name "*__${FILE_ID##*/}.PCGBUILD" -o -name "${FILE_ID##*/}.PCGBUILD" \) 2>/dev/null | sort -u)
            if [ ${#MATCHES[@]} -eq 1 ]; then
                PCG_FILE="${MATCHES[0]}"
            elif [ ${#MATCHES[@]} -gt 1 ]; then
                echo "Multiple installed packages match '$FILE_ID':"
                for i in "${!MATCHES[@]}"; do
                    local c="${MATCHES[$i]##*/}"; c="${c%.PCGBUILD}"; echo "  [$((i+1))] ${c//__/\/}"
                done
                [ "$NOCONFIRM" = true ] && echo -e "$PACGIT_COLOR_RED[::] ERROR: Ambiguous package name. $PACGIT_COLOR_RESET" && return 1
                read -p "Select [1-${#MATCHES[@]}] (or 'q'): " CHOICE
                [[ ! "$CHOICE" =~ ^[0-9]+$ ]] || [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt ${#MATCHES[@]} ] && echo "Canceled." && return 0
                PCG_FILE="${MATCHES[$((CHOICE-1))]}"
            fi
        fi
    else
        mapfile -t MATCHES < <(locate_pcgbuild "$FILE_ID")
        if [ ${#MATCHES[@]} -eq 1 ]; then
            PCG_FILE="${MATCHES[0]}"
            [ "$MODE" != "local" ] && FILE_ID=$(normalize_id "$PCG_FILE")
            SAFE_ID="${FILE_ID//\//__}"
        elif [ ${#MATCHES[@]} -gt 1 ]; then
            echo "Multiple PCGBUILD recipes found for '$FILE_ID':"
            for i in "${!MATCHES[@]}"; do
                local d; d=$(normalize_id "${MATCHES[$i]}")
                DISP+=("$d"); echo "  [$((i+1))] $d"
            done
            [ "$NOCONFIRM" = true ] && echo -e "$PACGIT_COLOR_RED[::] ERROR: Ambiguous package name. $PACGIT_COLOR_RESET" && return 1
            read -p "Select [1-${#MATCHES[@]}] (or 'q'): " CHOICE
            [[ ! "$CHOICE" =~ ^[0-9]+$ ]] || [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt ${#MATCHES[@]} ] && echo "Canceled." && return 0
            PCG_FILE="${MATCHES[$((CHOICE-1))]}"
            FILE_ID="${DISP[$((CHOICE-1))]}"
            SAFE_ID="${FILE_ID//\//__}"
        fi
    fi

    [ ! -f "$PCG_FILE" ] && echo -e "$PACGIT_COLOR_RED[::] ERROR: PCGBUILD not found for '$1' $PACGIT_COLOR_RESET" && return 1

    local ORIGIN_DIR=$(dirname "$PCG_FILE")
    [[ "$(basename "$ORIGIN_DIR")" =~ ^[Pp][Cc][Gg][Bb][Uu][Ii][Ll][Dd]$ ]] && ORIGIN_DIR=$(dirname "$ORIGIN_DIR")

    if [ "$ACTION" == "install" ]; then
        echo -e "=== Preview: PCGBUILD ($FILE_ID) ===\n$(cat "$PCG_FILE")\n=================================="
        if [ "$NOCONFIRM" = false ]; then
            read -p "Build and install '$FILE_ID' on $PACGIT_OS? [y/N]: " confirm
            [[ ! "$confirm" =~ ^[yY]([eE][sS])?$ ]] && echo "Skipped '$FILE_ID'." && return 0
        fi
    fi

    (
        local WORK_DIR=$(mktemp -d "${TMPDIR:-/tmp}/pacgit-${SAFE_ID}.XXXXXX")
        trap 'chmod -R +w "$WORK_DIR" 2>/dev/null; rm -rf "$WORK_DIR"' EXIT

        source="local"; path="."; url=""; repo=""; branch=""; archive=""; depends=()
        . "$PCG_FILE"
        local NAME="${pkgname:-$FILE_ID}"

        if [ "$ACTION" == "install" ]; then
            for dep in "${depends[@]}"; do
                local D_SAFE="${dep%.pcgbuild}"; D_SAFE="${D_SAFE//\//__}"
                if [ ! -f "$STATE_DIR/$D_SAFE.sha256" ] && ! compgen -G "$STATE_DIR/*__${D_SAFE##*/}.sha256" >/dev/null; then
					MODE="make" process_one "$dep" || exit 1
				fi
			done
			cd "$WORK_DIR" || exit 1
			fetch_source "$ORIGIN_DIR" || exit 1
			declare -f "prepare" >/dev/null && { echo ":: [$NAME] prepare()..."; prepare || exit 1; }
			local OLD_PCG="$STATE_DIR/$SAFE_ID.PCGBUILD"
						if [ -f "$OLD_PCG" ]; then
							echo "[::] [$NAME] Removing previous version..."
								(
									cd "$STATE_DIR" || exit 1
									. "$OLD_PCG"
									if declare -f "remove_${PACGIT_OS}" >/dev/null; then
										"remove_${PACGIT_OS}"
									fi
								)
						fi
			declare -f "build_${PACGIT_OS}" >/dev/null && { echo "[::] [$NAME] build_${PACGIT_OS}()..."; "build_${PACGIT_OS}" || exit 1; }
			declare -f "package_${PACGIT_OS}" >/dev/null || { echo "ERROR: package_${PACGIT_OS}() missing"; exit 1; }
			echo "[::] [$NAME] package_${PACGIT_OS}()..."
			"package_${PACGIT_OS}" || exit 1
			STATE_DIR="${STATE_DIR//\\//}"
			PCG_FILE=$(readlink -f "$PCG_FILE" 2>/dev/null || echo "$PCG_FILE")
			local REPO_ROOT=$(readlink -f "$PACGIT_REPOS" 2>/dev/null || echo "${PACGIT_REPOS//\\//}")
			rm -f "$STATE_DIR/$SAFE_ID.PCGBUILD" "$STATE_DIR/$SAFE_ID.sha256" "$STATE_DIR/$SAFE_ID.pcgpath"
			cp -f "$PCG_FILE" "$STATE_DIR/$SAFE_ID.PCGBUILD" || { echo "ERROR: cp failed"; exit 1; }
			sha256sum "$PCG_FILE" | awk '{print $1}' > "$STATE_DIR/$SAFE_ID.sha256"
			echo "${PCG_FILE#"$REPO_ROOT/"}" > "$STATE_DIR/$SAFE_ID.pcgpath"
			echo -e "$PACGIT_COLOR_GREEN[::] Installed '$NAME'!$PACGIT_COLOR_RESET"
		else
			cd "$STATE_DIR" || exit 1
			declare -f "remove_${PACGIT_OS}" >/dev/null || { echo "WARNING: remove_${PACGIT_OS}() missing"; exit 1; }
			echo "[::] [$NAME] remove_${PACGIT_OS}()..." && "remove_${PACGIT_OS}" || exit 1
			rm -f "$PCG_FILE" "${PCG_FILE%.PCGBUILD}.sha256" "${PCG_FILE%.PCGBUILD}.pcgpath"
			echo -e "$PACGIT_COLOR_GREEN[::] Removed '$NAME'.$PACGIT_COLOR_RESET"
		fi
	)
}
TARGETS=()
if [ "$MODE" == "local" ]; then
	[ $# -eq 0 ] && TARGETS=("$(basename "$PWD")") || TARGETS=("$@")
elif [ "$MODE" == "sync" ]; then
	for arg in "$@"; do TARGETS+=("${arg%%@*}"); done
else
	TARGETS=("$@")
fi
for repo in "${TARGETS[@]}"; do process_one "$repo"; done
