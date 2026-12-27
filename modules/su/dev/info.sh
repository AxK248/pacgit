#!/usr/bin/env bash

shift

get_arch() {
    local raw_arch
    raw_arch=$(arch 2>/dev/null || uname -m 2>/dev/null || printf '%s' "${HOSTTYPE:-unknown}")

    case "$raw_arch" in
        aarch64|arm64)   printf 'aarch64' ;;
        x86_64|amd64)    printf 'x86_64' ;;
        armv7l|armv8l)   printf 'armv7l' ;;
        i386|i686)       printf 'i686' ;;
        *)               printf '%s' "$raw_arch" ;;
    esac
}

get_kernel() {
    local count=0
    for f in .su .sudo .canary; do
        [[ -f "$PACGIT_ROOT/$f" ]] && ((count++))
    done

    if (( count > 1 )); then
        echo -e "${PACGIT_COLOR_RED}[::] ERROR: in $PACGIT_ROOT too many markers of kernels! ${PACGIT_COLOR_RESET}" >&2
        exit 1
    elif [[ -f "$PACGIT_ROOT/.su" ]]; then
        export PACGIT_KERNEL="Developer"
    elif [[ -f "$PACGIT_ROOT/.canary" ]]; then
        export PACGIT_KERNEL="Canary"
    elif [[ -f "$PACGIT_ROOT/.sudo" ]]; then
        export PACGIT_KERNEL="Custom"
    else
        export PACGIT_KERNEL="Standard"
    fi

    printf '%s' "$PACGIT_KERNEL"
}

show_kernel=0
show_system=0
show_ostype=0
show_arch=0
show_all=0

if [[ $# -eq 0 ]]; then
    show_kernel=1
fi

for arg in "$@"; do
    case "${arg,,}" in
        kernel|-k)  show_kernel=1 ;;
        system|-s)  show_system=1 ;;
        ostype|-o)  show_ostype=1 ;;
        arch|-r)    show_arch=1 ;;
        all|-a)     show_all=1 ;;
        -[!-]*)
            flags="${arg#-}"
            for (( i=0; i<${#flags}; i++ )); do
                case "${flags:$i:1}" in
                    k|K) show_kernel=1 ;;
                    s|S) show_system=1 ;;
                    o|O) show_ostype=1 ;;
                    r|R) show_arch=1 ;;
                    a|A) show_all=1 ;;
                    *)
                        echo -e "${PACGIT_COLOR_YELLOW}[::] Usage: pacgit -i <all|-a|system|-s|kernel|-k|ostype|-o|arch|-r> ${PACGIT_COLOR_RESET}"
                        exit 1
                        ;;
                esac
            done
            ;;
        *)
            echo -e "${PACGIT_COLOR_YELLOW}[::] Usage: pacgit -i <all|-a|system|-s|kernel|-k|ostype|-o|arch|-r> ${PACGIT_COLOR_RESET}"
            exit 1
            ;;
    esac
done

if [[ $show_all -eq 1 ]]; then
    echo "kernel=$(get_kernel)"
    echo "system=$PACGIT_OS"
    echo "ostype=$OSTYPE"
    echo "arch=$(get_arch)"
else
    out=()
    [[ $show_kernel -eq 1 ]] && out+=("$(get_kernel)")
    [[ $show_system -eq 1 ]] && out+=("$PACGIT_OS")
    [[ $show_ostype -eq 1 ]] && out+=("$OSTYPE")
    [[ $show_arch -eq 1 ]]   && out+=("$(get_arch)")

    echo "${out[*]}"
fi
