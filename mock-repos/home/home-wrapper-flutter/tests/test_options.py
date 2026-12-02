import unittest

from handback_core import Capture, Region
from home_wrapper_flutter import HomeInspector, config_from_options


class OptionTests(unittest.TestCase):
    def test_known_options_are_forwarded(self):
        c = config_from_options({"sensitivity": 0.3})
        self.assertEqual(c.sensitivity, 0.3)

    def test_unknown_option_is_rejected(self):
        with self.assertRaises(ValueError):
            config_from_options({"compareTimeoutMs": 12000})

    def test_end_to_end(self):
        h = HomeInspector(["hall"])
        h.move_in("hall", Capture([Region("hall-wall", 800)]))
        h.move_out("hall", Capture([Region("hall-wall", 800), Region("scuff-wall", 70)]))
        self.assertEqual(h.finish()["hall"].added, ["scuff-wall"])


if __name__ == "__main__":
    unittest.main()
