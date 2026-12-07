#!/usr/bin/env bash

MODULE_EXTRA_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
echo "Installing all modules form package module-extra..."
bash $MODULE_EXTRA_DIR/modules/module.sh add module module-extra
gitpac module add help module-extra
gitpac module add reset module-extra
gitpac module add run module-extra
gitpac module add su module-extra
gitpac module add settings module-extra
echo "Module-extra installed."
exit 0
