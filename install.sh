#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


URL="https://github.com/AxK248/pacgit"


if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	echo "Installing pacgit on Windows (Git Bash)"
	PACGIT_ROOT="$LOCALAPPDATA/Programs/pacgit"
	mkdir -p "$PACGIT_ROOT/repos/kernel"
	mkdir -p "$PACGIT_ROOT/repos/windows"
	mkdir -p "$PACGIT_ROOT/modules"
	rm -rf "$PACGIT_ROOT/repos/kernel"
	rm -rf "$PACGIT_ROOT/repos/windows"
	git clone -b binarys $URL "$PACGIT_ROOT/repos/kernel"
	git clone -b windows $URL "$PACGIT_ROOT/repos/windows"
	chmod +x "$PACGIT_ROOT/repos/windows/pacgit" "$PACGIT_ROOT/repos/windows/gitpac"
	cmd.exe //c "mklink /J "%LOCALAPPDATA%\\Programs\\pacgit\\bin" "%LOCALAPPDATA%\\Programs\\pacgit\\repos\\kernel""
	cmd.exe //c "mklink /J "%LOCALAPPDATA%\\Programs\\pacgit\\windows" "%LOCALAPPDATA%\\Programs\\pacgit\\repos\\windows""
	"$PACGIT_ROOT/bin/pacgit" -m fast-path --noconfirm >/dev/null 2>&1
	"$LOCALAPPDATA/Programs/fast-path/reg-path" add "$PACGIT_ROOT/windows;$LOCALAPPDATA/Programs/fast-path"
	cmd.exe //c "mklink /J "%USERPROFILE%\\pacgit" "%LOCALAPPDATA%\\Programs\\pacgit\\repos""
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	case "$EXTRAS" in
		n|no)
			echo "Skipping module-extra."
			;;
		*)
			echo "Installing module-extra..."
			rm -rf "$PACGIT_ROOT/repos/module-extra"
			git clone -b module-extra "$URL" "$PACGIT_ROOT/repos/module-extra"

			export PACGIT_REPOS="$PACGIT_ROOT/repos"
			export PACGIT_MODULE="$PACGIT_ROOT/modules"
			bash "$PACGIT_REPOS/module-extra/pacgit.sh"
			;;
	esac
	echo "Complete installing"
	exit 0
elif [[ "$OSTYPE" == "linux"* ]];
then
	echo "Installing pacgit on Linux"
	PACGIT_ROOT="$HOME/.local/share/pacgit"
	mkdir -p "$PACGIT_ROOT/repos/kernel"
	mkdir -p "$PACGIT_ROOT/modules"
	rm -rf "$PACGIT_ROOT/repos/kernel"
	git clone -b binarys $URL "$PACGIT_ROOT/repos/kernel"
	chmod +x "$PACGIT_ROOT/repos/kernel/pacgit"
	ln -sfn "$PACGIT_ROOT/repos/kernel" "$PACGIT_ROOT/bin"
	LOCAL_BIN="$HOME/.local/bin"
	mkdir -p "$LOCAL_BIN"
	ln -sfn "$PACGIT_ROOT/bin/pacgit" "$LOCAL_BIN/pacgit"
	ln -sfn "$PACGIT_ROOT/repos/kernel/pacgit" "$LOCAL_BIN/gitpac"
	ln -sfn "$PACGIT_ROOT/repos" "$HOME/pacgit"
	"$PACGIT_ROOT/bin/pacgit" -m --noconfirm fast-path >/dev/null 2>&1
	"$HOME/.local/bin/shell-path" add "$HOME/.local/bin"
	read -p "Do you want to install module-extra? [Y/n]: " EXTRAS < /dev/tty
	case "$EXTRAS" in
		n|no)
			echo "Skipping module-extra."
			;;
		*)
			echo "Installing module-extra..."
			rm -rf "$PACGIT_ROOT/repos/module-extra"
			git clone -b module-extra "$URL" "$PACGIT_ROOT/repos/module-extra"

			export PACGIT_REPOS="$PACGIT_ROOT/repos"
			export PACGIT_MODULE="$PACGIT_ROOT/modules"
			bash "$PACGIT_REPOS/module-extra/pacgit.sh"
			;;
	esac
	echo "Installing complete!"
	exit 0
fi

echo "WARNING: script can't get information about your system."
exit 1
