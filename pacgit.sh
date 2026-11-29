#!/usr/bin/env bash

echo "Installing all modules form package module-extra..."
bash $PWD/modules/module.sh add pacgit module
pacgit module add pacgit -Sm
pacgit module add pacgit -Qm
echo "Module-extra installed."
exit 0
