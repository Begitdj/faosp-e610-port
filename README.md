# F-AOSP on LG Optimus L5 (E610 / m4)

Port of F-AOSP 5.1 (AOSP 5.1.1_r16) to the LG Optimus L5 E610 (`m4`,
`msm7x27a`/MSM7225A, Adreno 200, 480x320 mdpi, 512 MB RAM, unified
E610/E612/E617).

The tree is based on the TeamVee `cm-12.1` device trees and vendor blobs,
adapted for F-AOSP's AOSP build system, with RIL blobs merged from the
legacylge `lollipop` vendor tree and the kernel from TeamHackLG's
`lge-kernel-lproj` (`android-msm-3.4-kk`).

## Contents

- `device/lge/e610/` - E610 device tree (`aosp_e610` and `full_e610`
  products)
- `device/lge/msm7x27a-common/` - shared msm7x27a device tree:
  - `audio/` - legacy ALSA audio HAL + QCOM audio policy
  - `camera/` - QCamera HAL (for `camera.msm7x27a`)
  - `libbt-vendor/` - QCOM Bluetooth vendor library
  - `liblight/`, `power/` - lights and power HALs
  - `rootdir/`, `overlay/`, `sepolicy/`, `wlan/` - init scripts,
    framework overlays, SELinux policy, WLAN module and firmware
- `vendor/lge/e610/`, `vendor/lge/msm7x27a-common/` - proprietary blobs
  (merged: TeamVee cm-12.1 + missing RIL/QMI libs from legacylge lollipop)
- `local_manifests/lge_e610.xml` - repo projects not present in the
  F-AOSP manifest (kernel, msm7x27a display/media HALs, TeamVee GPS HAL
  with built-in `librpc`, `arm-eabi-4.7` kernel toolchain)
- `patches/` + `patches/apply.sh` - source patches applied after sync
- `setup-port.sh` - copies this overlay into an F-AOSP checkout and
  applies the patches

## Syncing

1. Initialise F-AOSP:

   ```sh
   repo init -u https://github.com/F-AOSP/manifest.git -b aosp-5.1
   ```

2. Install this overlay and its local manifest:

   ```sh
   ./setup-port.sh /path/to/faosp
   ```

   `setup-port.sh` copies `device/`, `vendor/`, `.repo/local_manifests/`
   and applies the patches. To sync first and apply patches later, copy
   `local_manifests/lge_e610.xml` into `.repo/local_manifests/` and run
   `repo sync -j4`, then re-run `setup-port.sh` (patches are idempotent).

3. Sync the tree. The local manifest adds these projects not in the
   F-AOSP manifest:

   - `kernel/lge/msm7x27a-common` - TeamHackLG `lge-kernel-lproj`,
     branch `android-msm-3.4-kk` (3.4.0, `CONFIG_LOCALVERSION="-CM"`,
     `CONFIG_MODVERSIONS=y`; matches the wlan.ko vermagic)
   - `hardware/qcom/display-caf/msm7x27a` - TeamVee display HAL
   - `hardware/qcom/media-caf/msm7x27a` - TeamVee media HAL
   - `hardware/qcom/gps` - TeamVee GPS HAL (`cm-13.0`), whose repo
     includes `librpc` and the AMSS 50000 RPC headers needed by
     `msm7x27a`
   - `prebuilts/gcc/linux-x86/arm/arm-eabi-4.7` - Google 4.7 kernel
     toolchain (`android-4.4.4_r2`) from `android.googlesource.com`

4. Apply patches (if not already done by `setup-port.sh`):

   ```sh
   sh patches/apply.sh /path/to/faosp
   ```

## Building

```sh
cd /path/to/faosp
. build/envsetup.sh
lunch aosp_e610-userdebug
make -j$(nproc) bacon
```

`bacon` builds the OTA package (F-AOSP's `build.sh e610` does the same).

## Patches

- `patches/build/0001-msm7x27a-build-support.patch`
  Adds `msm7x27a` to `QCOM_BOARD_PLATFORMS` and enables legacy DirectTrack
  for `msm7x27a`.
- `patches/build/0002-qcom-gps-pathmap.patch`
  Registers the `qcom-gps -> hardware/qcom/gps` pathmap. The CM-derived
  GPS `Android.mk` gates on `project-path-for,qcom-gps`, which is missing
  in F-AOSP's `qcom-gps` pathmap.
- `patches/bionic/0001-add-cortex-a5-cpu-variant.patch`
  Adds a `cortex-a5` CPU variant to bionic (required because the
  Cortex-A5 MSM7225A uses `TARGET_CPU_VARIANT := cortex-a5`).
- `patches/bionic/0002-linker-avoid-logcat-spam.patch`
  Downgrades text-relocation warnings from pre-KitKat blobs to debug.
- `patches/frameworks_native/0001-select-texture-target.patch`
  Selects `GL_TEXTURE_2D` for RGB formats on Adreno 200
  (`BOARD_ADRENO_DECIDE_TEXTURE_TARGET := true`).
- `patches/frameworks_av/0001-frameworks-av-msm7x27a-support.patch`
  Enables msm7x27a DirectTrack, single-input-buffer submission, and
  disables metadata in video buffers for legacy OMX.
- `patches/hardware_qcom_gps/0001-drop-libcommondefs-rpc.patch`
  Removes the unavailable `libcommondefs-rpc` dependency from the
  TeamVee GPS RPC makefiles (AMSS 50000 build).
- `patches/hardware_qcom_media_msm7x27a/0001-restrict-media-hals.patch`
  Limits `media-caf/msm7x27a` to `mm-core` and `libstagefrighthw`
  (avoids building dash/QCMediaPlayer and unsupported video components).

## Device configuration notes

- `TARGET_CPU_VARIANT := cortex-a5`, `-mtune=cortex-a5`,
  `TARGET_CORTEX_CACHE_LINE_32 := true`,
  `ARCH_ARM_HAVE_32_BYTE_CACHE_LINES := true`.
- `TARGET_KERNEL_CONFIG := cyanogenmod_m4_nonfc_defconfig` for all unified
  m4 variants (the device's NFC hardware is not enabled in this port).
- `TARGET_OTA_ASSERT_DEVICE := E610,e610,E612,e612,E617,e617,m4`.
- `BOARD_KERNEL_CMDLINE := androidboot.hardware=m4 androidboot.selinux=permissive androidboot.emmc=true`.
  `androidboot.emmc=true` is needed so `on property:ro.boot.emmc=true`
  starts `rmt_storage`. SELinux is permissive; the device sepolicy files
  are included and merged with F-AOSP's `device/qcom/sepolicy` and
  `vendor/aosp/sepolicy`.
- Unified device: `TARGET_UNIFIED_DEVICE := true`, so build.prop omits
  `ro.product.*`/fingerprint and `libinit_m4` (built from
  `device/lge/e610/init/init_m4.c` as a static library and linked into
  `/init` through `TARGET_INIT_VENDOR_LIB`) sets `ro.product.device=m4`,
  `ro.product.model=m4`, `ro.build.fingerprint` and
  `ro.build.description` in `vendor_load_properties()`. F-AOSP's init
  calls `vendor_load_properties()` from `load_all_props()`.
- Userdebug/eng: F-AOSP's own defaults apply (`ro.secure=1`,
  `ro.debuggable=1`, and `ro.adb.secure=1` from `vendor/aosp/common.mk`
  for non-eng builds). The old CM override that forced
  `ro.secure=false`/`ro.adb.secure=false` was removed; adbd in
  userdebug/eng still allows `adb root` via `service.adb.root=1`.
- Legacy ALSA audio is enabled (`BOARD_USES_LEGACY_ALSA_AUDIO := true`) and
  `audio.primary.msm7x27a` is built from the device tree. F-AOSP uses its
  standard audio policy (no `USE_LEGACY_AUDIO_POLICY`), matching the
  F-AOSPY300 msm7x27a configuration.
- `setup_fs` was removed from the build; F-AOSP's `fs_mgr` now formats
  `data`, `cache`, `persist-lg` and `mpt` via `formattable` fstab flags,
  and `persist` is check-only (`/dev/block/mmcblk0p15`).
- RIL: `rild` and `libril.so` are built from `hardware/ril` (F-AOSP) and
  are not overlaid by vendor blobs. `libril-qc-qmi-1.so` is the active
  vendor RIL (`rild.libpath=/system/lib/libril-qc-qmi-1.so`) and exports
  `RIL_Init`; it needs `qcrilhook_oem` from `libril-qcril-hook-oem.so`
  and only baseline libstdc++ operators (`_Znwj`/`_ZdlPv`), so it links
  cleanly against F-AOSP bionic. All QMI/RIL dependencies are present and
  the full runtime NEEDED closure resolves (no missing libs). `rild` is
  started from `init.rc` with `service_redefine` in `init.lge-shared.rc`
  to add `qcom_oncrpc`; `/dev/smd0` is `radio:radio` 0640, and
  `/dev/smd_cxm_qmi` is `radio:radio` 0640. The device sepolicy adds
  `rild.te` (smd_device/qmuxd_socket) and labels `/dev/mdm` and
  `/dev/oncrpc*` as `radio_device`. `libril-qc-1.so` is shipped but not
  used by the default property.
- `charger` is provided by `system/core/healthd` (symlink `/charger` to
  `/sbin/healthd`); the old device-tree `service charger` entry remains
  in `init.lge-shared.rc` but does not conflict with the healthd symlink.
- `lights.msm7x27a` is built from the device tree
  (`TARGET_PROVIDES_LIBLIGHT := true` skips the display HAL's liblight).
- Torch, cmhw, TWRP and `RECOVERY_VARIANT` were removed.
- The vendor tree is a sparse merge; `extract-files.sh` is kept only for
  reference.

## Known caveats

- This bundle has not been compiled end-to-end (the workspace has no
  synced AOSP tree). Patches were checked with `git apply --check`
  against F-AOSP `aosp-5.1` trees for `build`, `bionic`,
  `frameworks/native`; the `frameworks/av` patch was verified with
  `git am -3`; the GPS and media patches were verified against the
  TeamVee repositories.
- `frameworks/av` is applied with `git am -3` (the patch context differs
  slightly from F-AOSP's baseline).
- The `hardware/qcom/gps` repo on TeamVee's `cm-13.0` branch is used
  because it carries `librpc` and AMSS 50000 RPC sources; it includes
  a `libloc_api_50001` implementation that is not built for AMSS 50000.
- Kernel builds need `arm-eabi-4.7` from the local manifest; the
  kernel tree uses the old 3.4 Kbuild and expects that toolchain.
- `audio_policy.conf` is copied to `/system/etc/audio_policy.conf` and
  uses QCOM-only flags (`AUDIO_OUTPUT_FLAG_LPA`, `_VOIP_RX`, QCELP/EVRC
  formats, voice-call channel masks). F-AOSP's stock
  `AudioPolicyManager.cpp` has string mappings for these tokens.
- Emulated storage (`/data/media` -> `/mnt/shell/emulated`) is handled by
  the `fuse_sdcard` service in `init.lge-shared.rc` (started with the
  `late_start` class) together with the `EMULATED_STORAGE_SOURCE`/
  `EMULATED_STORAGE_TARGET` exports. The external SD card (`sdcard1`) is
  mounted by vold from the fstab `voldmanaged` entry, which then starts
  `fuse_sdcard1`. Verify both services on hardware.
- `init.lge-shared.rc` creates `/data/misc/gpsone_d` with the `gps` group
  and `/data/wiper` with `system` (F-AOSP's
  `android_filesystem_config.h` does not define `location`/`gpsone_d`
  groups).
- SELinux: the combined policy has no duplicate type declarations and no
  missing union files in this workspace. Two F-AOSP/CM policy details
  were fixed: `vold_tmpfs` (referenced by F-AOSP's `vendor/aosp/sepolicy/vold.te`)
  was never defined in `external/sepolicy`, so the device `vold.te` now
  includes `tmpfs_domain(vold)`; and the `vendor/aosp` genfs_contexts
  label `sdcard_external` is provided by F-AOSP via the `vfat` typealias.
  F-AOSP's `external/sepolicy/Android.mk` does not deduplicate `uniq` like
  CM's, but the included file set here has no duplicate paths.
- `init.lge-shared.rc` does not use the undefined `location`/`gpsone_d`
  groups (F-AOSP's `android_filesystem_config.h` does not define them);
  `qcom_oncrpc`/`qcom_diag` come from `-DQCOM_LEGACY_UIDS` in bionic.
- `init.m4.rc` uses absolute import/mount paths (`import /init.lge-shared.rc`,
  `mount_all /fstab.m4`). The device init script imports
  `init.lge.usb.rc` with an absolute path too. References to the absent
  `port-bridge` service were removed from `init.lge.usb.rc`.
- `init.lge-shared.rc` still defines `service charger /charger` (class
  charger), which is harmless: F-AOSP sets up `/charger` as a symlink to
  `/sbin/healthd` and runs `healthd` from `init.rc`. In charger mode the
  device action starts the `charger` class, so this runs healthd/charger.
