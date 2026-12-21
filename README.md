# PacGit — GitHub Package Manager

Manage GitHub repositories, release binaries, and custom build recipes on Linux and Windows (Git Bash) using familiar pacman-like flags.

## Supported platforms
* Linux (tested on CachyOS)
* Android (tested on Termux on Android 11)
* Windows (tested on Git Bash, MSYS2 UCRT64 with integrated windows path on Windows 11 Pro)

## Install & Remove

* **Install:** 
```bash
bash <(curl -fsSL "https://raw.githubusercontent.com/AxK248/pacgit/refs/heads/main/install")
```
* **Uninstall:**
```bash
bash <(curl -fsSL "https://raw.githubusercontent.com/AxK248/pacgit/refs/heads/main/remove")
```

During setup, PacGit automatically installs [fast-path](https://github.com/AxK248/fast-path) to configure your `PATH` across Bash, Zsh, Fish, and Windows Registry.

![demo.gif](demo.gif)

## Core Commands

* **Sync & Clone:** `pacgit -S <user>/<repo>[@branch]` — clone a repository into local storage.
* **Binary Releases:** `pacgit -Sb <user>/<repo>` — fetch and unpack the latest release asset.
* **Build & Link** (`makepac`):** `pacgit -m <pkg>` or `pacgit -Sm <user>/<repo>` — build from a `PCGBUILD` recipe (`-lm` builds from the current folder; add `--noconfirm` to skip prompts).
* **Updates:** `pacgit -Syu` updates all repos, release binaries, and changed `PCGBUILD` hashes; `pacgit -Su <pkg>` updates specific items.
* **Queries:** `pacgit -Q` lists all installed items (`-Qq` for names only, `-Qm` for built packages).
* **Removal:** `pacgit -R <repo>` deletes a repo, `pacgit -Rm <pkg>` runs its uninstall steps, and `pacgit -Rms <pkg>` removes both.
* **Search & Run:** `pacgit -Ss <query>` searches GitHub; `pacgit --run <repo> [script]` previews and runs a script.

## Writing a `PCGBUILD`

Place a `PCGBUILD` file in your repo root (or inside a `pcgbuild/` folder) to define cross-platform install and removal hooks:

```bash
pkgname="my-tool"
pkgver="1.0.0"
# 1: depends=("package")
# 2: depends=("package" "package2" "package3")
# 3: depends=(
# 		"package"
#		"package2"
#		"package3"
# )

# Type of source (print empty or "local", if collection from files repository):
# 1. local — copy file or folder from repository
# source="local"
# path="."

# 2. url — download file; archive (option): tar.gz | tar.xz | tar.bz2 | zip | 7z | rar
# source="url"
# url="https://example.com"
# archive="tar.gz"

# 3. git — clone external repository (ideal for pcghub recipes)
# source="git"
# repo="username/repo"
# branch="main" # optional

# --- LINUX ---
# build_linux() {
#	gcc main.c -o my-tool
# }

package_linux() { # if you want to a folder download just in link add folder's path
	pac_install "./my-tool" "/usr/local/bin/my-tool"
#	pac_link "/usr/local/bin/my-tool"
}

remove_linux() {
#	pac_unlink "/usr/local/bin/my-tool"
	pac_remove "/usr/local/bin/my-tool"
}

# --- WINDOWS ---
# build_windows() {
#	gcc main.c -o my-tool.exe
# }

package_windows() { # folder support
	pac_install "./my-tool.exe" "$LOCALAPPDATA/Programs/my-tool/my-tool.exe"
	pac_link "$LOCALAPPDATA/Programs/my-tool"
}

remove_windows() { # folder support
	pac_unlink "$LOCALAPPDATA/Programs/my-tool"
	pac_remove "$LOCALAPPDATA/Programs/my-tool"
}

```

## Extensions & Kernels

Drop custom `.sh` scripts into `modules/` to run them via `pacgit <name>`, or install `module-extra` during setup for kernel switching (`pacgit su`), module management, and help docs.


## More interesting here:

 • [module-extra](https://github.com/AxK248/pacgit/tree/module-extra)
 • [fast-path](https://github.com/AxK248/fast-path)
 • [PCGHUB](https://github.com/AxK248/pacgit/tree/pcghub)

## My social
 • [Telegram](https://t.me/ag248ag)
 • [Twitch](https://twitch.tv/ag248ag)
