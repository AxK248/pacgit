#!/usr/bin/env bash

CMD=$1

get_arch() {
    local raw_arch
    raw_arch=$(arch 2>/dev/null || uname -m 2>/dev/null || printf '%s' "${HOSTTYPE:-unknown}")

    case "$raw_arch" in
        aarch64|arm64)   printf 'aarch64' ;;
        x86_64|amd64)    printf 'x86_64' ;;
        armv7l|armv8l)   printf 'armv7l' ;;
        i386|i686)       printf 'i686' ;;
        *)               printf "$raw_arch" ;;
    esac
}


case "${CMD,,}" in
	kernel|""|" "|-k)
		count=0
		for f in .su .sudo .canary; do
			[[ -f "$PACGIT_ROOT/$f" ]] && ((count++))
		done
		if (( count > 1 )); then
			echo -e "$PACGIT_COLOR_RED[::] ERROR: in $PACGIT_ROOT too many markers of kernels! $PACGIT_COLOR_RESET"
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
		echo "$PACGIT_KERNEL"
		;;
	system|-s)
		echo "$PACGIT_OS"
		;;
	ostype|-o)
		echo "$OSTYPE"
		;;
	arch|-r)
		get_arch
		;;
	all|-a)
		echo "kernel=$(gitpac su info kernel)"
		echo "system=$(gitpac su info system)"
		echo "ostype=$OSTYPE"
		echo "arch=$(get_arch)"
		;;
	*)
		echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -i <all|-a|system|-s|kernel|-k|ostype|-o|arch|-r> $PACGIT_COLOR_RESET"
		;;
esac
