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
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	echo "Complete installing"
	exit 0
elif [[ "$OSTYPE" == "linux-gnu"* ]];
then
	echo "Installing pacgit on Linux"
	git clone -b binarys $URL "$PACGIT_ROOT/bin"
	chmod +x "$PACGIT_ROOT/bin/pacgit"
	touch "$PACGIT_ROOT/windows/useless-folder"
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	echo "WARNING: for working pacgit command please add file to /usr/local/bin"
	ln -s "$PACGIT_ROOT/bin" "$PACGIT_ROOT/repos/kernel"
	ln -s "$PACGIT_ROOT/repos" "$HOME/repos-pacgit"
	ln -s "$PACGIT_ROOT/modules" "$HOME/modules-pacgit"
	sudo ln -s "$HOME/.pacgit/bin/pacgit" "/usr/local/bin/pacgit"
	echo "Installing complete!"
	exit 0
fi

case "${EXTRAS,,}" in
    n|no)
        echo "Skipping module-extra."
        ;;
    *)
        echo "Installing module-extra..."
        git clone -b module-extra "$URL" "$PACGIT_ROOT/repos/pacgit"

        export REPOS_DIR="$PACGIT_ROOT/repos"
        export MODULE_DIR="$PACGIT_ROOT/modules"
        bash "$REPOS_DIR/pacgit/pacgit.sh"
        ;;
esac
