"""Handback core: compare two captures of the same object and report what changed.

Every Handback product calls `compare()`. The Car SDKs feed it a pickup and a
return walk-around; the Home SDK feeds it a move-in and a move-out inspection.
`CompareConfig` is the shared configuration schema. Any change to it is a
schema change for every consumer, so SCHEMA_VERSION moves with it.
"""
from dataclasses import dataclass, field

SCHEMA_VERSION = "1.4.0"


@dataclass(frozen=True)
class CompareConfig:
    """Shared comparison settings. Consumers pin SCHEMA_VERSION, not fields."""

    sensitivity: float = 0.5   # 0.0 to 1.0; higher reports smaller changes
    min_region_px: int = 24    # regions smaller than this are noise
    ignore_glare: bool = True  # drop regions the capture flagged as glare


@dataclass(frozen=True)
class Region:
    """One detected region in a capture. A stand-in for a bounding box."""

    label: str
    size_px: int
    glare: bool = False


@dataclass
class Capture:
    """One capture: the regions a device detected on the object."""

    regions: list = field(default_factory=list)


@dataclass
class CompareResult:
    added: list = field(default_factory=list)     # labels present after, not before
    removed: list = field(default_factory=list)   # labels present before, not after

    def changed(self) -> bool:
        return bool(self.added or self.removed)


def _threshold(config: CompareConfig) -> float:
    # Higher sensitivity lowers the size a region needs to count.
    return config.min_region_px * (1.5 - config.sensitivity)


def _significant(capture: Capture, config: CompareConfig) -> set:
    keep = set()
    for r in capture.regions:
        if config.ignore_glare and r.glare:
            continue
        if r.size_px < _threshold(config):
            continue
        keep.add(r.label)
    return keep


def compare(before: Capture, after: Capture, config: CompareConfig = CompareConfig()) -> CompareResult:
    """Report which significant regions appeared or disappeared between captures."""
    b = _significant(before, config)
    a = _significant(after, config)
    return CompareResult(added=sorted(a - b), removed=sorted(b - a))
