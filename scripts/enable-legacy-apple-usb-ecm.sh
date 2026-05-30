#!/bin/sh
set -eu

BOOT_ARG="AppleUserECM-debug=0x1"

if [ "$(id -u)" -ne 0 ]; then
  echo "Run with sudo: sudo sh $0"
  exit 1
fi

current="$(nvram boot-args 2>/dev/null | sed 's/^boot-args[[:space:]]*//')"

case " $current " in
  *" $BOOT_ARG "*)
    next="$current"
    ;;
  *)
    next="$(printf '%s %s' "$current" "$BOOT_ARG" | sed 's/^ *//;s/ *$//')"
    ;;
esac

echo "Current boot-args: ${current:-<empty>}"
echo "New boot-args:     ${next:-<empty>}"
if ! nvram boot-args="$next"; then
  cat <<'EOF'

macOS blocked writing boot-args. On Apple Silicon, sudo is not enough when the
boot-args restriction or SIP NVRAM protection is enabled.

Boot into Recovery and run:
  bputil -a
  csrutil enable --without nvram

Then reboot normally and run this script again.
EOF
  exit 1
fi

echo
echo "Set. Reboot, then unplug/replug the USB-C adapter or hub."
echo "After reboot, run: ./scripts/check-realtek-ethernet.sh"
