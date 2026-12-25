# lieppos-infx

[Project Infinity X](https://github.com/ProjectInfinity-X) features for
LieppOS 24.0 (LineageOS 24.0, Android 17). Device-neutral; first built and
tested on the Ulefone Armor 29 Pro Thermal (`gq5012bf1`). See
[STATUS.md](STATUS.md) for what has been tested on which phone.

This repo holds no Infinity X code itself. It has three parts:

- **A local manifest.**
  - It swaps 20 LineageOS projects for HenriVSL forks on branch `infx`. Those
    forks carry the Infinity X changes, merged with current LineageOS fixes.
  - It adds InfinitySuite, also from HenriVSL (see below).
  - It adds ten Infinity X repos straight from upstream, each pinned to the
    commit this build was tested with.
- **`overrides/`**: Infinity X versions of LieppOS patches whose code
  Infinity X changed (`overrides/lineage-24/` for `vendor/lieppos`).
- **`patches/`**: small adjustments to the pinned upstream repos.

## What is included

All Infinity X features except:

- PairIP license-check blocking;
- under-display fingerprint options (the fingerprint sensor is in the power key);
- GameSpace and OmniJaws.

Of Infinity X's spoofing tools, only **Play Integrity Fix** is included, with
its Photos, Netflix and Snapchat switches. TrickyStore keybox import, game
props spoofing and storage-encryption spoofing are removed. No keybox is
shipped.

LineageOS branding and MindTheGapps stay as in LieppOS.

## Build

Start from a working LieppOS 24.0 tree (see the device tree's `BUILDING.md`).
Its `.repo/local_manifests/lieppos.xml` defines the `henrivsl` remote that
this manifest uses.

```bash
cd ~/android/lineage
git clone https://github.com/HenriVSL/lieppos-infx ../lieppos-infx
cp ../lieppos-infx/local_manifests/lieppos-infx.xml .repo/local_manifests/
repo sync -c -j8 --force-sync
../lieppos-infx/apply.sh gapps device/ulefone/gq5012bf1   # instead of lieppos-prepare.sh + apply-patches.sh
export LIEPPOS_FLAVOR=gapps    # same flavor as given to apply.sh
source build/envsetup.sh
lunch lineage_gq5012bf1 cp2a userdebug
m superimage
```

`apply.sh` runs the usual LieppOS patch scripts (`vendor/lieppos`, then the
given device tree's `tools/apply-patches.sh`), using `overrides/` through
`LIEPPOS_PATCH_OVERRIDES`. It then applies `patches/`. It is safe to run
again: steps that are already done are skipped.

To go back to plain LieppOS, delete `.repo/local_manifests/lieppos-infx.xml`
and run `repo sync --force-sync`.

Upgrading over plain LieppOS without a wipe works.

## Repos

| What | Where |
|---|---|
| frameworks/base, Settings, Launcher3, lineage-sdk, LineageParts, SystemUI libs, native, av, system/core, telephony, soong, sepolicy (2), ThemePicker, WallpaperPicker2, Telecomm, Bluetooth, Wifi, Connectivity, overlays/Lineage | `HenriVSL/android_*` forks of LineageOS, branch `infx` |
| packages/apps/InfinitySuite | `HenriVSL/android_packages_apps_InfinitySuite`, branch `infx` |
| vendor/support, vendor/extras, external/FadingEdgeLayout, Themes, LMOFreeform, FaceUnlock, Sandbox, ThemeStore, OmniStyle, AxQuickLook | ProjectInfinity-X on GitHub, pinned |
| frameworks/opt/net/wifi | AOSP, plus `patches/frameworks_opt_net_wifi` |

Infinity X publishes frameworks/base, Settings, Launcher3 and InfinitySuite
as history-less snapshots that each new push replaces, so they can't be
pinned. Our versions are kept in the forks above instead.

## Licences

The source code is Apache 2.0 unless a file says otherwise; LMOFreeform is
GPLv3. Credit for the features goes to Project Infinity X and the projects
they build on.

Some upstream repos include prebuilt binaries and fonts under their own terms.
This repo only references them; they are downloaded from upstream by
`repo sync`.
