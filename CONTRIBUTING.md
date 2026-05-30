# Contributing

Thanks for helping make this workaround less mysterious.

Useful contributions include:

- confirmations on other macOS versions,
- confirmations on other Realtek RTL8153 adapters or USB-C hubs,
- failures where the workaround does not create an interface,
- safer restore instructions,
- clearer explanations of the Apple USB / DriverKit behavior.

## Before Opening An Issue

Run:

```sh
./scripts/check-realtek-ethernet.sh
```

Then remove or redact anything private before posting:

- Wi-Fi SSIDs,
- public IP addresses,
- serial numbers,
- hostnames,
- personal usernames,
- unique MAC addresses if you do not want them public.

## Good Bug Reports Include

- Mac model, for example `MacBookPro17,1`.
- macOS version and build, from `sw_vers`.
- Adapter VID:PID, for example `0x0bda:0x8153`.
- Whether the adapter is direct-attached or inside a hub/dock.
- Whether `AppleUSBRealtek8153Patcher` is loaded.
- Whether `AppleUSBECMData` creates an `enX` interface after the workaround.
- Whether the adapter reports an all-zero MAC address.

## Pull Requests

Keep changes small and practical. This repo is intentionally a focused field
guide, not a general-purpose macOS networking project.
