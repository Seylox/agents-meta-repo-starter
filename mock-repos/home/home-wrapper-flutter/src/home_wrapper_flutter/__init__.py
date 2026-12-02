"""Handback Home plugin for Flutter (Python stand-in for the Dart plugin).

Forwards app options to home-sdk and adds no behavior. SUPPORTED_OPTIONS is
the public surface of this plugin.
"""
import handback_core as core
import home_sdk

PLUGIN_VERSION = "1.2.0"
REQUIRED_SDK_VERSION = "1.6.0"

SUPPORTED_OPTIONS = {
    "sensitivity": float,
    "minRegionPx": int,
    "ignoreGlare": bool,
}

_OPTION_TO_FIELD = {
    "sensitivity": "sensitivity",
    "minRegionPx": "min_region_px",
    "ignoreGlare": "ignore_glare",
}


def check_sdk_pin() -> None:
    if home_sdk.SDK_VERSION != REQUIRED_SDK_VERSION:
        raise RuntimeError(
            f"home-wrapper-flutter {PLUGIN_VERSION} bundles home-sdk "
            f"{REQUIRED_SDK_VERSION}, found {home_sdk.SDK_VERSION}"
        )


def config_from_options(options: dict) -> core.CompareConfig:
    unknown = sorted(set(options) - set(SUPPORTED_OPTIONS))
    if unknown:
        raise ValueError(f"unsupported options: {unknown}")
    for name, value in options.items():
        if not isinstance(value, SUPPORTED_OPTIONS[name]):
            raise TypeError(f"option {name} must be {SUPPORTED_OPTIONS[name].__name__}")
    return core.CompareConfig(**{_OPTION_TO_FIELD[k]: v for k, v in options.items()})


class HomeInspector:
    def __init__(self, rooms: list, options: dict | None = None):
        check_sdk_pin()
        self.inspection = home_sdk.RoomInspection(rooms, config_from_options(options or {}))

    def move_in(self, room: str, capture: core.Capture) -> None:
        self.inspection.capture_move_in(room, capture)

    def move_out(self, room: str, capture: core.Capture) -> None:
        self.inspection.capture_move_out(room, capture)

    def finish(self) -> dict:
        return self.inspection.finish()
