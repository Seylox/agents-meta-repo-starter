import unittest

from handback_core import Capture, Region
from car_wrapper_reactnative import CarScanner, config_from_options


class OptionTests(unittest.TestCase):
    def test_known_options_are_forwarded(self):
        c = config_from_options({"sensitivity": 0.8, "minRegionPx": 16, "ignoreGlare": False})
        self.assertEqual((c.sensitivity, c.min_region_px, c.ignore_glare), (0.8, 16, False))

    def test_unknown_option_is_rejected(self):
        with self.assertRaises(ValueError):
            config_from_options({"compareTimeoutMs": 12000})

    def test_wrong_type_is_rejected(self):
        with self.assertRaises(TypeError):
            config_from_options({"minRegionPx": "16"})

    def test_end_to_end_on_both_platforms(self):
        for platform in ("android", "ios"):
            s = CarScanner(platform=platform)
            s.pickup(Capture([Region("door-left", 400)]))
            s.ret(Capture([Region("door-left", 400), Region("dent-door-left", 90)]))
            self.assertEqual(s.finish().added, ["dent-door-left"], platform)


if __name__ == "__main__":
    unittest.main()
