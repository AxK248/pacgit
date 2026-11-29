#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


PACGIT_ROOT="$HOME/.pacgit"
URL="https://github.com/AxK248/pacgit"
mkdir -p "$PACGIT_ROOT/bin"
mkdir -p "$PACGIT_ROOT/windows"
mkdir -p "$PACGIT_ROOT/repos"
mkdir -p "$PACGIT_ROOT/modules/help"

if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	echo "Installing pacgit on Windows (Git Bash)"
	git clone -b binarys $URL "$PACGIT_ROOT/bin"
	git clone -b windows $URL "$PACGIT_ROOT/windows"
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\repos\\kernel" "%USERPROFILE%\\.pacgit\\bin""
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\repos\\kernel-win" "%USERPROFILE%\\.pacgit\\windows""
	cmd.exe //c "%USERPROFILE%\\.pacgit\\windows\\register.bat"
	echo "Complete installing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Installing pacgit on Linux"
	git clone -b binarys $URL "$PACGIT_ROOT/bin"
	chmod +x "$PACGIT_ROOT/bin/*"
	touch "$PACGIT_ROOT/windows/useless-folder"
	echo "WARNING: for working pacgit command please add file to /usr/local/bin"
	ln -s "$PACGIT_ROOT/bin" "$PACGIT_ROOT/repos/kernel"
	ln -s "$PACGIT_ROOT/repos" "$HOME/repos-pacgit"
	ln -s "$PACGIT_ROOT/modules" "$HOME/modules-pacgit"
	sudo ln -s "$HOME/.pacgit/bin/pacgit" "/usr/local/bin/pacgit"
	echo "Installing complete!"
fi
