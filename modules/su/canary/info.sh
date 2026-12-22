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
		if [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.sudo" && -f "$PACGIT_ROOT/.canary" ]] || [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.sudo" ]] || [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.canary" ]] || [[ -f "$PACGIT_ROOT/.sudo" && -f "$PACGIT_ROOT/.canary" ]]; then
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
		get_uname=farch
		echo "$PACGIT_OS $(get_arch)"
		;;
	ostype)
		echo "$OSTYPE"
		;;
	*)
		echo "Usage: pacgit -i <system|kernel|ostype>"
		echo
		echo "kernel=$(gitpac su info kernel)"
		echo "system=$(gitpac su info system)"
		echo "ostype=$OSTYPE"
		echo
		;;
esac
