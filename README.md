# ABSecureScreen SDK

A comprehensive iOS/macOS SDK for preventing screenshots, detecting screen recording, and providing advanced security features for sensitive applications.

## Features

All features are currently **free and open source**. We're monitoring usage to determine future pricing models.

- ✅ **Screenshot prevention** - Basic and advanced multi-layer protection
- ✅ **Screen recording detection** - Real-time detection of screen recording
- ✅ **App background detection** - Monitor when app enters background/foreground
- ✅ **Jailbreak detection** - Detect if device is jailbroken (iOS)
- ✅ **Debugger detection** - Detect if debugger is attached
- ✅ **App tampering detection** - Detect if app has been modified or tampered with
- ✅ **Custom overlay images** - Use custom images for screenshot prevention
- ✅ **Event callbacks** - Comprehensive delegate system for security events
- ✅ **Continuous monitoring** - Periodic security threat monitoring

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/mariopek/ABSecureScreen.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Packages...
2. Enter the repository URL
3. Select version requirements

## Quick Start

```swift
import ABSecureScreen

// Initialize the SDK
ABSecureScreenManager.shared.configure()

// Enable screenshot prevention
ABSecureScreenManager.shared.enableScreenshotPrevention()

// Set delegate for security events
ABSecureScreenManager.shared.delegate = self

// Enable advanced features (all free!)
let config = ABSecureScreenConfiguration(
    enableJailbreakDetection: true,
    enableDebuggerDetection: true,
    enableAppTamperingDetection: true,
    enableAdvancedScreenshotPrevention: true
)
ABSecureScreenManager.shared.configure(config)
```

## Requirements

- iOS 13.0+
- macOS 10.15+
- Swift 5.9+

## Usage

All features are **completely free** - no license key required! Simply configure and use:

```swift
// Basic usage
ABSecureScreenManager.shared.configure()

// With advanced features
let config = ABSecureScreenConfiguration(
    enableScreenshotPrevention: true,
    enableScreenRecordingDetection: true,
    enableAppStateMonitoring: true,
    enableJailbreakDetection: true,
    enableDebuggerDetection: true,
    enableAppTamperingDetection: true,
    enableAdvancedScreenshotPrevention: true
)
ABSecureScreenManager.shared.configure(config)

// Start continuous security monitoring
ABSecureScreenManager.shared.startSecurityMonitoring(interval: 5.0)
```

**Note:** We're currently monitoring usage patterns. A premium model may be introduced in the future based on community feedback and usage analytics.

## Support

For support, email [pekmario@gmail.com](mailto:pekmario@gmail.com) or open an issue on [GitHub](https://github.com/mariopek/ABSecureScreen/issues).

## License

MIT License - see LICENSE file for details

