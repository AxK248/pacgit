# PacGit — GitHub Package Manager

Manage GitHub repositories, release binaries, and custom build recipes on Linux and Windows (Git Bash) using familiar pacman-like flags.

## Install & Remove

* **Install:** `bash <(curl -fsSL "https://raw.githubusercontent.com/AxK248/pacgit/refs/heads/main/install.sh")`
* **Uninstall:** `bash <(curl -fsSL "https://raw.githubusercontent.com/AxK248/pacgit/refs/heads/main/uninstall.sh")`

During setup, PacGit automatically installs `fast-path` to configure your `PATH` across Bash, Zsh, Fish, and Windows Registry.

## Core Commands

* **Sync & Clone:** `pacgit -S <user>/<repo>[@branch]` — clone a repository into local storage.
* **Binary Releases:** `pacgit -Sb <user>/<repo>` — fetch and unpack the latest release asset.
* **Build & Link (`makepac`):** `pacgit -m <pkg>` or `pacgit -Sm <user>/<repo>` — build from a `PCGBUILD` recipe (`-lm` builds from the current folder; add `--noconfirm` to skip prompts).
* **Updates:** `pacgit -Syu` updates all repos, release binaries, and changed `PCGBUILD` hashes; `pacgit -Su <pkg>` updates specific items.
* **Queries:** `pacgit -Q` lists all installed items (`-Qq` for names only, `-Qm` for built packages).
* **Removal:** `pacgit -R <repo>` deletes a repo, `pacgit -Rm <pkg>` runs its uninstall steps, and `pacgit -Rms <pkg>` removes both.
* **Search & Run:** `pacgit -Ss <query>` searches GitHub; `pacgit --run <repo> [script]` previews and runs a script.

## Writing a `PCGBUILD`

Place a `PCGBUILD` file in your repo root (or inside a `pcgbuild/` folder) to define cross-platform install and removal hooks:

```bash
pkgname="demo-cli"
pkgver="1.0.0"
source="local" # supports local, url, or git

package_linux() {
    pac_install "./demo-cli" "\$HOME/.local/bin/demo-cli"
}
```

## Extensions & Kernels

Drop custom `.sh` scripts into `modules/` to run them via `pacgit <name>`, or install `module-extra` during setup for kernel switching (`pacgit su`), module management, and help docs.
