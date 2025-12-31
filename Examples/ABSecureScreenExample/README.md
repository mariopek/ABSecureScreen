# ABSecureScreen Example Project

Complete iOS example app demonstrating ABSecureScreen SDK usage.

## Quick Start

1. Open `ABSecureScreenExample.xcodeproj` in Xcode
2. The project is configured to use the local ABSecureScreen package from `../../` (parent directory)
   - If you need to use the remote package instead:
     - File → Add Packages...
     - URL: `https://github.com/mariopek/ABSecureScreen.git`
     - Version: Up to Next Major (1.0.0)
3. Build and run (Cmd+R)

## Features Demonstrated

- ✅ Screenshot blocking (screenshots appear black)
- ✅ Screen recording blocking (recordings appear black)
- ✅ Screenshot detection
- ✅ Screen recording detection
- ✅ Jailbreak detection
- ✅ Debugger detection
- ✅ App tampering detection
- ✅ Real-time security event monitoring UI

## Testing

- **Screenshot**: Press Cmd+Shift+4 (simulator) or Volume+Power (device) - screenshot will appear black
- **Screen Recording**: Start from Control Center - recording will appear black
- **Jailbreak**: Test on a jailbroken device
- **Debugger**: Run with Xcode debugger attached

## Requirements

- iOS 13.0+
- Xcode 14.0+
- Swift 5.9+

## Project Structure

- `ABSecureScreenExampleApp.swift` - App entry point with SDK configuration
- `ContentView.swift` - SwiftUI view with security status and events log
