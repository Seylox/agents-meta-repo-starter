# Dependency Graph

How the Handback Car repositories depend on each other, and what that means for landing a change.

## The graph

```
                      +------------------+
                      |  handback-core   |   SCHEMA_VERSION
                      |  CompareConfig   |   (shared with Home)
                      +--------+---------+
                               |  pinned by REQUIRED_CORE_SCHEMA
              +----------------+----------------+
              |                                 |
              v                                 v
    +------------------+              +------------------+
    |  car-sdk-android |              |   car-sdk-ios    |   SDK_VERSION
    | WalkaroundSession|              | WalkaroundSession|
    +--------+---------+              +--------+---------+
             |  pinned by REQUIRED_SDK_VERSION (both SDKs, same version)
      +------+----------------------------------+------+
      |                                                |
      v                                                v
+----------------------+                 +---------------------------+
|  car-wrapper-flutter |                 | car-wrapper-reactnative   |   PLUGIN_VERSION
|  SUPPORTED_OPTIONS   |                 |  SUPPORTED_OPTIONS        |
+----------------------+                 +---------------------------+
```

Three layers. Every arrow is a version pin, and every pin has a test behind it.

## What each layer owns

| Layer | Owns | Does not own |
|---|---|---|
| core | the config schema, the comparison | anything platform-specific |
| SDK | capture, session state, forwarding the config | new config fields |
| wrapper | the camelCase option surface apps see | behavior |

A new option therefore starts in the core, even when the request comes from a wrapper customer.
The SDKs add no fields of their own.

## Landing order

A change to `CompareConfig` lands in this order, one merge request per repo, each released and
tagged before the next repo bumps its pin:

1. `handback-core`: add the field with a default, bump `SCHEMA_VERSION`.
2. `car-sdk-android` and `car-sdk-ios`: bump `REQUIRED_CORE_SCHEMA`, forward the field, bump
   `SDK_VERSION`. The two SDKs are independent of each other and can land in parallel.
3. `car-wrapper-flutter` and `car-wrapper-reactnative`: bump `REQUIRED_SDK_VERSION`, add the
   option, bump `PLUGIN_VERSION`. Both wrappers pin both SDKs, so neither wrapper starts before
   both SDKs are tagged.

The wrappers depend on both SDKs because one wrapper build ships on both platforms. A Flutter
plugin that works on Android and not on iOS is a broken plugin.

## What the pin tests do

Each SDK has a test asserting `REQUIRED_CORE_SCHEMA == handback_core.SCHEMA_VERSION`; each wrapper
asserts `REQUIRED_SDK_VERSION` against both SDKs. In a workspace with all repos cloned, bumping
the core schema turns both SDK suites red at once. That is the signal to open the SDK tickets. It
is not a reason to bump the SDK pins from the core ticket.

The pin tests also protect the other direction: a wrapper that bumps its pin before the SDK tag
exists is green locally (the SDK source is there) and broken for every integrator (the tag is
not). See `conventions/release-notes.md`, "Release order", and `archive/CAR-98.md` for how that
was learned.

## The core is shared

Home pins the same `handback-core`. A core change is cross-domain even when only Car asked for it,
which is why it is "no by default" in `templates/patterns/autonomy-boundaries.md`. Open the Home
adoption ticket in the same breath as the Car ones, or state explicitly why Home can stay on the
old schema.
