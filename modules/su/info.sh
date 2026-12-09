#!/usr/bin/env bash

if [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.sudo" && -f "$PACGIT_ROOT/.canary" ]] || [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.sudo" ]] || [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.canary" ]] || [[ -f "$PACGIT_ROOT/.sudo" && -f "$PACGIT_ROOT/.canary" ]]; then
	echo "ERROR: in $PACGIT_ROOT so many markers of kernels!"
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
