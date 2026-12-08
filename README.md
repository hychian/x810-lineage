# LineageOS 23.2 for the Galaxy Tab S9+ Wi-Fi (SM-X810)

Unofficial LineageOS 23.2 (Android 16) for the Samsung Galaxy Tab S9+ Wi-Fi
(`gts9pwifi`, SM-X810), based on the
[samsung-sm8550-tab](https://github.com/samsung-sm8550-tab) bring-up for the
Galaxy Tab S9 (SM-X710).

> **Status: beta.** Expect bugs. Back up your data, and keep a way to restore
> stock firmware before installing.

## Downloads

Builds are published under [Releases](../../releases).

## Requirements

- SM-X810 with an **unlocked bootloader**
- A custom recovery with fastbootd (tested with OrangeFox)
- Stock firmware based on **X810XXS6EZI2** (One UI 8.5) on the other partitions

## Installation

1. Boot into recovery.
2. Flash the LineageOS zip.
3. Run **Format Data** (required when coming from stock, a GSI or another ROM).
4. Reboot to system.

The partition images in each release can also be flashed from fastbootd.

## What is different from the SM-X710 tree

- **Secure element power driver.** The SM-X810 powers its K250A secure element
  through a small platform driver (`snvm_plat`) that exposes `/dev/k250a`.
  Without it the Weaver HAL never comes up, `system_server` is killed by the
  watchdog, the credential-encrypted storage key is never committed, and the
  next boot ends in recovery with `init_user0_failed`. The driver is
  reimplemented in `drivers/nfc/snvm/sec_k250a_plat.c` with the stock
  power-up/down timings.
- **TrustZone-facing blobs from X810XXS6EZI2**: KeyMint, Gatekeeper, Hermes
  (Weaver), libhwvault and spdaemon. See `tools/x810-blobs.txt`.
- SM-X810 display panel, DTBO, brightness curve and fingerprint location.
- SELinux labels for the Samsung audio AIDL HAL and `/dev/k250a`.

## Building

```sh
repo init -u https://github.com/LineageOS/android.git -b lineage-23.2 --git-lfs
mkdir -p .repo/local_manifests
cp local_manifests/gts9pwifi.xml .repo/local_manifests/
repo sync -c -j8
```

Proprietary files are not hosted in this project. Start from the
[upstream vendor tree](https://github.com/samsung-sm8550-tab/android_vendor_samsung_sm8550-common)
(`lineage-23.2`) in `vendor/samsung/sm8550-common`, replace the files in
`tools/x810-blobs.txt` with the ones from an X810XXS6EZI2 firmware dump (using
`device/samsung/sm8550-common/extract-files.py` so the fixups are applied), and
apply `tools/vendor-sm8550-common-x810.patch`.

Apply the SystemUI fix that keeps the whole screen from flashing at full
brightness on the always-on display (on entering it and when pressing the
fingerprint sensor):

```sh
git -C frameworks/base am /path/to/x810-lineage/tools/frameworks-base-udfps-aod-dim.patch
```

Then:

```sh
source build/envsetup.sh
breakfast gts9pwifi
m bacon
```

## Source code

| Path | Repository |
|---|---|
| `device/samsung/gts9pwifi` | [android_device_samsung_gts9pwifi](https://github.com/hychian/android_device_samsung_gts9pwifi) |
| `device/samsung/sm8550-common` | [android_device_samsung_sm8550-common](https://github.com/hychian/android_device_samsung_sm8550-common) |
| `kernel/samsung/sm8550` | [android_kernel_samsung_sm8550](https://github.com/hychian/android_kernel_samsung_sm8550) |
| `kernel/samsung/sm8550-modules` | [android_kernel_samsung_sm8550-modules](https://github.com/hychian/android_kernel_samsung_sm8550-modules) |
| `kernel/samsung/sm8550-devicetrees` | [android_kernel_samsung_sm8550-devicetrees](https://github.com/hychian/android_kernel_samsung_sm8550-devicetrees) |

Each repository starts with a single commit that imports the upstream tree,
followed by the SM-X810 changes. The kernel source for each release is tagged
in the kernel repository with the release name (e.g. `lineage-23.2-20261207`).

## Tools

- `tools/make-kernel-zip.sh`: builds a recovery-flashable, kernel-only package
  (boot, vendor_boot, dtbo, vendor_dlkm, system_dlkm) from a LineageOS OTA zip.

## Credits

- [LineageOS](https://lineageos.org)
- [samsung-sm8550-tab](https://github.com/samsung-sm8550-tab) for the Galaxy Tab S9 series bring-up

## Disclaimer

This is an unofficial build, not affiliated with LineageOS or Samsung. You
install it at your own risk. Unlocking the bootloader permanently trips Knox.
