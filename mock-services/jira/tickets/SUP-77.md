---
key: SUP-77
project: SUP
type: Support
summary: Return walk-around aborts with COMPARE_TIMEOUT on older Android devices
status: Waiting for engineering
priority: High
assignee: eliza
reporter: eliza
customer: car rental, mid-size, 40 branches (name withheld)
links: [CAR-140]
labels: [car, android, timeout]
created: 2026-10-19T08:41:00+02:00
updated: 2026-10-20T16:05:00+02:00
---
## Customer report

Since the branch staff switched to the new return flow, roughly one in eight returns at busy
branches ends with `COMPARE_TIMEOUT` before the comparison result shows. Staff then redo the
walk-around or skip it, and the deposit dispute ends up with us anyway.

Affected: Android 10 and 11 mid-range devices (the customer's branch fleet). Not reproduced on
current flagships or on iOS.

Customer's app: their own Android app, Handback Car SDK for Android, current release.

## What we checked

- Device logs show the comparison running, then hitting the SDK's fixed 8 second ceiling.
- Captures at busy branches have more regions (more cars in frame, more glare), so comparison
  takes longer on slow devices.
- No crash, no data loss. Purely the ceiling.

## Ask

Let integrators raise the comparison timeout for their device fleet. The customer would set 15 s.
