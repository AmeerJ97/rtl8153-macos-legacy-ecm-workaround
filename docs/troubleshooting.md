# Troubleshooting

## `nvram boot-args=...` says not permitted

On Apple Silicon, `sudo` is not enough. Boot into Recovery and run:

```sh
bputil -a
csrutil enable --without nvram
```

Then reboot normally and run the enable script again.

## Recovery command only partly worked

Check:

```sh
csrutil status
```

For this workaround, the relevant lines are:

```text
NVRAM Protections: disabled
Boot-arg Restrictions: disabled
```

If boot-arg restrictions are disabled but NVRAM protections are enabled, run
this in Recovery:

```sh
csrutil enable --without nvram
```

## The adapter appears, but there is no `enX`

Run:

```sh
./scripts/check-realtek-ethernet.sh
```

If the logs still show DriverKit `AppleUserECM` binding without the legacy
`AppleUSBECMData` interface, confirm that:

```sh
nvram boot-args
```

contains:

```text
AppleUserECM-debug=0x1
```

Then reboot and unplug/replug the adapter.

## The interface has MAC `00:00:00:00:00:00`

This is a known caveat of the observed legacy path. It may still work if your
router accepts the DHCP request. If the network rejects it, this workaround may
not be sufficient on that network.

## `en3` or `en4` show up but do not work

On the tested Apple Silicon Mac, `en3` and `en4` were hidden Apple USB Device
NCM interfaces, not the Realtek adapter. Do not assume every Ethernet-looking
interface is the dongle. Check the IORegistry path in the script output.
