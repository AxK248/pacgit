#!/usr/bin/env bash


echo "Installing all modules form package module-extra..."
bash $PWD/modules/module.sh add pacgit module
pacgit module add pacgit help
echo "Module-extra installed."
exit 0
