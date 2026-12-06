#!/usr/bin/env bash

CMD="$1"
REPO="$3"
MODULE="${2%.sh}"

case "$CMD" in
    add)
        if [[ -z "$REPO" ]] || [[ -z "$MODULE" ]]; then
            echo "Usage: pacgit module add <module> <repo>"
            exit 1
        fi

        ORIG="$PACGIT_REPOS/$REPO/modules/$MODULE.sh"
        if [[ ! -f "$ORIG" ]]; then
            echo "WARNING: Module '$MODULE' not found in '$REPO'"
            exit 1
        fi

		if [[ -f "$PACGIT_MODULE/$MODULE.sh" ]]; then
			echo "Module '$MODULE' is already exist"
			exit 1
		else
			cat <<EOF > "$PACGIT_MODULE/$MODULE.sh"
#!/usr/bin/env bash
# STUB: $REPO
exec bash "$ORIG" "\$@"
EOF
			echo "Module '$MODULE' added."
			exit 0
		fi
        ;;

    ls|list)
        echo "=== Installed modules ==="
        for f in "$PACGIT_MODULE"/*.sh; do
            [[ -f "$f" ]] && grep -q "# STUB:" "$f" && basename "$f" .sh
        done
        ;;

    rm|remove)
        TARGET="$PACGIT_MODULE/${REPO%.sh}.sh"
        if [[ -f "$TARGET" ]] && grep -q "# STUB:" "$TARGET"; then
            rm -f "$TARGET"
            echo "Module '${REPO%.sh}' removed."
        else
            echo "WARNING: Module '${REPO%.sh}' not found."
        fi
        ;;

    *)
        echo "Usage: pacgit module [add <module> <repo> | ls | rm <module>]"
        ;;
esac
