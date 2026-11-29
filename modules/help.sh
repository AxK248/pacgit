#!/usr/bin/env bash

MODULE="$1"

# Вспомогательная функция для получения пути к .help из пустышки
get_stub_help() {
    local orig_sh
    orig_sh=$(grep "^exec bash" "$1" | cut -d'"' -f2)
    echo "${orig_sh%/*}/help/$(basename "${orig_sh%.sh}").help"
}

if [[ -z "$MODULE" ]]; then
    echo "Usage: pacgit help <module>"
    echo
    read -p "Do you want to show all modules help? [y/N]: " ALLHELP

    case "$ALLHELP" in
        [yY]|[yY][eE][sS])
            for file in "$MODULE_HELP"/*.help; do
                [[ -f "$file" ]] || continue
                echo "=== Help for: $(basename "$file" .help) ==="
                cat "$file"
                echo ""
            done

            for stub in "$PACGIT_MODULE"/*.sh; do
                [[ -f "$stub" ]] && grep -q "# STUB:" "$stub" || continue
                ORIG_HELP=$(get_stub_help "$stub")
                if [[ -f "$ORIG_HELP" ]]; then
                    echo "=== Help for: $(basename "$stub" .sh) ==="
                    cat "$ORIG_HELP"
                    echo ""
                fi
            done
            ;;
        *)
            exit 0
            ;;
    esac
    exit 0
fi

SYS_HELP="$MODULE_HELP/$MODULE.help"
STUB_FILE="$PACGIT_MODULE/$MODULE.sh"

if [[ -f "$SYS_HELP" ]]; then
    echo "=== Help for: $MODULE ==="
    cat "$SYS_HELP"
elif [[ -f "$STUB_FILE" ]] && grep -q "# STUB:" "$STUB_FILE"; then
    ORIG_HELP=$(get_stub_help "$STUB_FILE")
    if [[ -f "$ORIG_HELP" ]]; then
        echo "=== Help for: $MODULE ==="
        cat "$ORIG_HELP"
    else
        echo "WARNING: Module '$MODULE' has no help file."
        exit 1
    fi
else
    echo "WARNING: Module help for '$MODULE' not found."
    exit 1
fi
