#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


PACGIT_ROOT="$HOME/.pacgit"
URL="https://github.com/AxK248/pacgit"
mkdir -p "$PACGIT_ROOT/bin"
mkdir -p "$PACGIT_ROOT/windows"
mkdir -p "$PACGIT_ROOT/repos"
if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	echo "Installing pacgit on Windows (Git Bash)"
	git clone -b binarys $URL "$PACGIT_ROOT/bin"
	git clone -b windows $URL "$PACGIT_ROOT/windows"
	cp "$PACGIT_ROOT/windows/pacgit.cmd" "$HOME/AppData/Local/Microsoft/WindowsApps/pacgit.cmd"
	cp "$PACGIT_ROOT/bin/pacgit.sh" "$HOME/AppData/Local/Microsoft/WindowsApps/pacgit"
	chmod +x "$HOME/AppData/Local/Microsoft/WindowsApps/pacgit"
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\repos\\kernel" "%USERPROFILE%\\.pacgit\\bin""
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\repos\\windows" "%USERPROFILE%.pacgit\\windows""
	echo "Complete installing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Installing pacgit on Linux"
	git clone -b binarys $URL "$PACGIT_ROOT/bin"
	chmod +x "$PACGIT_ROOT/bin/*"
	touch "$PACGIT_ROOT/windows/useless"
	echo "WARNING: for working pacgit command please add file to /usr/local/bin"
	ln -s "$PACGIT_ROOT/bin" "$PACGIT_ROOT/repos/kernel"
	ln -s "$PACGIT_ROOT/repos" "$HOME/pacgit-repo"
	sudo ln -s "$HOME/.pacgit/bin/pacgit" "/usr/local/bin/pacgit"
	echo "Installing complete!"
fi
