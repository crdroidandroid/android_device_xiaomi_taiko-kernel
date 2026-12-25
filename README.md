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
| `kernel-headers/` | UAPI headers of kernel/common `android16-6.12`, exported by `scripts/regen.sh` |

The three module directories must stay together with `boot.img`. Modules are not
stripped, because that would remove the GKI signatures.

## metis

`TAIKO_LOAD_METIS` (default `false`) decides whether the Xiaomi scheduler modules
`metis` and `mi_schedule` are loaded. When it is false, `modules.blocklist` skips
them **and everything that depends on them**: ccidvfs, cpufreq_sugov_ext, fpsgo,
mtk-vcodec-sys-api, mtk_core_ctl, mtk_fpsgo_v3, mtk_perf_common, perf_common_v,
powerhal_cpu_ctrl, scheduler, task_turbo and vip_engine.

This is a precaution, not a proven fix:

- for: another developer's pstore log shows a NULL dereference in metis
  (`lowlt_list_del_task`) while booting an AOSP based ROM
- against: a GSI boots on the stock vendor, which loads metis
- cost: no MediaTek scheduler, frequency governor or frame pacing, so expect worse
  performance and battery life. `mtk-vcodec-sys-api` is skipped too, so check
  hardware video decoding

Once the ROM boots, build with `TAIKO_LOAD_METIS := true` and compare.
