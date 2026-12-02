---
key: HOME-31
project: HOME
type: Task
summary: Room inspection should allow rooms marked "no access" at move-out
status: To Do
priority: Medium
assignee: dave
reporter: ava
labels: [home]
created: 2026-10-23T11:00:00+02:00
updated: 2026-10-23T11:00:00+02:00
---
Property managers sometimes cannot enter a room at move-out (locked storage, tenant still
present). `RoomInspection.finish()` currently raises because the room lacks a move-out capture.
Allow a room to be marked "no access" with a reason, and report it as unverified instead of
failing the whole inspection.
