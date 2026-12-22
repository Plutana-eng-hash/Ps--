#!/usr/bin/env bash
set -Eeuo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run this tool through the Ps-◇ launcher (it requests administrator access)." >&2
  exit 1
fi

printf '\n\033[1;35mPs-◇ local account setup\033[0m\n'
printf 'Create a normal local Linux account. No Microsoft or online account is required.\n\n'

while true; do
  read -r -p "Username: " username
  if [[ "$username" =~ ^[a-z_][a-z0-9_-]{0,31}$ ]] && ! id "$username" >/dev/null 2>&1; then
    break
  fi
  echo "Choose an unused username: lowercase letters, numbers, _ or - (start with a letter or _)."
done

read -r -p "Display name: " display_name
if [[ -z "$display_name" ]]; then display_name="$username"; fi

echo
echo "Creating local account '$username'. You will now choose its password."
adduser --gecos "$display_name" --shell /bin/bash "$username"

for group in sudo audio video plugdev netdev lp scanner; do
  if getent group "$group" >/dev/null; then
    usermod -aG "$group" "$username"
  fi
done

echo
printf '\033[1;32mAccount created.\033[0m\n'
echo "Sign out, then choose '$username' on the Ps-◇ login screen."
echo "Your files and settings will be stored in /home/$username."
