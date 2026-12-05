#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	clear
	echo "Removing pacgit on Windows (Git Bash)"
	cmd.exe //c "%USERPROFILE%\\.pacgit\\windows\\unregister.bat"
	PACGIT_ROOT="$USERPROFILE/.pacgit"
	rm -rf "$PACGIT_ROOT"
	rm -rf "$USERPROFILE/repos-pacgit"
	rm -rf "$USERPROFILE/modules-pacgit"
	echo "Complete removing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Removing pacgit on Linux"
	PACGIT_ROOT="$HOME/.pacgit"
	rm -rf "$PACGIT_ROOT"
	rm -rf "$HOME/repos-pacgit"
	rm -rf "$HOME/modules-pacgit"
	sudo rm -rf "/usr/local/bin/pacgit" < /dev/tty
	sudo rm -rf "/usr/local/bin/gitpac" < /dev/tty
	echo "Removing complete!"
	exit 0
fi

echo "WARNING: script can't get about your system."
