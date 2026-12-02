import unittest

import home_sdk
import home_wrapper_flutter


class SdkPinTests(unittest.TestCase):
    def test_sdk_matches_pin(self):
        self.assertEqual(home_sdk.SDK_VERSION, home_wrapper_flutter.REQUIRED_SDK_VERSION)


if __name__ == "__main__":
    unittest.main()
