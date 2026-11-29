#!/usr/bin/env bash

MODULE_EXTRA_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
echo "Installing all modules form package module-extra..."
bash $MODULE_EXTRA_DIR/modules/module.sh add module-extra module
pacgit module add module-extra help
chmod +x $MODULE_EXTRA_DIR/su/pacgit
echo "Module-extra installed."
exit 0
