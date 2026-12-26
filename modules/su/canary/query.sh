#!/usr/bin/env bash

QUIET=false
ONLY_MADE=false

for arg in "$@"; do
	case "$arg" in
		-Qq|-q) QUIET=true ;;
		-Qm) ONLY_MADE=true ;;
		-Qmq|-Qqm) QUIET=true; ONLY_MADE=true ;;
	esac
done

STATE_DIR="$PACGIT_REPOS/.pcgbuilded"

if [ "$ONLY_MADE" = true ]; then
	if [ ! -d "$STATE_DIR" ] || [ -z "$(ls -A "$STATE_DIR"/*.PCGBUILD 2>/dev/null)" ]; then
		[ "$QUIET" = false ] && echo -e "$PACGIT_COLOR_YELLOW[::] No PCGBUILD packages installed $PACGIT_COLOR_RESET"
		exit 0
	fi

	echo
	for pcg in "$STATE_DIR"/*.PCGBUILD; do
		[ -f "$pcg" ] || continue
		NAME=$(basename "$pcg" .PCGBUILD); NAME="${NAME//__/\/}"

		if [ "$QUIET" = true ]; then
			echo "$NAME"
		else
			PKGVER=$(grep -E '^pkgver=' "$pcg" | cut -d'=' -f2 | tr -d '"'\''')
			echo "$NAME ${PKGVER:+($PKGVER) }[PCGBUILD]"
		fi
	done
	exit 0
fi

if [ -z "$(ls -A "$PACGIT_REPOS" 2>/dev/null)" ]; then
	[ "$QUIET" = false ] && echo -e "$PACGIT_COLOR_YELLOW[::] No installed repositories found $PACGIT_COLOR_RESET"
	exit 0
fi

echo
for dir in "$PACGIT_REPOS"/*/; do
	[ -d "$dir" ] || continue
	NAME=$(basename "$dir")
	[ "$NAME" == ".pcgbuilded" ] && continue

	MADE_TAG=""
	[ -f "$STATE_DIR/$NAME.PCGBUILD" ] && MADE_TAG=" [PCGBUILD]"

	if [ -d "$dir/.git" ]; then
		if [ "$QUIET" = true ]; then
			echo "$NAME"
		else
			BRANCH=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null)
			COMMIT=$(git -C "$dir" rev-parse --short HEAD 2>/dev/null)
			URL=$(git -C "$dir" remote get-url origin 2>/dev/null)
			echo "$NAME ($COMMIT)$MADE_TAG --> '$BRANCH' in '$URL'"
		fi
	elif [ -d "$dir/.pacgit" ]; then
		if [ "$QUIET" = true ]; then
			echo "$NAME"
		else
			SOURCE=$(cat "$dir/.pacgit/source.txt" 2>/dev/null)
			MARKER=$(find "$dir/.pacgit" -maxdepth 1 -name "*.txt" ! -name "source.txt" ! -name "updated_at.txt" | head -n 1)
			ASSET=$(basename "$MARKER" .txt)
			echo "$NAME [bin: $ASSET]$MADE_TAG --> 'https://github.com/$SOURCE'"
		fi
	fi
done
