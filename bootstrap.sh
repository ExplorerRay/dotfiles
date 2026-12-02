#!/usr/bin/env bash

git pull origin main;
# Only the Linux submodule; .psmux/psmux-plugins is for Windows.
git submodule update --init --recursive .tmux/plugins/tpm;

function copyFiles() {
	rsync --exclude ".git/" \
		--exclude "bootstrap.sh" \
		--exclude "README.md" \
		--exclude "bootstrap.ps1" \
		--exclude "profile.ps1" \
		--exclude ".psmux.conf" \
		--exclude ".psmux/" \
		-avh --no-perms . ~;
}

read -p "This may overwrite existing files in your home directory. Are you sure? (y/n) " -n 1;
echo "";
if [[ $REPLY =~ ^[Yy]$ ]]; then
    copyFiles;
    echo "Files copied successfully. Now you can re-login.";
fi;
