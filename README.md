# Realtek RTL8153 macOS Legacy ECM Workaround

This repo documents a workaround for a Realtek RTL8153 USB-C / USB Ethernet
adapter that is visible to macOS but never becomes a usable network interface.

On the tested machine, macOS 26.5 on Apple Silicon detected the adapter as:

```text
USB 10/100/1000 LAN
Vendor: Realtek
USB VID:PID: 0x0bda:0x8153
```

The adapter appeared in the USB tree, but no real Ethernet `enX` interface was
created for it. The fix was to disable Apple's DriverKit `AppleUserECM` path
with a boot arg, causing macOS to fall back to the legacy `AppleUSBECM` kext
path. After that, the adapter appeared as `USB 10/100/1000 LAN` on `en5`, got a
DHCP lease, and worked at `1000baseT <full-duplex>`.

## Warning

This lowers Apple Silicon boot/security policy. Do this only on a machine you
own and are prepared to recover. Read the restore guide before changing
anything.

Known caveat: the legacy path may report the adapter MAC address as
`00:00:00:00:00:00`. Some routers accept this, some networks may reject it.

## When This May Apply

This may apply if:

- macOS sees a Realtek RTL8153 USB Ethernet adapter in System Information or
  `ioreg`.
- Network settings do not show a usable USB Ethernet service.
- `networksetup -listallhardwareports` shows only unrelated hidden Apple NCM
  interfaces, Thunderbolt Bridge, and Wi-Fi.
- Logs show `AppleUserECM` or `AppleUserECMData` failing to start for the
  adapter.

It probably does not apply if the USB device itself does not enumerate.

## Quick Check

Run:

```sh
./scripts/check-realtek-ethernet.sh
```

Look for:

- `USB 10/100/1000 LAN` under the Realtek USB device section.
- `AppleUserECM` start failures in the logs.
- no real USB Ethernet interface, or only hidden Apple NCM interfaces.

## Enable The Workaround

First boot into Recovery:

1. Shut down the Mac.
2. Hold the power button until startup options appear.
3. Choose `Options` > `Continue`.
4. Open `Utilities` > `Terminal`.
5. Run:

```sh
bputil -a
csrutil enable --without nvram
```

Reboot normally.

Then in macOS:

```sh
sudo sh scripts/enable-legacy-apple-usb-ecm.sh
```

Reboot again, unplug/replug the USB-C adapter or hub, then run:

```sh
./scripts/check-realtek-ethernet.sh
```

If it worked, you should see a new hardware port named something like:

```text
Hardware Port: USB 10/100/1000 LAN
Device: en5
```

## Verify Connectivity

Replace the IPs if your LAN is different:

```sh
ifconfig en5
route -n get default
ping -c 3 -S 192.168.2.75 192.168.2.1
ping -c 3 -S 192.168.2.75 1.1.1.1
curl --interface en5 -I https://www.apple.com
```

## Undo

In macOS:

```sh
sudo sh scripts/disable-legacy-apple-usb-ecm.sh
```

Then boot into Recovery and restore normal security:

```sh
bputil -f
csrutil enable
```

Reboot normally.

## What Happened

On the tested machine:

- Apple's `AppleUSBRealtek8153Patcher` kext was already loaded.
- The adapter was forced into USB configuration `2`, CDC ECM mode.
- DriverKit `AppleUserECM` launched for the control interface and failed.
- `AppleUserECMData` did not produce a usable network interface.
- Setting `AppleUserECM-debug=0x1` made the DriverKit path fail early.
- The legacy `AppleUSBECM` path then attached and created a normal BSD
  Ethernet interface.

See [docs/investigation.md](docs/investigation.md) for the detailed trace.

## Tested Environment

- MacBookPro17,1
- Apple Silicon
- macOS 26.5 build 25F71
- Realtek RTL8153 USB Ethernet adapter, `0x0bda:0x8153`
- Adapter inside a USB-C hub behind a GenesysLogic USB 3.1 hub

## License

MIT. Use at your own risk.
