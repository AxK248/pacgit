#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


PACGIT_ROOT="$HOME/.pacgit"
URL="https://github.com/AxK248/pacgit"
mkdir -p "$PACGIT_ROOT/repos/kernel"
mkdir -p "$PACGIT_ROOT/repos/windows"
mkdir -p "$PACGIT_ROOT/modules"

if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	clear
	echo "Installing pacgit on Windows (Git Bash)"
	git clone -b binarys $URL "$PACGIT_ROOT/repos/kernel"
	git clone -b windows $URL "$PACGIT_ROOT/repos/windows"
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\bin" "%USERPROFILE%\\.pacgit\\repos\\kernel""
	cmd.exe //c "mklink /J "%USERPROFILE%\\.pacgit\\windows" "%USERPROFILE%\\.pacgit\\repos\\windows""
	cmd.exe //c "mklink /J "%USERPROFILE%\\repos-pacgit" "%USERPROFILE%\\.pacgit\\repos""
	cmd.exe //c "mklink /J "%USERPROFILE%\\modules-pacgit" "%USERPROFILE%\\.pacgit\\modules""
	cmd.exe //c "attrib +h "%USERPROFILE%\\.pacgit""
	start cmd.exe //c "%USERPROFILE%\\.pacgit\\windows\\register.bat"
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	case "$EXTRAS" in
		n|no)
			echo "Skipping module-extra."
			;;
		*)
			echo "Installing module-extra..."
			git clone -b module-extra "$URL" "$PACGIT_ROOT/repos/module-extra"

			export PACGIT_REPOS="$PACGIT_ROOT/repos"
			export PACGIT_MODULE="$PACGIT_ROOT/modules"
			bash "$PACGIT_REPOS/module-extra/pacgit.sh"
			;;
	esac
	echo "Complete installing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Installing pacgit on Linux"
	git clone -b binarys $URL "$PACGIT_ROOT/repos/kernel"
	chmod +x "$PACGIT_ROOT/repos/kernel/pacgit"
	touch "$PACGIT_ROOT/repos/windows/useless-folder"
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	case "$EXTRAS" in
		n|no)
			echo "Skipping module-extra."
			;;
		*)
			echo "Installing module-extra..."
			git clone -b module-extra "$URL" "$PACGIT_ROOT/repos/module-extra"

			export PACGIT_REPOS="$PACGIT_ROOT/repos"
			export PACGIT_MODULE="$PACGIT_ROOT/modules"
			bash "$PACGIT_REPOS/module-extra/pacgit.sh"
			;;
	esac
	echo "WARNING: for working pacgit command please add file to /usr/local/bin"
	ln -s "$PACGIT_ROOT/repos/kernel" "$PACGIT_ROOT/bin"
	ln -s "$PACGIT_ROOT/repos" "$HOME/repos-pacgit"
	ln -s "$PACGIT_ROOT/modules" "$HOME/modules-pacgit"
	sudo ln -sfn "$PACGIT_ROOT/bin/pacgit" "/usr/local/bin/pacgit"
	sudo ln -sfn "$PACGIT_ROOT/repos/kernel/pacgit" "/usr/local/bin/gitpac"
	echo "Installing complete!"
	exit 0
fi
