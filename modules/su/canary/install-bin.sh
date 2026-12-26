#!/usr/bin/env bash
shift

if [ $# -eq 0 ]; then
	echo -e "$PACGIT_COLOR_YELLOW Usage: pacgit -Sb <author> <repo> $PACGIT_COLOR_RESET"
	exit 1
fi

install_one_bin() {
	local AUTHOR="$1"
	local REPO="$2"

	if [ -z "$AUTHOR" ] || [ -z "$REPO" ]; then
		echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -Sb <author> <repo> $PACGIT_COLOR_RESET"
		return 1
	fi

	local API_URL="https://api.github.com/repos/$AUTHOR/$REPO/releases/latest"
	echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Fetching latest release for $AUTHOR/$REPO... $PACGIT_COLOR_RESET"

	local RESPONSE
	RESPONSE=$(curl -sL -H "Accept: application/vnd.github+json" "$API_URL")

	if echo "$RESPONSE" | grep -q '"message":'; then
		local MSG
		MSG=$(echo "$RESPONSE" | grep -m1 '"message":' | cut -d'"' -f4)
		echo -e "$PACGIT_COLOR_RED[::] ERROR: GitHub API returned: $MSG $PACGIT_COLOR_RESET"
		return 1
	fi

	local URLS=()
	while IFS= read -r line; do
		[ -n "$line" ] && URLS+=("$line")
	done < <(echo "$RESPONSE" | grep -oE '"browser_download_url":\s*"[^"]+"' | cut -d'"' -f4)

	if [ ${#URLS[@]} -eq 0 ]; then
		echo -e "$PACGIT_COLOR_RED[::] ERROR: No release assets found in latest release of $AUTHOR/$REPO. $PACGIT_COLOR_RESET"
		return 1
	fi

	echo "Available assets:"
	for i in "${!URLS[@]}"; do
		local FILENAME
		FILENAME=$(basename "${URLS[$i]}")
		echo "  [$((i+1))] $FILENAME"
	done

	local CHOICE
	read -p "Select asset number to download [1-${#URLS[@]}] (or 'q' to cancel): " CHOICE
	if ! [[ "$CHOICE" =~ ^[0-9]+$ ]] || [ "$CHOICE" -lt 1 ] || [ "$CHOICE" -gt ${#URLS[@]} ]; then
		echo "Canceled."
		return 0
	fi

	local SELECTED_URL="${URLS[$((CHOICE-1))]}"
	local ASSET_NAME
	ASSET_NAME=$(basename "$SELECTED_URL")
	local TARGET_DIR="$PACGIT_REPOS/$REPO"

	rm -rf "$TARGET_DIR"
	mkdir -p "$TARGET_DIR/.pacgit"

	echo "[::] Downloading $ASSET_NAME..."
	curl -fL --progress-bar "$SELECTED_URL" -o "$TARGET_DIR/$ASSET_NAME" 2>&1 \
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

	if [ "${PIPESTATUS[0]}" -ne 0 ]; then
		echo -e "$PACGIT_COLOR_RED[!] Failed to download $ASSET_NAME. $PACGIT_COLOR_RESET"
		rm -rf "$TARGET_DIR"
		return 1
	fi

	echo "$AUTHOR/$REPO" > "$TARGET_DIR/.pacgit/source.txt"
	touch "$TARGET_DIR/.pacgit/$ASSET_NAME.txt"

	local ASSET_UPDATED
	ASSET_UPDATED=$(echo "$RESPONSE" | tr '\n' ' ' | grep -oE "\"name\":[[:space:]]*\"$ASSET_NAME\".*?\"browser_download_url\"" | grep -oE '"updated_at":[[:space:]]*"[^"]+"' | cut -d'"' -f4 | head -n1)
	echo "$ASSET_UPDATED" > "$TARGET_DIR/.pacgit/updated_at.txt"


	cd "$TARGET_DIR" || return 1

	case "$ASSET_NAME" in
		*.tar.gz|*.tgz)
			echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Extracting tar.gz... $PACGIT_COLOR_RESET"
			tar -xzf "$ASSET_NAME" && rm -f "$ASSET_NAME"
			;;
		*.tar.xz)
			echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Extracting tar.xz... $PACGIT_COLOR_RESET"
			tar -xJf "$ASSET_NAME" && rm -f "$ASSET_NAME"
			;;
		*.tar.bz2)
			echo -e "[::] Extracting tar.bz2..."
			tar -xjf "$ASSET_NAME" && rm -f "$ASSET_NAME"
			;;
		*.zip)
			echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Extracting zip... $PACGIT_RESET"
			if command -v unzip >/dev/null 2>&1; then
				unzip -q "$ASSET_NAME" && rm -f "$ASSET_NAME"
			else
				powershell.exe -NoProfile -Command "Expand-Archive -Path '$ASSET_NAME' -DestinationPath '.' -Force" && rm -f "$ASSET_NAME"
			fi
			;;
				*.rar)
			echo -e "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Extracting rar... $PACGIT_RESET"
			if command -v unrar >/dev/null 2>&1; then
				unrar x -o+ "$ASSET_NAME" >/dev/null && rm -f "$ASSET_NAME"
			elif command -v 7z >/dev/null 2>&1; then
				7z x "$ASSET_NAME" -y >/dev/null && rm -f "$ASSET_NAME"
			else
				echo -e "$PACGIT_COLOR_YELLOW[::]WARNING: 'unrar' or '7z' not found. Archive kept as $ASSET_NAME. $PACGIT_COLOR_RESET"
			fi
			;;
		*.7z)
			echo "$PACGIT_COLOR_BOLD$PACGIT_COLOR_BLUE[::] Extracting 7z... $PACGIT_COLOR_RESET"
			if command -v 7z >/dev/null 2>&1; then
				7z x "$ASSET_NAME" -y >/dev/null && rm -f "$ASSET_NAME"
			else
				echo -e "$PACGIT_COLOR_YELLOW[::] WARNING: '7z' not found. Archive kept as $ASSET_NAME. $PACGIT_COLOR_RESET"
			fi
			;;
		*.exe|*.AppImage)
			chmod +x "$ASSET_NAME" 2>/dev/null
			read -p "[::] Do you want to run $ASSET_NAME now? [y/N]: " RUN_CHOICE
			case "$RUN_CHOICE" in
				[yY]|[yY][eE][sS])
					echo "[->] Starting $ASSET_NAME..."
					"./$ASSET_NAME" &
					;;
			esac
			;;
		*)
			chmod +x "$ASSET_NAME" 2>/dev/null
			;;
	esac

	echo -e "$PACGIT_COLOR_GREEN[::] Installed $REPO ($ASSET_NAME) into $TARGET_DIR! $PACGIT_COLOR_RESET"
}

if [[ "$1" == */* ]]; then
	for pkg in "$@"; do
		AUTHOR="${pkg%%/*}"
		REPO="${pkg#*/}"
		install_one_bin "$AUTHOR" "$REPO"
	done
else
	install_one_bin "$1" "$2"
fi
