#!/usr/bin/env bash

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
	kernel)
		count=0
		for f in .su .sudo .canary; do
			[[ -f "$PACGIT_ROOT/$f" ]] && ((count++))
		done
		if (( count > 1 )); then
			echo "ERROR: in $PACGIT_ROOT too many markers of kernels!"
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
	system)
		echo "$PACGIT_OS"
		;;
	ostype)
		echo "$OSTYPE"
		;;
	arch)
		get_arch
		;;
	*)
		echo "Usage: pacgit su info <system|kernel|ostype|arch>"
		echo
		echo "kernel=$(gitpac su info kernel)"
		echo "system=$(gitpac su info system)"
		echo "ostype=$OSTYPE"
		echo "arch=$(get_arch)"
		;;
esac
