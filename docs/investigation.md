# Investigation Notes

These notes describe the specific failure mode observed on one Apple Silicon
MacBook Pro with a Realtek RTL8153 USB Ethernet adapter.

## Symptoms

The adapter showed up in the USB tree:

```text
USB 10/100/1000 LAN
USB Vendor Name: Realtek
idVendor: 3034 decimal, 0x0bda hex
idProduct: 33107 decimal, 0x8153 hex
kUSBCurrentConfiguration: 2
```

However, macOS did not create a useful USB Ethernet service.

`networksetup -listallhardwareports` initially showed hidden-looking Ethernet
ports `en3` and `en4`, but those were not the Realtek adapter. They were Apple
USB Device NCM interfaces under `AppleT8103USBXDCI`, with MAC addresses like:

```text
22:42:4f:af:92:ca
22:42:4f:af:92:cb
```

Those interfaces are the Mac's own USB device-mode networking plumbing, not the
external LAN adapter.

## Realtek Driver State

Apple's Realtek patcher was already loaded:

```text
com.apple.driver.usb.realtek8153patcher (5.0.0)
```

The Realtek adapter was in USB configuration `2`, CDC ECM mode. The control and
data USB interfaces appeared under the USB host tree.

The important log sequence was:

```text
AppleUSBRealtek8153Patcher opened device.
AppleUSBRealtek8153Patcher finished submitting code with result: 0x0.
DK: AppleUserECM... waiting for server com.apple.DriverKit.AppleUserECM.ctrl
DK: AppleUserECMData... waiting for server com.apple.DriverKit.AppleUserECM.data
DK: AppleUserECM...::start(CDC Communications Control...) fail
AppleUSBECMControl::allocateResources: returning 1, INT EP 0x83
DK: AppleUserECMData...::start(IOUSBHostInterface...) ok
```

That meant:

- The USB device was present.
- Apple's Realtek patcher ran.
- The DriverKit ECM control driver launched but failed.
- The data-side service remained, but no BSD network interface was created.

## Why The Boot Arg Works

The DriverKit binary contains the boot arg string:

```text
AppleUserECM-debug
```

Disassembly showed that bit `0x1` causes `AppleUserECM` and `AppleUserECMData`
to abort early.

With this boot arg:

```text
AppleUserECM-debug=0x1
```

the DriverKit ECM path fails early enough that the legacy Apple USB ECM kext
path can bind. Then macOS creates a normal network interface.

## Successful Result

After setting the boot arg and rebooting, the adapter appeared as:

```text
Hardware Port: USB 10/100/1000 LAN
Device: en5
Ethernet Address: 00:00:00:00:00:00
```

`ifconfig en5` showed:

```text
inet 192.168.2.75
media: autoselect (1000baseT <full-duplex>)
status: active
```

Connectivity checks passed:

- default route via `en5`
- LAN router ping, 0% packet loss
- public IP ping, 0% packet loss
- HTTPS over `en5`, HTTP/2 200

## Caveats

The all-zero MAC address is suspicious. It worked with the tested router, but
networks that enforce unique nonzero client MACs may reject it.

The workaround requires lowered Apple Silicon security settings:

- boot-arg restrictions disabled
- SIP NVRAM protection disabled

Restore those settings when you no longer need the workaround.
