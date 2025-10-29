# Bluetooth Scanner - Technical Test

## Overview

You'll work with a Bluetooth scanner app that returns a list of nearby detected devices. Your task is to enhance the user interface, implement suitable error handling, and write integration tests to cover the main business logic.

The project provides a realistic Flutter/Native integration scenario without requiring you to debug hardware-specific Bluetooth issues. You can choose whichever IDE you're most comfortable with and LLM tools are permitted, but code generating tools (e.g., copilot) should be disabled. Questions are encouraged, and you can reference documentation.

**Time allocation: 1 hour**

## Current State

The project provides:
- ✅ **Working Mock Implementation** - Android & iOS mock Bluetooth scanning with realistic device data
- ✅ **Method Channel Integration** - Bidirectional communication between Flutter and native platforms
- ✅ **Mock Mode Toggle** - Easy switching between mock and real implementations via `mockMode` flag

## Your Task

**Primary Objectives:**
1. **UI Development** - Handle the list of returned devices when triggering a bluetooth scan
2. **Error Handling** - Gracefully handle errors that may arise during scanning
3. **Testing** - Integration tests for Flutter and native methods (unit tests would be good too, but tests that cover the flutter-native interaction would be most useful)

**Optional:** Real Bluetooth scanning implementation (mock implementation already provides working data flow), and suitable bluetooth permission requesting & handling.

## Testing Environment

### Required Tools:
- **Fully setup Flutter installation** - version 3.35.0 with Dart 3.9.0
- **IDE of your choice** - for Flutter development & debugging
- **Test device** - can be either Android or iOS (real or emulator), that works with the above Flutter version

### Optional Hardware (for optional tasks):
- **Real Android and iOS test device** - for testing real BLE interactions
- **Test Bluetooth devices** - phones, headphones, fitness trackers, etc. to detect during scanning
- **Android Studio** for native Android implementation, and **XCode** for native iOS implementation

## Documentation References for Core Exercise

### Flutter Method Channels:
- [Flutter Platform Channels](https://docs.flutter.dev/platform-integration/platform-channels)
- [Method Channel Documentation](https://api.flutter.dev/flutter/services/MethodChannel-class.html)

## Documentation References for Optional Exercise

### Android Bluetooth Development:
- [Bluetooth LE Overview](https://developer.android.com/guide/topics/connectivity/bluetooth/ble-overview)
- [Bluetooth Permissions](https://developer.android.com/guide/topics/connectivity/bluetooth/permissions)

### iOS Bluetooth Development:
- [Core Bluetooth Programming Guide](https://developer.apple.com/library/archive/documentation/NetworkingInternetWeb/Conceptual/CoreBluetooth_concepts/AboutCoreBluetooth/Introduction.html)
- [CBCentralManager](https://developer.apple.com/documentation/corebluetooth/cbcentralmanager)
- [CBCentralManagerDelegate](https://developer.apple.com/documentation/corebluetooth/cbcentralmanagerdelegate)
- [iOS Bluetooth Permissions](https://developer.apple.com/documentation/bundleresources/information_property_list/nsbluetoothalwaysusagedescription)

Good luck! 🚀
