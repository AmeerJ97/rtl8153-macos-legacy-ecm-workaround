#!/bin/sh
set -eu

BOOT_ARG="AppleUserECM-debug=0x1"

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo sh $0"
  exit 1
fi

current="$(nvram boot-args 2>/dev/null | sed 's/^boot-args[[:space:]]*//')"
next="$(printf '%s\n' "$current" | tr ' ' '\n' | grep -v "^$BOOT_ARG$" | tr '\n' ' ' | sed 's/^ *//;s/ *$//')"

echo "Current boot-args: ${current:-<empty>}"
echo "New boot-args:     ${next:-<empty>}"

if [ -n "$next" ]; then
  nvram boot-args="$next"
else
  nvram -d boot-args 2>/dev/null || true
fi

echo
echo "Unset. Reboot to return AppleUserECM to normal."
