import unittest

import car_sdk_android
import car_sdk_ios
import car_wrapper_reactnative


class SdkPinTests(unittest.TestCase):
    def test_android_sdk_matches_pin(self):
        self.assertEqual(car_sdk_android.SDK_VERSION, car_wrapper_reactnative.REQUIRED_SDK_VERSION)

    def test_ios_sdk_matches_pin(self):
        self.assertEqual(car_sdk_ios.SDK_VERSION, car_wrapper_reactnative.REQUIRED_SDK_VERSION)


if __name__ == "__main__":
    unittest.main()
