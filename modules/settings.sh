#!/usr/bin/env bash
set -e

: "${PACGIT_ROOT:?ERROR: PACGIT_ROOT is not set}"

# Если pacgit передал имя самого модуля первым аргументом — убираем его
[[ "$1" == "settings" ]] && shift

SETTINGS_FILE="$PACGIT_ROOT/settings"
CMD="$1"
KEY="$2"
VAL="$3"

ensure_settings() {
	if [ ! -f "$SETTINGS_FILE" ]; then
		cat << EOF > "$SETTINGS_FILE"
# Pacgit settings
export KERNEL=\$(gitpac su info)
export LIMIT_QUERY=15
EOF
		echo "-> Auto-created settings file: $SETTINGS_FILE"
	fi
}

ensure_settings

case "$CMD" in
	set)
		if [ -z "$KEY" ] || [ -z "$3" ]; then
			echo "Usage: pacgit settings set <KEY> <VALUE>"
			exit 1
		fi

		shift 2
		VAL="$*"

		if grep -q "^export ${KEY}=" "$SETTINGS_FILE"; then
			grep -v "^export ${KEY}=" "$SETTINGS_FILE" > "${SETTINGS_FILE}.tmp" || true
			mv "${SETTINGS_FILE}.tmp" "$SETTINGS_FILE"
		fi

		printf 'export %s="%s"\n' "$KEY" "$VAL" >> "$SETTINGS_FILE"
		echo "-> Saved: export $KEY=\"$VAL\""
		;;
	get)
		if [ -z "$KEY" ]; then
			echo "Usage: pacgit settings get <KEY>"
			exit 1
		fi
		grep "^export ${KEY}=" "$SETTINGS_FILE" || { echo "ERROR: Key '$KEY' not found"; exit 1; }
		;;
	unset|rm)
		if [ -z "$KEY" ]; then
			echo "Usage: pacgit settings unset <KEY>"
			exit 1
		fi
		if grep -q "^export ${KEY}=" "$SETTINGS_FILE"; then
			grep -v "^export ${KEY}=" "$SETTINGS_FILE" > "${SETTINGS_FILE}.tmp" || true
			mv "${SETTINGS_FILE}.tmp" "$SETTINGS_FILE"
			echo "-> Removed: $KEY"
		else
			echo "ERROR: Key '$KEY' not found"
			exit 1
		fi
		;;
	list|ls)
		echo "=== Settings ($SETTINGS_FILE) ==="
		cat "$SETTINGS_FILE"
		;;
	*)
		echo "Usage: pacgit settings <set|get|rm|ls> "
		exit 1
		;;
esac
