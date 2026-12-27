# Prebuilt kernel for the Xiaomi Redmi Pad 2 (taiko)

Everything is unmodified from the stock `OS3.0.305.0.WOVMIXM` OTA unless noted.
Xiaomi has not published the kernel source.

| Path | Origin |
|---|---|
| `images/boot.img` | `boot`, AVB footer removed. GKI `6.12.30-android16-5`, no ramdisk |
| `images/dtbo.img` | `dtbo`, AVB footer removed |
| `dtb/mt6789.dtb` | `vendor_boot` |
| `vendor_ramdisk/` | modules of the `vendor_boot` PLATFORM ramdisk |
| `vendor_dlkm/`, `system_dlkm/` | modules of these partitions |
| `kernelsu/` | KernelSU-Next, not from stock, see its README |
| `kernel-headers/` | UAPI headers of kernel/common `android16-6.12`, exported by `scripts/regen.sh` |

The three module directories must stay together with `boot.img`. Modules are not
stripped, because that would remove the GKI signatures.

## metis

`metis` and `mi_schedule` are the Xiaomi scheduler modules. A normal boot loads them
in the stock order. These modules need them: ccidvfs, cpufreq_sugov_ext, fpsgo,
mtk-vcodec-sys-api, mtk_core_ctl, mtk_fpsgo_v3, mtk_perf_common, perf_common_v,
powerhal_cpu_ctrl, scheduler, task_turbo and vip_engine.

`TAIKO_LOAD_METIS := false` skips all of them. The first builds did that, because
another developer's pstore log shows a NULL dereference in metis
(`lowlt_list_del_task`). The ROM boots that way, but:

- there is no MediaTek scheduler, frequency governor or frame pacing
- the `mtkpower_applist` service spins and keeps the CPU busy: it waits for frame
  rate changes in `fpsgo`, and without it the ioctl returns at once

Recovery never loads the two modules. `mi_schedule` keeps a structure per task, and
only `scheduler.ko` calls `mi_task_fork()`, which gives a new task its own copy.
Recovery has no `scheduler.ko`, so tasks could share a structure that is freed when
one of them exits. That may be the cause of the crash above, but it is not proven.
