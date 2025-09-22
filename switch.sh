#!/usr/bin/env bash
set -e
if test $1 = "clean"; then
	nix-collect-garbage -d
	exit $?
elif test $1 = "backup"; then
	home-manager switch --flake .#liforra -b backup
fi

home-manager switch --flake .#liforra



echo \"$1\"
