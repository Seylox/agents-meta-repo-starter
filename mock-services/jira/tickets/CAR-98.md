---
key: CAR-98
project: CAR
type: Epic
summary: Glare handling in walk-around capture
status: Done
priority: High
assignee: roy
reporter: ava
labels: [glare]
created: 2026-07-28T09:00:00+02:00
updated: 2026-09-02T14:10:00+02:00
---
Outdoor returns in direct sun produced false "new scratch" results from reflections. Added glare
flagging in capture and `ignore_glare` to the shared config, defaulted on.

Landed in core, both SDKs and both wrappers. Post-mortem on the Flutter release order is in the
domain archive (`domains/car/archive/CAR-98.md`): the wrapper pin was bumped before the SDK release
was tagged, CI was green everywhere, and two integrators got a broken pin for a day.
