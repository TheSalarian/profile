#!/bin/bash

script_location=$( cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )
echo "Script location: $script_location"

# Ensure submodules were cloned

for module in autosuggestions completions
do
	if [ $(ls "$script_location/zsh/zsh-$module" | wc -l) -lt 3 ]; then
		echo "\"zsh-$module\" is empty. \"Git clone\" was run without \"--recurse-submodules\". Attempting fix."
		echo
		git -C $script_location submodule update --init --recursive || exit 1
		echo
		break
	fi
done

# Main script

if [ ! -d ~/.config/ ]; then
	echo "~/.config/ not found. Creating..."
	mkdir -p ~/.config/
fi

if command -v nano >/dev/null 2>&1 ; then
	echo "Nano installed at $(command -v nano)..."
	echo -e "\tRecursively deleting existing nanorc..."
	find ~ -maxdepth 1 -iname "*nanorc*" -delete
	if [ -d ~/.config/nano ]; then
		echo -e "\tOld ~/.config/nano found. Removing..."
		rm -r ~/.config/nano
	fi
	echo -e "\tCopying $script_location/nano to ~/.config..."
	cp -r $script_location/nano ~/.config/
fi

if command -v zsh >/dev/null 2>&1 ; then
	echo "Zsh installed at $(command -v zsh)"
	echo -e "\tRecursively deleting existing zshenv, zshrc, and zcompdump files..."
	find ~ -maxdepth 1 -type f \( -iname ".zshenv" -or -iname "*zsh*" -or -iname "*zcomp*" \) -delete
	if [ -d ~/.config/zsh ]; then
		echo -e "\tOld ~/.config/zsh found. Removing..."
		rm -r ~/.config/zsh
	fi
	echo -e "\tCopying $script_location/.zshenv to ~"
	cp $script_location/.zshenv ~
	echo -e "\tCopying $script_location/zsh to ~/.config/"
	cp -r $script_location/zsh ~/.config/
fi

echo "Setup complete!"
