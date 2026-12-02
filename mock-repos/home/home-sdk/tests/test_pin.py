import unittest

import handback_core
import home_sdk


class CorePinTests(unittest.TestCase):
    def test_core_schema_matches_pin(self):
        self.assertEqual(handback_core.SCHEMA_VERSION, home_sdk.REQUIRED_CORE_SCHEMA)


if __name__ == "__main__":
    unittest.main()
