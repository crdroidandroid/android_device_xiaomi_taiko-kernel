# KernelSU-Next v3.4.2 (33355)

Loadable module build, so the stock GKI kernel stays as it is.

| File | Origin |
|---|---|
| `kernelsu.ko` | `aarch64_android16-6.12_kernelsu.ko` of the v3.4.2 release |
| `ksuinit` | embedded in `ksud-x86_64-unknown-linux-musl` of the same release |
| `ksu_config` | module parameters, as `ksud boot-patch` writes them |

Source: https://github.com/KernelSU-Next/KernelSU-Next/tree/v3.4.2
(module GPL-2.0-only, user space GPL-3.0-or-later)

`build/tasks/vendor_boot.mk` in the device tree does what `ksud boot-patch` does:
`/init` becomes `/init.real`, `ksuinit` takes its place, loads `/kernelsu.ko` and
hands over to the real init. Recovery has its own `/init` and never loads it.

The manager is not part of the ROM: the module only accepts the officially signed
APK, and only looks for it in `/data/app`. Nothing gets root until it is installed.

`TAIKO_WITH_KERNELSU := false` builds without it.

To update, run the new `ksud boot-patch -b vendor_boot.img --kmi android16-6.12` on
a vendor_boot built without KernelSU, and take the three files out of the PLATFORM
ramdisk.
