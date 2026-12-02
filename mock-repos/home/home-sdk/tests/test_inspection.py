import unittest

from handback_core import Capture, Region
from home_sdk import RoomInspection


class RoomInspectionTests(unittest.TestCase):
    def test_stain_in_one_room(self):
        i = RoomInspection(["kitchen", "bedroom"])
        for room in ("kitchen", "bedroom"):
            i.capture_move_in(room, Capture([Region(f"{room}-floor", 900)]))
        i.capture_move_out("kitchen", Capture([Region("kitchen-floor", 900), Region("stain-floor", 120)]))
        i.capture_move_out("bedroom", Capture([Region("bedroom-floor", 900)]))
        result = i.finish()
        self.assertEqual(result["kitchen"].added, ["stain-floor"])
        self.assertFalse(result["bedroom"].changed())

    def test_every_room_needs_both_captures(self):
        i = RoomInspection(["hall"])
        i.capture_move_in("hall", Capture([]))
        with self.assertRaises(ValueError):
            i.finish()

    def test_unknown_room_is_rejected(self):
        i = RoomInspection(["hall"])
        with self.assertRaises(ValueError):
            i.capture_move_in("garage", Capture([]))


if __name__ == "__main__":
    unittest.main()
