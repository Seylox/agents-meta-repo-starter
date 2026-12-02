import unittest

from handback_core import Capture, CompareConfig, Region, compare


class CompareTests(unittest.TestCase):
    def test_new_scratch_is_reported(self):
        before = Capture([Region("door-left", 400)])
        after = Capture([Region("door-left", 400), Region("scratch-bumper", 60)])
        result = compare(before, after)
        self.assertEqual(result.added, ["scratch-bumper"])
        self.assertTrue(result.changed())

    def test_glare_is_ignored_by_default(self):
        before = Capture([])
        after = Capture([Region("glare-roof", 300, glare=True)])
        self.assertFalse(compare(before, after).changed())

    def test_low_sensitivity_drops_small_regions(self):
        before = Capture([])
        after = Capture([Region("chip-hood", 20)])
        self.assertFalse(compare(before, after, CompareConfig(sensitivity=0.1)).changed())
        self.assertTrue(compare(before, after, CompareConfig(sensitivity=1.0)).changed())

    def test_config_defaults(self):
        c = CompareConfig()
        self.assertEqual((c.sensitivity, c.min_region_px, c.ignore_glare), (0.5, 24, True))


if __name__ == "__main__":
    unittest.main()
