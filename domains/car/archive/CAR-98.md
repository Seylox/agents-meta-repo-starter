# CAR-98: Glare handling in walk-around capture

**Status**: Completed 2026-09-02. All five MRs merged; core v1.4.0, SDKs v3.2.0, wrappers v2.1.0
released. Ticket Done.
**Ticket**: CAR-98 (sub-tickets CAR-99 to CAR-103)
**Repositories**: handback-core, car-sdk-android, car-sdk-ios, car-wrapper-flutter,
car-wrapper-reactnative
**Owner**: Roy
**Supporting documents**: `CAR-98/release-order-post-mortem.md`

## Closed 2026-09-02

Outdoor returns in direct sun produced false "new scratch" results from reflections. Capture now
flags glare regions; `CompareConfig.ignore_glare` (default on) drops them before the diff.

| Order | Ticket | Repo | MR | Merged | Tagged |
|---|---|---|---|---|---|
| 1 | CAR-99 | handback-core | !31 | 2026-08-12 | v1.4.0, 2026-08-12 |
| 2 | CAR-100 | car-sdk-android | !58 | 2026-08-20 | v3.2.0, 2026-08-20 |
| 2 | CAR-101 | car-sdk-ios | !36 | 2026-08-24 | v3.2.0, 2026-08-26 |
| 3 | CAR-102 | car-wrapper-flutter | !27 | 2026-08-25 | v2.1.0, 2026-08-25 |
| 3 | CAR-103 | car-wrapper-reactnative | !24 | 2026-08-27 | v2.1.0, 2026-08-27 |

Look at the iOS and Flutter rows. The Flutter plugin was tagged a day before the iOS SDK it
pinned. Everything was green. Two integrators were broken for a day. The post-mortem is in
`CAR-98/release-order-post-mortem.md`; the rule that came out of it is in
`../conventions/release-notes.md` and in the core README (!39, 2026-10-23).

Lasting knowledge moved out before archiving:

- the release-order rule: `conventions/release-notes.md`, `workflows/cross-repo-changes.md`
- "tag is the gate, not merge": `architecture/dependency-graph.md`
- the pin-test blind spot: Gotchas in both SDK `AGENTS.md` files

## Overview

Branch staff at outdoor return lanes got "new scratch" on clean cars whenever the sun hit the
paint. The comparison treated a reflection present in one capture and absent in the other as a
change. Fix: flag glare at capture time (bright, low-texture regions), drop flagged regions in the
comparison when `ignore_glare` is set, default on.

## Decisions

- **Default on.** A false scratch costs more than a missed one under glare; an integrator who
  wants the raw diff turns it off. (Ava, 07-30)
- **Glare detection in capture, filtering in compare.** The SDK sees the frame, the core sees
  regions. Each does the part it can. (Roy, 08-03)
- **Both wrappers expose `ignoreGlare`.** Same option name on both; bool. (08-05)

## Progress log

### 2026-07-29 to 2026-08-12

- Reproduced with the outdoor test set. Measured: 31% of outdoor return captures had at least
  one glare region above the threshold.
- Core MR !31: `ignore_glare` field, region flag, filtering in `compare()`. Schema 1.3.0 to
  1.4.0. Merged and tagged the same day.

### 2026-08-13 to 2026-08-27

- Android SDK adopted first (!58), iOS a few days later (!36) after a capture-pipeline detail.
- Flutter plugin !27 opened against both SDK branches, merged 08-25, tagged 08-25.
- 08-26 morning: two integrator reports, Flutter plugin 2.1.0 fails to resolve iOS SDK 3.2.0.
  The iOS tag was pushed 08-26 at 11:40. Reports stopped by noon.
- React Native plugin held until both tags existed; released 08-27.

### 2026-09-02

- Post-mortem written. Epic Done. Tracker archived.
