#!/usr/bin/env bash

shift

CMD=$1

get_arch() {
if command -v uname >/dev/null 2>&1; then
	uname -m
elif command -v arch >/dev/null 2>&1; then
	arch
else
	echo "${HOSTTYPE:-unknown}"
fi
}

case "${CMD,,}" in
	kernel|""|" ")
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
		echo "kernel=$(gitpac -i kernel)"
		echo "system=$(gitpac -i system)"
		echo "ostype=$OSTYPE"
		echo "arch=$(get_arch)"
		;;
	*)
		echo -e "$PACGIT_COLOR_YELLOW[::] Usage: pacgit -i <system|-s|kernel|ostype|-o|arch|-r|-a> $PACGIT_COLOR_RESET"
		;;
esac
