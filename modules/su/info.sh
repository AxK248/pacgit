#!/usr/bin/env bash

ARG_INFO="$1"

kernel_info() {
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
}

case "${ARG_INFO,,}" in
	kernel)
		kernel_info
		echo "$PACGIT_KERNEL"
		exit 0
		;;
	""|" ")
		kernel_info
		echo KERNEL="$PACGIT_KERNEL"
		exit 0
		;;
	*)
		echo "Usage: pacgit su info <kernel>"
		exit 1
		;;
esac