# PacGit — PACkage manager for GIThub

![License](https://img.shields.io/github/license/AxK248/pacgit)
![Shell](https://img.shields.io/badge/language-Bash-green.svg)
![Rolling-Release](https://img.shields.io/badge/release-rolling-brightgreen.svg)

A lightweight CLI tool that lets you manage GitHub repositories using familiar `pacman` / `yay` syntax.

**Supported platforms:** Linux, Windows (via Git Bash).

---

## 📦 Installation

### Linux & Windows (Git Bash) Installer
```bash
bash <(curl -fssL "https://raw.githubusercontent.com/AxK248/pacgit/main/install.sh")
```
### Linux & Windows (Git Bash) Uninstaller
```bash
bash <(curl -fssL "https://raw.githubusercontent.com/AxK248/pacgit/main/uninstall.sh")
```
---

### Mini Demo
![demo.gif](demo.gif)

## 🚀 Usage

| Command | Description | Example |
| :--- | :--- | :--- |
| `pacgit -S <user> <repo> [branch]` | Install a repository | `pacgit -S AxK248 pacgit module-extra` |
| `pacgit -Sb <user> <repo>` | Install a repository release (only latest) | `pacgit -Sb someone project` |
| `pacgit -Syu` | Update all installed repositories and releases | `pacgit -Syu` |
| `pacgit -Su <repos>` | Update specified repositories | `pacgit -Su kernel` |
| `pacgit -Sub <repos>` | Update specified repositories-releases | `pacgit -Sub project` |
| `pacgit -Ss <query>` | Search in github | `pacgit -Ss pacgit` |
| `pacgit -R <repos>` | Remove a repository | `pacgit -R pacgit` |
| `pacgit -Q` | List installed repositories | `pacgit -Q` |
| `pacgit -Qq` | List installed repositories only folders-name | `pacgit -Qq` | 
| `pacgit --run` | Starting a bash script from repositories | `pacgit --run module-extra` |
| `pacgit <module>` | Run a custom module | `pacgit module` |

---

## 🧩 Custom Modules

You can extend `pacgit` by adding `.sh` scripts into the `modules/` directory. Run them simply by calling their filename without the extension:
```bash
pacgit <module_name>
```
### Custom Modules from my module-extra

| Command | Description | Example |
| :--- | :--- | :--- |
| `pacgit module <add \| rm \| ls> <module> <repo>` | Manage external modules from installed repositories | `pacgit module add help module-extra` |
| `pacgit help <module>` | Print module documentation from `modules/help` | `pacgit help module` |
| `pacgit reset <repo>` | Restore repository to default (branch saves, reset only your local changes) | `pacgit reset kernel` |
| `pacgit run <shell> <repo> <file \| path to file from repo>` | Run a script from repositories with any shell | `pacgit run bash kernel pacgit` |
| `pacgit su <info \| install \| uninstall \| patch \| unpatch> <path to folder in repo \| repo>` | Change kernel on develop kernel or installed repository | `pacgit su install kernel` |
