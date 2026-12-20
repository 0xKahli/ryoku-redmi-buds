# Redmi Buds

A bar plugin for Ryoku's QS Bar. It shows an earbuds icon in your accent
colour. Clicking it opens a panel with all battery levels and noise control:
off, ANC or transparency. The icon fades while the buds are not
connected.

## Requirements

The `redmibuds` program from
[redmi-buds-pc](https://github.com/0xKahli/redmi-buds-pc/tree/main/linux), in your `PATH`.

## What it runs, reads and writes

- Runs `redmibuds status --json` when the buds connect, when the panel opens, and
  once a minute while they are connected (every 15 seconds until they first answer).
- Runs `redmibuds anc <mode>` when you click a mode.
- Reads the Bluetooth device list to know whether the buds are connected.
- Writes no files, uses no network, and needs no privileges.

## Settings

| key | type | default | description |
| --- | --- | --- | --- |
| showBattery | toggle | false | Show the battery level of the lower bud beside the icon |

## Install

Needs QS Bar as the active bar style.

```
ryoku plugin add https://github.com/0xKahli/ryoku-redmi-buds --bar
```

To update, remove it first with `ryoku plugin remove redmi-buds`, then add it again.

## Compatibility

Tested with Redmi Buds 6 Lite and QS Bar 1.4.0.

## Author

0xKahli. Community-made, not affiliated with Xiaomi. MIT licensed; see [LICENSE](LICENSE).
