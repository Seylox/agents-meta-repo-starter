# Merge Request Management (Car)

The Car layer over the shared pattern. Mechanics (create, view, pipeline, comments, the questions
to ask before opening) are in `templates/patterns/gitlab-mr-workflow.md`. Fill its placeholders
with the values below.

## Ticket prefix

`CAR-<n>`. Example title: `feat(CAR-144): expose compareTimeoutMs`.

## Project paths

| Repository | `--project` |
|---|---|
| handback-core | `handback/core/handback-core` |
| Car SDK Android | `handback/car/sdks/car-sdk-android` |
| Car SDK iOS | `handback/car/sdks/car-sdk-ios` |
| Flutter plugin | `handback/car/wrappers/car-wrapper-flutter` |
| React Native plugin | `handback/car/wrappers/car-wrapper-reactnative` |

The same values are in `repos.yaml` under `project`.

## Car-specific description lines

An MR that bumps a pin adds two lines to the description:

```
Requires: car-sdk-android v3.3.0, car-sdk-ios v3.3.0 (tags exist)
Epic: CAR-140
```

Reviewers check the tags before approving. See `conventions/release-notes.md`.

## Example

```bash
scripts/gitlab/mr-create.sh \
  --project handback/car/wrappers/car-wrapper-reactnative \
  --source feature/CAR-145-compare-timeout \
  --title "feat(CAR-145): expose compareTimeoutMs" \
  --description-file desc.md --draft
scripts/gitlab/pipeline-status.sh \
  --project handback/car/wrappers/car-wrapper-reactnative \
  --branch feature/CAR-145-compare-timeout
```
