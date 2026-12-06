#!/usr/bin/env bash

if [[ -f "$PACGIT_ROOT/.su" && -f "$PACGIT_ROOT/.sudo" ]]; then
	echo "ERROR: Both .su and .sudo exist in $PACGIT_ROOT!"
	exit 1
elif [[ -f "$PACGIT_ROOT/.su" ]]; then
	export PACGIT_KERNEL="Developer"
elif [[ -f "$PACGIT_ROOT/.sudo" ]]; then
	export PACGIT_KERNEL="Custom"
else
	export PACGIT_KERNEL="Standard"
fi

echo "$PACGIT_KERNEL"
