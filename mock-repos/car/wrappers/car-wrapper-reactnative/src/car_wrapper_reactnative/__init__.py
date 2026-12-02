"""Handback Car plugin for React Native (Python stand-in for the TypeScript plugin).

Apps built with React Native get one API for both platforms. The plugin forwards
app options to the native SDK of the current platform; it adds no behavior.
Every option an app can pass is listed in SUPPORTED_OPTIONS, which is the
public surface of this plugin.
"""
import car_sdk_android
import car_sdk_ios
import handback_core as core

PLUGIN_VERSION = "2.1.0"
REQUIRED_SDK_VERSION = "3.2.0"

# app-facing option name -> type
SUPPORTED_OPTIONS = {
    "sensitivity": float,
    "minRegionPx": int,
    "ignoreGlare": bool,
}

# app-facing option name -> CompareConfig field
_OPTION_TO_FIELD = {
    "sensitivity": "sensitivity",
    "minRegionPx": "min_region_px",
    "ignoreGlare": "ignore_glare",
}

_SDKS = {"android": car_sdk_android, "ios": car_sdk_ios}


def check_sdk_pins() -> None:
    """Both native SDKs ship inside this plugin; both must match the pin."""
    for name, sdk in _SDKS.items():
        if sdk.SDK_VERSION != REQUIRED_SDK_VERSION:
            raise RuntimeError(
                f"car-wrapper-reactnative {PLUGIN_VERSION} bundles car-sdk-{name} "
                f"{REQUIRED_SDK_VERSION}, found {sdk.SDK_VERSION}"
            )


def config_from_options(options: dict) -> core.CompareConfig:
    """Translate app options into the core config. Unknown options are an error, not a warning."""
    unknown = sorted(set(options) - set(SUPPORTED_OPTIONS))
    if unknown:
        raise ValueError(f"unsupported options: {unknown}")
    for name, value in options.items():
        if not isinstance(value, SUPPORTED_OPTIONS[name]):
            raise TypeError(f"option {name} must be {SUPPORTED_OPTIONS[name].__name__}")
    return core.CompareConfig(**{_OPTION_TO_FIELD[k]: v for k, v in options.items()})


class CarScanner:
    """The app-facing object. One per handover."""

    def __init__(self, platform: str = "android", options: dict | None = None):
        check_sdk_pins()
        if platform not in _SDKS:
            raise ValueError(f"unknown platform: {platform}")
        self.platform = platform
        self.session = _SDKS[platform].WalkaroundSession(config_from_options(options or {}))

    def pickup(self, capture: core.Capture) -> None:
        self.session.capture_pickup(capture)

    def ret(self, capture: core.Capture) -> None:
        self.session.capture_return(capture)

    def finish(self) -> core.CompareResult:
        return self.session.finish()
