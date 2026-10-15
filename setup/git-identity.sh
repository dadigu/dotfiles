#!/usr/bin/env bash
# Git identity setup: writes ~/.gitconfig.local (never committed) with a default identity and
# optional folder-specific identities, e.g. a work email for every repo under ~/Work/.
# Safe to re-run: the previous ~/.gitconfig.local is kept as ~/.gitconfig.local.bak.
#
#   ~/.gitconfig.local           default name + email, plus one includeIf per folder
#   ~/.gitconfig.d/<label>       the identity used inside that folder
set -euo pipefail

local_cfg="$HOME/.gitconfig.local"
profiles_dir="$HOME/.gitconfig.d"

current_name="$(git config --global user.name 2>/dev/null || true)"
echo "Git identity setup. Leave a field empty to skip (nothing is changed)."
read -r -p "[Git] Your name${current_name:+ [$current_name]}: " name
name="${name:-$current_name}"
[[ -n "$name" ]] && read -r -p "[Git] Default email (used everywhere unless a folder says otherwise): " email

if [[ -z "$name" || -z "${email:-}" ]]; then
  echo "Skipped git identity setup; existing config left as it was."
  exit 0
fi

[[ -f "$local_cfg" ]] && cp "$local_cfg" "$local_cfg.bak"
mkdir -p "$profiles_dir"

{
  echo "# Written by setup/git-identity.sh. Re-run it to change. Not part of the dotfiles repo."
  echo "[user]"
  echo "  name = $name"
  echo "  email = $email"
} > "$local_cfg"

while true; do
  read -r -p "[Git] Add a folder-specific identity? [y/N]: " more
  [[ "$more" =~ ^[Yy]$ ]] || break

  read -r -p "  Folder (e.g. ~/Development/Work): " folder
  read -r -p "  Label (e.g. work): " label
  read -r -p "  Email for that folder: " folder_email
  read -r -p "  Name for that folder [$name]: " folder_name
  folder_name="${folder_name:-$name}"

  if [[ -z "$folder" || -z "$label" || -z "$folder_email" ]]; then
    echo "  Skipped: folder, label and email are required."
    continue
  fi

  folder="${folder/#\~/$HOME}"   # expand leading ~
  folder="${folder%/}/"          # gitdir: needs a trailing slash to match everything below
  label="${label//[^A-Za-z0-9_-]/-}"

  {
    echo "# Identity for repos under $folder (written by setup/git-identity.sh)."
    echo "[user]"
    echo "  name = $folder_name"
    echo "  email = $folder_email"
  } > "$profiles_dir/$label"

  {
    echo "[includeIf \"gitdir:$folder\"]"
    echo "  path = $profiles_dir/$label"
  } >> "$local_cfg"

  echo "  Added: repos under $folder commit as $folder_email"
done

echo "Wrote $local_cfg"
if [[ -f "$HOME/.gitconfig" && ! -L "$HOME/.gitconfig" ]]; then
  echo "Note: ~/.gitconfig is a regular file, so the dotfiles version isn't active yet."
  echo "      Move it aside and run \`make git\` in the dotfiles repo."
fi
