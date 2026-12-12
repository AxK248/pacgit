#!/usr/bin/env bash


if [ -z "$BASH_VERSION" ]; then
	exec bash "$0" "$@"
fi


URL="https://github.com/AxK248/pacgit"


if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "cygwin" || "$OSTYPE" == "win32" ]]; then
	echo "Installing pacgit on Windows (Git Bash)"
	PACGIT_ROOT="$USERPROFILE/.local/share/pacgit"
	mkdir -p "$PACGIT_ROOT/repos/kernel"
	mkdir -p "$PACGIT_ROOT/repos/windows"
	mkdir -p "$PACGIT_ROOT/modules"
	rm -rf "$PACGIT_ROOT/repos/kernel"
	rm -rf "$PACGIT_ROOT/repos/windows"
	git clone -b binarys $URL "$PACGIT_ROOT/repos/kernel"
	git clone -b windows $URL "$PACGIT_ROOT/repos/windows"
	chmod +x "$PACGIT_ROOT/repos/windows/pacgit" "$PACGIT_ROOT/repos/windows/gitpac"
	cmd.exe //c "mklink /J "%USERPROFILE%\\.local\\share\\pacgit\\bin" "%USERPROFILE%\\.local\\share\\pacgit\\repos\\kernel""
	cmd.exe //c "mklink /J "%USERPROFILE%\\.local\\share\\pacgit\\windows" "%USERPROFILE%\\.local\\share\\pacgit\\repos\\windows""
	cmd.exe //c "%USERPROFILE%\\.local\\share\\pacgit\\windows\\register-pacgit.bat"
	cmd.exe //c "mklink /J "%USERPROFILE%\\pacgit" "%USERPROFILE%\\.local\\share\\pacgit\\repos""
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
	if [[ ":$PATH:" != *":$LOCAL_BIN:"* ]]; then
		SHELL_NAME=$(basename "${SHELL:-bash}")
		case "$SHELL_NAME" in
			zsh)  RC_FILE="$HOME/.zshrc" ;;
			bash) RC_FILE="$HOME/.bashrc" ;;
			fish) RC_FILE="$HOME/.config/fish/config.fish" ;;
			*)    RC_FILE="$HOME/.profile" ;;
		esac

		if [ "$SHELL_NAME" = "fish" ]; then
			mkdir -p "$(dirname "$RC_FILE")"
			LINE='fish_add_path "$HOME/.local/bin"'
		else
			LINE='export PATH="$HOME/.local/bin:$PATH"'
		fi

		grep -qxF "$LINE" "$RC_FILE" 2>/dev/null || echo "$LINE" >> "$RC_FILE"
		export PATH="$HOME/.local/bin:$PATH"
		echo "Added $LOCAL_BIN to $RC_FILE. Restart your terminal or run: source $RC_FILE"
	fi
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
