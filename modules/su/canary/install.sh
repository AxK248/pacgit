#!/usr/bin/env bash

if [[ "$2" == */* ]]; then
        AUTHOR="${2%%/*}"
        REST="${2#*/}"
        if [[ "$REST" == *@* ]]; then
                REPO="${REST%%@*}"
                BRANCH="${REST#*@}"
        else
                REPO="$REST"
                BRANCH=""
        fi
else
        AUTHOR="$2"
        REPO="$3"
        BRANCH="$4"
fi

if [ "${AUTHOR,,}/${REPO,,}/${BRANCH,,}" == "axk248/pacgit/module-extra" ]; then
        echo -e "$PACGIT_BLOW$PACGIT_BLUE[::] Cloning $AUTHOR/$REPO (branch: $BRANCH)... $PACGIT_RESET"
        git clone -b module-extra https://github.com/AxK248/pacgit "$PACGIT_REPOS/module-extra"
        exit 0
fi

if [ "${AUTHOR,,}/${REPO,,}/${BRANCH,,}" == "axk248/pacgit/pcghub" ]; then
		echo -e "$PACGIT_BLOW$PACGIT_BLUE[::] Cloning $AUTHOR/$REPO (branch: $BRANCH)... $PACGIT_RESET"
		git clone -b pcghub https://github.com/AxK248/pacgit "$PACGIT_REPOS/pcghub"
		exit 0
fi

if [ -z "$AUTHOR" ] || [ -z "$REPO" ]; then
        echo -e "$PACGIT_YELLOW[::] Usage: pacgit -S <author> <repo> [branch] $PACGIT_RESET"
        exit 1
fi

URL="https://github.com/$AUTHOR/$REPO"

cd "$PACGIT_REPOS" || exit 1


if [ -n "$BRANCH" ]; then
        echo -e "$PACGIT_BLOW$PACGIT_BLUE[::] Cloning $AUTHOR/$REPO (branch: $BRANCH)... $PACGIT_RESET"
        git clone -b "$BRANCH" "$URL"
        exit 0
else
        echo -e "$PACGIT_BLOW$PACGIT_BLUE[::] Cloning $AUTHOR/$REPO... $PACGIT_RESET"
        git clone "$URL"
        exit 0
fi
