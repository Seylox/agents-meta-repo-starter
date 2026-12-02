import unittest

from handback_core import Capture, CompareConfig, Region
from car_sdk_android import WalkaroundSession


class WalkaroundTests(unittest.TestCase):
    def test_return_scratch_is_found(self):
        s = WalkaroundSession()
        s.capture_pickup(Capture([Region("bumper-rear", 500)]))
        s.capture_return(Capture([Region("bumper-rear", 500), Region("scratch-rear-left", 80)]))
        self.assertEqual(s.finish().added, ["scratch-rear-left"])

    def test_finish_needs_both_captures(self):
        s = WalkaroundSession(CompareConfig())
        s.capture_pickup(Capture([]))
        with self.assertRaises(ValueError):
            s.finish()


if __name__ == "__main__":
    unittest.main()
