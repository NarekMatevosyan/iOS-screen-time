# Flutter Screen Time Analytics

A cross-platform screen time analytics integration for a Flutter application.

The project combines Flutter with native iOS and macOS implementations to collect device usage data, transform it into analytics, and use the resulting insights as the foundation for product-specific functionality.

## Overview

On iOS, the integration uses SwiftUI, DeviceActivity, a Device Activity Report Extension, and Flutter method channels to retrieve and display screen time data.

On macOS, a separate native implementation collects more detailed app-level usage data, including the time spent in individual applications.

The collected data is processed for user activity analytics and passed into the application's core product logic.

## Features

- Custom iOS screen time integration
- Category-based usage reporting
- Total activity duration calculation
- Native SwiftUI screen presented from Flutter
- Communication between Flutter and Swift through a method channel
- Device Activity Report Extension
- Separate native macOS screen time implementation
- App-level usage tracking on macOS
- User activity analytics
- Product-specific logic based on screen time insights

## Tech Stack

- Flutter
- Dart
- Swift
- SwiftUI
- DeviceActivity
- FamilyControls
- ManagedSettings
- App Extensions
- Flutter Method Channels
- Native macOS development

## Architecture

### iOS data flow

```text
Flutter
   ↓
Flutter Method Channel
   ↓
Native Swift / SwiftUI
   ↓
Device Activity Report Extension
   ↓
Category and total activity data
   ↓
Analytics and product-specific logic
   ↓
Flutter
```

### macOS data flow

```text
Native macOS collector
   ↓
App-level screen time data
   ↓
User activity analytics
   ↓
Core product logic
```

## iOS Implementation

### Flutter communication

The native iOS layer exposes a method channel named:

```text
screen_time_channel
```

Supported native calls include:

```text
openScreenTimeScreen
requestScreenTimePermission
```

The native screen returns a dictionary containing the processed usage values back to Flutter.

### Device activity reporting

The report extension processes `DeviceActivityResults` and extracts:

- Usage category name
- Activity duration per category
- Total activity duration

The system category can be excluded from the analytics output.

### Native UI

The SwiftUI interface:

- Displays screen time categories with SF Symbols
- Supports category-based values
- Presents the screen as a native iOS sheet
- Returns the submitted data to Flutter
- Supports submit and cancel flows

## Project Structure

```text
ios/
├── AppDelegate.swift
│   └── Flutter method channel and native screen presentation
│
├── ScreenTimeRootView.swift
│   └── SwiftUI screen for category-based usage data
│
└── ScreenTimeReportExtension/
    ├── ScreenTimeReportExtension.swift
    │   └── Device Activity Report Extension entry point
    │
    ├── CategoryReport.swift
    │   └── Category usage extraction and presentation
    │
    ├── TotalActivityReport.swift
    │   └── Total activity calculation and formatting
    │
    ├── TotalActivityView.swift
    │   └── Total activity SwiftUI view
    │
    ├── Info.plist
    │   └── Report extension configuration
    │
    └── ScreenTimeReportExtension.entitlements
        └── Family Controls and App Group entitlements
```

The macOS implementation uses separate native logic for collecting app-level usage details.

## Requirements

- Flutter SDK
- Xcode
- A physical iOS device
- iOS 15.0 or later
- An Apple Developer account
- Family Controls entitlement approval
- A configured App Group shared by the required targets
- macOS and the permissions required by the native macOS collector

> Screen Time and Family Controls functionality should be tested on a physical Apple device. Simulator support may be limited.

## iOS Setup

### 1. Add the report extension

In Xcode, add a Device Activity Report Extension target to the Flutter iOS project.

Make sure the extension includes:

- `ScreenTimeReportExtension.swift`
- `CategoryReport.swift`
- `TotalActivityReport.swift`
- The required SwiftUI views
- The extension `Info.plist`
- The extension entitlements file

### 2. Enable capabilities

Enable the following capabilities for the required application and extension targets:

- Family Controls
- App Groups

Use the same App Group identifier wherever data must be shared.

Example:

```text
group.com.example.example.shared
```

Replace this identifier with the App Group configured for your Apple Developer account.

### 3. Configure the extension

The extension `Info.plist` should contain the Device Activity report extension point:

```xml
<key>EXAppExtensionAttributes</key>
<dict>
    <key>EXExtensionPointIdentifier</key>
    <string>com.apple.deviceactivityui.report-extension</string>
</dict>
```

### 4. Request Screen Time authorization

Request individual authorization before attempting to access screen time data:

```swift
try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
```

The authorization call is currently commented out in the provided implementation and must be enabled together with the `FamilyControls` import and capabilities.

### 5. Register the Flutter method channel

The iOS host registers `screen_time_channel` inside `AppDelegate.swift`.

The Flutter side should use the same channel name:

```dart
const screenTimeChannel = MethodChannel('screen_time_channel');
```

Example:

```dart
final granted = await screenTimeChannel.invokeMethod<bool>(
  'requestScreenTimePermission',
);

final result = await screenTimeChannel.invokeMapMethod<String, dynamic>(
  'openScreenTimeScreen',
);
```

### 6. Run the application

```bash
flutter pub get
flutter run
```

Open the iOS workspace when configuring native targets:

```bash
open ios/Runner.xcworkspace
```

## Analytics Use Case

The integration is designed to turn screen time information into usable product data.

On iOS, analytics can be based on:

- Total device activity
- Activity grouped by usage category
- Daily or other configured report intervals

On macOS, analytics can additionally include:

- Individual application names
- Time spent in each application
- App-level usage distribution

These insights can then drive the product's main custom logic rather than being used only for passive reporting.

## Privacy

Screen time data is sensitive user information.

A production implementation should:

- Request explicit user authorization
- Clearly explain why the data is needed
- Collect only the data required by the product
- Avoid logging raw usage data
- Store and transmit data securely
- Follow Apple platform requirements and applicable privacy regulations

## Current Implementation Notes

- The `AuthorizationCenter` permission request is commented out and must be enabled for a production integration.
- The provided extension `Info.plist` and entitlements content is commented out and must be restored as valid property list XML.
- Replace the example App Group identifier with the identifier used by the actual project.
- The current SwiftUI root view includes category value input and payload submission logic.
- The Device Activity report implementation extracts real category duration data from `DeviceActivityResults`.
- macOS collection is implemented through a separate native flow and should be documented further with the exact permissions and APIs used in that target.

## Disclaimer

This project demonstrates a custom integration with Apple screen time technologies. Access to Family Controls and Device Activity APIs depends on Apple entitlements, platform restrictions, user consent, and App Store requirements.
