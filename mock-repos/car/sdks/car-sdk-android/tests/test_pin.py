import unittest

import handback_core
import car_sdk_android


class CorePinTests(unittest.TestCase):
    def test_core_schema_matches_pin(self):
        self.assertEqual(
            handback_core.SCHEMA_VERSION,
            car_sdk_android.REQUIRED_CORE_SCHEMA,
            "core changed its schema; bump REQUIRED_CORE_SCHEMA in this SDK and adopt the change",
        )


if __name__ == "__main__":
    unittest.main()
