# PacGit — PACkage manager for GIThub

![License](https://img.shields.io/github/license/AxK248/pacgit)
![Shell](https://img.shields.io/badge/launguage-Bash-green.svg)
![Rolling-Release](https://img.shields.io/badge/release-rolling-brightgreen.svg)

A lightweight CLI tool that lets you manage GitHub repositories using familiar `pacman` / `yay` syntax.

**Supported platforms:** Linux, Windows (via Git Bash).

---

## 📦 Installation

### Linux & Windows (Git Bash)
```bash
curl -sL "https://raw.githubusercontent.com/AxK248/pacgit/main/install.sh" | bash
```

### Windows (Scoop)
```bash
scoop install pacgit # Coming soon and in creation
```

---

## 🚀 Usage

| Command | Description | Example |
| :--- | :--- | :--- |
| `pacgit -S <user> <repo> [branch]` | Install a repository | `pacgit -S AxK248 pacgit` |
| `pacgit -Syu` | Update all installed repositories | `pacgit -Syu` |
| `pacgit -R <repo>` | Remove a repository | `pacgit -R pacgit` |
| `pacgit -Q` | List installed repositories | `pacgit -Q` |
| `pacgit <module>` | Run a custom module | `pacgit mymodule` |

---

## 🧩 Custom Modules

You can extend `pacgit` by adding `.sh` scripts into the `modules/` directory. Run them simply by calling their filename without the extension:
```bash
pacgit <module_name>
```
