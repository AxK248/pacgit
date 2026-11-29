#!/usr/bin/env bash

CMD="$1"
REPO="$2"
MODULE="${3%.sh}"

case "$CMD" in
    add)
        if [[ -z "$REPO" ]] || [[ -z "$MODULE" ]]; then
            echo "Usage: pacgit module add <repo> <module>"
            exit 1
        fi

        ORIG="$REPOS_DIR/$REPO/modules/$MODULE.sh"
        if [[ ! -f "$ORIG" ]]; then
            echo "WARNING: Module '$MODULE' not found in '$REPO'"
            exit 1
        fi

        cat <<EOF > "$MODULE_DIR/$MODULE.sh"
#!/usr/bin/env bash
# STUB: $REPO
exec bash "$ORIG" "\$@"
EOF
        echo "Module '$MODULE' added."
        ;;

    ls|list)
        echo "=== Installed modules ==="
        for f in "$MODULE_DIR"/*.sh; do
            [[ -f "$f" ]] && grep -q "# STUB:" "$f" && basename "$f" .sh
        done
        ;;

    rm|remove)
        TARGET="$MODULE_DIR/${REPO%.sh}.sh"
        if [[ -f "$TARGET" ]] && grep -q "# STUB:" "$TARGET"; then
            rm -f "$TARGET"
            echo "Module '${REPO%.sh}' removed."
        else
            echo "WARNING: Module '$MODULE' not found."
        fi
        ;;

    *)
        echo "Usage: pacgit module [add <repo> <module> | ls | rm <module>]"
        ;;
esac
