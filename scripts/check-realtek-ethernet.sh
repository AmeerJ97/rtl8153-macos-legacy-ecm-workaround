#!/bin/sh
set -u

echo "== macOS =="
sw_vers
echo

echo "== SIP / Security State =="
csrutil status 2>/dev/null || true
echo

echo "== boot-args =="
nvram boot-args 2>/dev/null || echo "boot-args	<empty or unreadable>"
echo

echo "== Realtek USB device =="
ioreg -p IOUSB -w0 -l | grep -A40 -B5 'USB 10/100/1000 LAN@' || true
echo

echo "== Realtek/ECM drivers =="
kmutil showloaded 2>/dev/null | grep -Ei 'realtek|AppleUSBECM|AppleUserECM' || true
echo

echo "== AppleUserECM / AppleUSBECM registry =="
ioreg -p IOService -w0 -r -c AppleUserECMData -l || true
ioreg -p IOService -w0 -r -c AppleUSBECMControl -l || true
ioreg -p IOService -w0 -r -c AppleUSBECMData -l || true
echo

echo "== Network hardware ports =="
networksetup -listallhardwareports
echo

echo "== Network service order =="
networksetup -listnetworkserviceorder
echo

echo "== ifconfig ethernet-ish interfaces =="
ifconfig -a | sed -n '/^en[0-9]:/,/^$/p'
echo

echo "== Default route =="
route -n get default 2>/dev/null || true
echo

echo "== Recent ECM/Realtek logs =="
/usr/bin/log show --last 20m --style compact --predicate 'eventMessage CONTAINS[c] "AppleUserECM" OR eventMessage CONTAINS[c] "AppleUSBECM" OR eventMessage CONTAINS[c] "realtek8153patcher" OR eventMessage CONTAINS[c] "RTL815"' 2>/dev/null | tail -160 || true
