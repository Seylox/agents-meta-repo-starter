"""Handback Car SDK for Android (Python stand-in for the Kotlin SDK).

Rental and fleet apps embed this to run a walk-around at pickup and at return.
The comparison itself is handback-core; this SDK owns capture, session state
and the platform API surface.
"""
import handback_core as core

SDK_VERSION = "3.2.0"
REQUIRED_CORE_SCHEMA = "1.4.0"


def check_core_pin() -> None:
    """Refuse to run against a core schema this SDK was not built for."""
    if core.SCHEMA_VERSION != REQUIRED_CORE_SCHEMA:
        raise RuntimeError(
            f"car-sdk-android {SDK_VERSION} was built against core schema "
            f"{REQUIRED_CORE_SCHEMA}, found {core.SCHEMA_VERSION}"
        )


class WalkaroundSession:
    """One vehicle handover: a pickup capture, a return capture, a comparison."""

    def __init__(self, config: core.CompareConfig | None = None):
        check_core_pin()
        self.config = config or core.CompareConfig()
        self.pickup = None
        self.ret = None

    def capture_pickup(self, capture: core.Capture) -> None:
        self.pickup = capture

    def capture_return(self, capture: core.Capture) -> None:
        self.ret = capture

    def finish(self) -> core.CompareResult:
        if self.pickup is None or self.ret is None:
            raise ValueError("walk-around needs a pickup and a return capture")
        return core.compare(self.pickup, self.ret, self.config)
