# Restore Security

If you enabled this workaround, your Mac may currently have:

```text
boot-args AppleUserECM-debug=0x1
NVRAM Protections: disabled
Boot-arg Restrictions: disabled
```

Leaving this enabled keeps the Ethernet workaround active. Restoring full
security may cause the adapter to stop working again.

## Undo The Boot Arg

In normal macOS:

```sh
sudo sh scripts/disable-legacy-apple-usb-ecm.sh
```

Reboot.

## Restore Apple Silicon Security Policy

Boot into Recovery:

1. Shut down.
2. Hold the power button until startup options appear.
3. Choose `Options` > `Continue`.
4. Open `Utilities` > `Terminal`.

Run:

```sh
bputil -f
csrutil enable
```

Reboot normally.

## Confirm

Back in macOS:

```sh
csrutil status
nvram boot-args
```

`nvram boot-args` should either fail to read or show no `AppleUserECM-debug`
entry.
