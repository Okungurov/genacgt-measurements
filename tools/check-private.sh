#!/bin/zsh
# Fails when any tracked or staged file holds a private word: a kit ID, a person's name, a path or address. The list is kept
# OUTSIDE the repository (it is itself private): ~/.config/genacgt/private-tokens.txt, one word a line.
list=${GENACGT_PRIVATE_TOKENS:-$HOME/.config/genacgt/private-tokens.txt}
[[ -r $list ]] || { echo "no private-token list at $list"; exit 2; }
cd ${0:A:h:h}
files=($(git ls-files; git diff --name-only --cached) )
files=(${(u)files}); files=(${files:#tools/check-private.sh})
hits=$(grep -n -i -F -f $list -- $files 2>/dev/null)
[[ -z $hits ]] && { echo "check-private: clean (${#files} files)"; exit 0; }
echo "check-private: PRIVATE WORDS FOUND"; echo "$hits" | cut -c1-200; exit 1
