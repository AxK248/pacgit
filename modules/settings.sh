#!/usr/bin/env bash
set -e

SETTINGS_DIR="$PACGIT_ROOT/settings"
SETTING_FILE="$PACGIT_ROOT/setting"
CMD="$1"
KEY="$2"
VAL="$3"

ensure_settings() {
   mkdir -p "$SETTINGS_DIR"
	if [[ ! -f "$SETTING_FILE" ]]; then
		cat << EOF > "$SETTING_FILE"
# PacGit user overrides
export LIMIT_QUERY=15
EOF
		echo "-> Auto-created user setting file: $SETTING_FILE"
	fi
}

resolve_set_file() {
	local file="$1"
	if grep -q "^# STUB:" "$file" 2>/dev/null; then
		local target
		target=$(grep '^source "' "$file" | sed -E 's/^source "(.*)"/\1/')
		[[ -f "$target" ]] && echo "$target" || echo "$file"
	else
		echo "$file"
	fi
}

ensure_settings

case "$CMD" in
	add)
		if [[ -z "$KEY" || -z "$VAL" ]]; then
			echo "Usage: pacgit settings add <KEY> <VALUE>"
			exit 1
		fi

		shift 2
		VAL="$*"

		if grep -q "^export ${KEY}=" "$SETTING_FILE"; then
			grep -v "^export ${KEY}=" "$SETTING_FILE" > "${SETTING_FILE}.tmp" || true
			mv "${SETTING_FILE}.tmp" "$SETTING_FILE"
		fi

		printf 'export %s="%s"\n' "$KEY" "$VAL" >> "$SETTING_FILE"
		echo "-> Saved: export $KEY=\"$VAL\""
		;;
	get)
		if [[ -z "$KEY" ]]; then
			echo "Usage: pacgit settings get <KEY> [--default|-d]"
			exit 1
		fi

		if [[ "$VAL" == "--default" || "$VAL" == "-d" ]]; then
			FOUND=0
			for f in "$SETTINGS_DIR"/*.set; do
				[[ -f "$f" ]] || continue
				REAL_F=$(resolve_set_file "$f")
				if grep -q "^export ${KEY}=" "$REAL_F"; then
					echo "[$(basename "$f")] $(grep "^export ${KEY}=" "$REAL_F")"
					FOUND=1
				fi
			done
			[[ $FOUND -eq 0 ]] && { echo "ERROR: Key '$KEY' not found in defaults"; exit 1; }
		else
			grep "^export ${KEY}=" "$SETTING_FILE" || { echo "ERROR: Key '$KEY' not found in $SETTING_FILE"; exit 1; }
		fi
		;;
	unset|rm)
		if [[ -z "$KEY" ]]; then
			echo "Usage: pacgit settings rm <KEY>"
			exit 1
		fi
		if grep -q "^export ${KEY}=" "$SETTING_FILE"; then
			grep -v "^export ${KEY}=" "$SETTING_FILE" > "${SETTING_FILE}.tmp" || true
			mv "${SETTING_FILE}.tmp" "$SETTING_FILE"
			echo "-> Removed: $KEY"
		else
			echo "ERROR: Key '$KEY' not found"
			exit 1
		fi
		;;
	list|ls)
		if [[ "$KEY" == "--default" || "$KEY" == "-d" ]]; then
			echo "=== Default & Preset Settings ($SETTINGS_DIR/*.set) ==="
			HAS_SETS=0
			for f in "$SETTINGS_DIR"/*.set; do
				[[ -f "$f" ]] || continue
				HAS_SETS=1
				REAL_F=$(resolve_set_file "$f")
				echo "--- $(basename "$f") ---"
				cat "$REAL_F"
				echo ""
			done
			[[ $HAS_SETS -eq 0 ]] && echo "(no .set files installed)"
		else
			echo "=== User Settings ($SETTING_FILE) ==="
			cat "$SETTING_FILE"
		fi
		;;
	install)
		SET_NAME="${KEY%.set}"
		REPO="$VAL"
		if [[ -z "$SET_NAME" || -z "$REPO" ]]; then
			echo "Usage: pacgit settings install <name> <repo>"
			exit 1
		fi

		ORIG="$PACGIT_REPOS/$REPO/settings/$SET_NAME.set"
		if [[ ! -f "$ORIG" ]]; then
			echo "WARNING: Preset '$SET_NAME.set' not found in '$REPO'"
			exit 1
		fi

		TARGET="$SETTINGS_DIR/$SET_NAME.set"
		if [[ -f "$TARGET" ]]; then
			echo "Preset '$SET_NAME' is already installed"
			exit 1
		fi

		cat << EOF > "$TARGET"
# STUB: $REPO
source "$ORIG"
EOF
		echo "-> Installed preset '$SET_NAME' from '$REPO'"
		;;
	uninstall)
		SET_NAME="${KEY%.set}"
		TARGET="$SETTINGS_DIR/$SET_NAME.set"
		if [[ -f "$TARGET" ]] && grep -q "# STUB:" "$TARGET"; then
			rm -f "$TARGET"
			echo "-> Uninstalled preset '$SET_NAME'"
		else
			echo "WARNING: Installed preset '$SET_NAME' not found"
			exit 1
		fi
		;;
	sets)
		echo "=== Installed .set presets ($SETTINGS_DIR) ==="
		for f in "$SETTINGS_DIR"/*.set; do
			[[ -f "$f" ]] && basename "$f" .set
		done
		;;
	*)
		echo "Usage: pacgit settings <add|get|rm|ls [--default|-d]|install|uninstall|sets>"
		exit 1
		;;
esac
