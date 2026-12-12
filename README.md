# PacGit — PACkage manager for GIThub

![License](https://img.shields.io/github/license/AxK248/pacgit)
![Shell](https://img.shields.io/badge/language-Bash-green.svg)
![Rolling-Release](https://img.shields.io/badge/release-rolling-brightgreen.svg)

A lightweight CLI tool that lets you manage GitHub repositories using familiar `pacman` / `yay` syntax.

(Note: The source code is split across different branches.
If you want to inspect the project before installing, please check the binarys,
module-extra, and windows branches.)

**Supported platforms:** Linux, Windows (via Git Bash).

---

## Installation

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

## Usage

| Command | Description | Example |
| :--- | :--- | :--- |
| `pacgit -S <user> <repo> [branch]` | Install a repository | `pacgit -S AxK248 pacgit module-extra` |
| `pacgit -Sb <user> <repo>` | Install a repository release (only latest) | `pacgit -Sb someone project` |
| `pacgit -Syu` | Update all installed repositories and releases | `pacgit -Syu` |
| `pacgit -Su <repos>` | Update specified repositories | `pacgit -Su kernel` |
| `pacgit -Ss <query>` | Search in github | `pacgit -Ss pacgit` |
| `pacgit -R <repos>` | Remove a repository | `pacgit -R pacgit` |
| `pacgit -Q` | List installed repositories | `pacgit -Q` |
| `pacgit -Qq` | List installed repositories only folders-name | `pacgit -Qq` | 
| `pacgit --run` | Starting a bash script from repositories | `pacgit --run module-extra` |
| `pacgit <module>` | Run a custom module | `pacgit module` |

---

## Custom Modules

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
| `pacgit su <info \| install \| uninstall \| patch> <path to folder in repo \| repo>` | Change kernel on develop kernel or installed repository | `pacgit su install kernel` |
| `pacgit settings <add \| get \| rm \| ls>` | Set a settings like $PACGIT_\* or just KERNEL=standard | `pacgit settings add MYSETT \$@` |

### Kernels of PacGit

| Kernel | Description | Switch to kernel |
| :--- | :--- | :--- |
| Standard | This is the standard kernel that is set by default. | `<pacgit \| gitpac> su <install kernel \| unpatch>` |
| Developer | This kernel was created so that you could build forks or other kernels (custom kernels) without worrying that I might somehow get in the way or that you might do something wrong. | `<pacgit \| gitpac> su patch dev` |
| Canary | This is a kernel that functions exactly like the standard one, but through it, I can showcase features that haven’t yet appeared in the standard kernel or even in the developer kernel. | `<pacgit \| gitpac> su patch canary` |
| Custom | This is a kernel that you install yourself from a repository, obtained either as source code or as a release. | `<pacgit \| gitpac> su install <repo \| repo/path/to/folder>` |

### Creating Your Own Module Repository

Anyone can create and share their own module repository using the exact same structure as `module-extra`:

```text
your-repo/
└── modules/
    ├── my-module.sh		    # Executable module script
    └── help/
        └── my-module.help		# Optional documentation for `pacgit help`
```

Users can then install and activate your modules with:
```bash
pacgit -S <user> <your-repo>
pacgit module add my-module <your-repo>
```
