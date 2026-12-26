# Test status

The owner's rule: a fix is **potential** on a phone until it has been tested on that phone. Commits that add an untested fix say `[potential]` in the subject.

Status values:

- **verified**: checked on that phone.
- **in use**: part of the build running on that phone, with no problem seen, but not separately checked.
- **potential**: not yet run on that phone.

| What | Ulefone Armor 29 Pro | Oukitel WP60 |
|---|---|---|
| Infinity X features as a whole (forks on `infx`, InfinitySuite, upstream pins) | in use since 2026-12-14. Navigation, PIN entry, AOD and Play Integrity Fix were fixed and checked 2026-12-14 to 12-15 | builds; potential on hardware |
| `android_frameworks_base` infx: AppProfiler CPU monitor values (CpuTracker spin after 74.6 h uptime; the commit subject still says `[potential]`) | verified 2026-12-27: at 82.9 h uptime system_server had used 1340 s of CPU in total (0.45 % of one core on average) and 0.77 s in a 30 s sample; the old build spun one core from 74.6 h | potential |
| `patches/` (frameworks_opt_net_wifi, Settings, Themes) | in use | builds; potential on hardware |
| `overrides/lineage-24/` (microG gate 0001, battery-saver refresh range 0006) | in use | builds; potential on hardware |
| `apply.sh <flavor> <device dir>` (2026-12-25) | in use (Armor tree prepared with it, source identical to before) | not used yet (the WP60 tree has its own `prepare-tree.sh`) |
