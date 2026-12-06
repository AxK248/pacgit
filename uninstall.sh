#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	clear
	echo "Removing pacgit on Windows (Git Bash)"
	cmd.exe //c "%USERPROFILE%\\.local\\share\\pacgit\\windows\\unregister.bat"
	PACGIT_ROOT="$USERPROFILE/.local/share/pacgit"
	rm -rf "$PACGIT_ROOT"
	echo "Complete removing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Removing pacgit on Linux"
	PACGIT_ROOT="$HOME/.local/share/pacgit"
	rm -rf "$PACGIT_ROOT"
	sudo rm -rf "/usr/local/bin/pacgit" < /dev/tty
	sudo rm -rf "/usr/local/bin/gitpac" < /dev/tty
	echo "Removing complete!"
	exit 0
fi

echo "WARNING: script can't get information about your system."
