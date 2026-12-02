"""Handback Home SDK (Python stand-in for the Kotlin Multiplatform SDK).

Property management and landlord apps embed this to compare a move-in
inspection with a move-out inspection, room by room. One SDK serves both
platforms; the comparison itself is handback-core.
"""
import handback_core as core

SDK_VERSION = "1.6.0"
REQUIRED_CORE_SCHEMA = "1.4.0"


def check_core_pin() -> None:
    if core.SCHEMA_VERSION != REQUIRED_CORE_SCHEMA:
        raise RuntimeError(
            f"home-sdk {SDK_VERSION} was built against core schema "
            f"{REQUIRED_CORE_SCHEMA}, found {core.SCHEMA_VERSION}"
        )


class RoomInspection:
    """One tenancy: a move-in and a move-out capture per room."""

    def __init__(self, rooms: list, config: core.CompareConfig | None = None):
        check_core_pin()
        self.config = config or core.CompareConfig()
        self.rooms = list(rooms)
        self.move_in = {}
        self.move_out = {}

    def capture_move_in(self, room: str, capture: core.Capture) -> None:
        self._check_room(room)
        self.move_in[room] = capture

    def capture_move_out(self, room: str, capture: core.Capture) -> None:
        self._check_room(room)
        self.move_out[room] = capture

    def finish(self) -> dict:
        """Room name -> CompareResult. Every room needs both captures."""
        missing = [r for r in self.rooms if r not in self.move_in or r not in self.move_out]
        if missing:
            raise ValueError(f"rooms without both captures: {missing}")
        return {r: core.compare(self.move_in[r], self.move_out[r], self.config) for r in self.rooms}

    def _check_room(self, room: str) -> None:
        if room not in self.rooms:
            raise ValueError(f"unknown room: {room}")
