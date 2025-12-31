# ABSecureScreen SDK

Copyright © 2025 Mario Pek. All rights reserved.

iOS Security SDK for screen content protection and security threat detection.

## Features

| Feature | Description |
|---------|-------------|
| 📸 **Screenshot Protection** | Screenshots appear as black images |
| 🎥 **Screen Recording Protection** | Screen recordings appear black |
| 🔓 **Jailbreak Detection** | Detects jailbroken devices |
| 🐛 **Debugger Detection** | Detects attached debuggers |
| 🔧 **App Tampering Detection** | Detects app modifications |

## Requirements

- iOS 13.0+
- Swift 5.9+
- Xcode 15.0+

## Installation

### Swift Package Manager

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/user/ABSecureScreen.git", from: "1.0.0")
]
```

Or in Xcode: **File → Add Package Dependencies** and enter the repository URL.

## Usage

### SwiftUI App

```swift
import SwiftUI
import ABSecureScreen

@main
struct MyApp: App {
    @Environment(\.scenePhase) var scenePhase
    
    init() {
        configureSDK()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                // Re-apply protection when app becomes active
                ABSecureScreenManager.shared.reapplyScreenshotPrevention()
            }
        }
    }
    
    private func configureSDK() {
        let config = ABSecureScreenConfiguration(
            enableScreenshotPrevention: true,        // Screenshot/recording protection
            enableScreenRecordingDetection: true,    // Screen recording detection
            enableAppStateMonitoring: false,         // Background/foreground tracking
            enableAdvancedScreenshotPrevention: true,// Advanced protection (multiple layers)
            enableJailbreakDetection: true,          // Jailbreak detection
            enableDebuggerDetection: true,           // Debugger detection
            enableAppTamperingDetection: true        // Tampering detection
        )
        
        ABSecureScreenManager.shared.configure(config)
        ABSecureScreenManager.shared.delegate = SDKDelegate.shared
    }
}
```

### UIKit App

**AppDelegate.swift**

```swift
import UIKit
import ABSecureScreen

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(_ application: UIApplication, 
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        // Configure SDK
        let config = ABSecureScreenConfiguration(
            enableScreenshotPrevention: true,
            enableScreenRecordingDetection: true,
            enableAppStateMonitoring: false,
            enableAdvancedScreenshotPrevention: true,
            enableJailbreakDetection: true,
            enableDebuggerDetection: true,
            enableAppTamperingDetection: true
        )
        
        ABSecureScreenManager.shared.configure(config)
        ABSecureScreenManager.shared.delegate = self
        
        // Optional: Start continuous security monitoring
        ABSecureScreenManager.shared.startSecurityMonitoring(interval: 5.0)
        
        return true
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Re-apply protection when app becomes active
        ABSecureScreenManager.shared.reapplyScreenshotPrevention()
    }
}

// MARK: - ABSecureScreenDelegate

extension AppDelegate: ABSecureScreenDelegate {
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent) {
        switch event {
        case .screenshotAttempted:
            print("📸 Screenshot attempted (image is black)")
            
        case .screenRecordingStarted:
            print("🎥 Screen recording started (video is black)")
            
        case .screenRecordingStopped:
            print("⏹️ Screen recording stopped")
            
        case .appEnteredBackground:
            print("🔙 App entered background")
            
        case .appEnteredForeground:
            print("🔜 App entered foreground")
            
        case .jailbreakDetected:
            print("⚠️ Jailbreak detected!")
            showJailbreakAlert()
            
        case .debuggerDetected:
            print("🐛 Debugger detected!")
            
        case .appTamperingDetected:
            print("🔓 App tampering detected!")
        }
    }
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError) {
        print("❌ SDK Error: \(error)")
    }
    
    private func showJailbreakAlert() {
        guard let rootVC = window?.rootViewController else { return }
        
        let alert = UIAlertController(
            title: "Security Warning",
            message: "This device appears to be jailbroken. Some features may be restricted.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        rootVC.present(alert, animated: true)
    }
}
```

**With SceneDelegate (iOS 13+)**

```swift
import UIKit
import ABSecureScreen

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, 
               willConnectTo session: UISceneSession, 
               options connectionOptions: UIScene.ConnectionOptions) {
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = MainViewController()
        window?.makeKeyAndVisible()
        
        // Configure SDK after window is ready
        configureSDK()
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Re-apply protection when scene becomes active
        ABSecureScreenManager.shared.reapplyScreenshotPrevention()
    }
    
    private func configureSDK() {
        let config = ABSecureScreenConfiguration(
            enableScreenshotPrevention: true,
            enableScreenRecordingDetection: true,
            enableAdvancedScreenshotPrevention: true,
            enableJailbreakDetection: true
        )
        
        ABSecureScreenManager.shared.configure(config)
        ABSecureScreenManager.shared.delegate = SDKDelegate.shared
    }
}
```

### Implementing the Delegate (Shared)

```swift
class SDKDelegate: ABSecureScreenDelegate {
    static let shared = SDKDelegate()
    private init() {}
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent) {
        switch event {
        case .screenshotAttempted:
            print("📸 Screenshot attempted (image is black)")
            
        case .screenRecordingStarted:
            print("🎥 Screen recording started (video is black)")
            
        case .screenRecordingStopped:
            print("⏹️ Screen recording stopped")
            
        case .appEnteredBackground:
            print("🔙 App entered background")
            
        case .appEnteredForeground:
            print("🔜 App entered foreground")
            
        case .jailbreakDetected:
            print("⚠️ Jailbreak detected!")
            // Handle: block access, show warning, log event, etc.
            
        case .debuggerDetected:
            print("🐛 Debugger detected!")
            
        case .appTamperingDetected:
            print("🔓 App tampering detected!")
        }
    }
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError) {
        print("❌ SDK Error: \(error)")
    }
}
```

### Continuous Security Monitoring (Optional)

```swift
// Start periodic security checks (every X seconds)
// Checks jailbreak, debugger, and tampering status
ABSecureScreenManager.shared.startSecurityMonitoring(interval: 5.0)

// Stop monitoring
ABSecureScreenManager.shared.stopSecurityMonitoring()
```

### Manual Security Checks

```swift
// Check jailbreak status
let isJailbroken = ABSecureScreenManager.shared.checkJailbreakStatus()

// Check debugger status  
let isDebuggerAttached = ABSecureScreenManager.shared.checkDebuggerStatus()

// Check app tampering status
let isTampered = ABSecureScreenManager.shared.checkAppTamperingStatus()

// Get detailed jailbreak info
let jailbreakDetails = ABSecureScreenManager.shared.getJailbreakDetails()
```

## Configuration Options

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `enableScreenshotPrevention` | Bool | `true` | Enables screenshot/recording protection |
| `enableScreenRecordingDetection` | Bool | `true` | Enables screen recording detection |
| `enableAppStateMonitoring` | Bool | `true` | Tracks background/foreground state |
| `enableAdvancedScreenshotPrevention` | Bool | `false` | Uses multi-layer protection |
| `enableJailbreakDetection` | Bool | `false` | Enables jailbreak detection |
| `enableDebuggerDetection` | Bool | `false` | Enables debugger detection |
| `enableAppTamperingDetection` | Bool | `false` | Enables tampering detection |
| `licenseKey` | String? | `nil` | License key for premium features |

## API Reference

### ABSecureScreenManager

```swift
// Singleton instance
ABSecureScreenManager.shared

// Configuration
func configure(_ configuration: ABSecureScreenConfiguration)

// Screenshot Protection
func enableScreenshotPrevention()
func disableScreenshotPrevention()
func reapplyScreenshotPrevention()
func applyScreenshotPrevention(to window: UIWindow)  // For specific window

// Screen Recording
func enableScreenRecordingDetection()
func disableScreenRecordingDetection()
func isCurrentlyRecording() -> Bool

// App State
func enableAppStateMonitoring()
func disableAppStateMonitoring()

// Security Checks
func checkJailbreakStatus() -> Bool
func checkDebuggerStatus() -> Bool
func checkAppTamperingStatus() -> Bool
func getJailbreakDetails() -> [String: Any]

// Continuous Monitoring
func startSecurityMonitoring(interval: TimeInterval)
func stopSecurityMonitoring()

// Properties
var delegate: ABSecureScreenDelegate?
var isProtectionActive: Bool { get }
var isScreenRecording: Bool { get }
var licenseType: LicenseType { get }
```

### SecurityEvent

```swift
enum SecurityEvent {
    case screenshotAttempted      // User attempted a screenshot
    case screenRecordingStarted   // Screen recording started
    case screenRecordingStopped   // Screen recording stopped
    case appEnteredBackground     // App went to background
    case appEnteredForeground     // App returned to foreground
    case jailbreakDetected        // Jailbreak detected
    case debuggerDetected         // Debugger detected
    case appTamperingDetected     // App modification detected
}
```

## How Protection Works

The SDK uses CALayer manipulation technique combined with `UITextField.isSecureTextEntry` property. This technique ensures that:

1. **Screenshots** - When the user takes a screenshot, the captured image will be **completely black**
2. **Screen Recording** - When the user records the screen, the video content will be **completely black**
3. **Normal Usage** - The app displays normally to the user without any interference

> ⚠️ **Note**: This protection works on iOS 13+ and uses undocumented iOS behavior. Apple may change this behavior in future iOS versions.

## Example Project

See the `Examples/ABSecureScreenExample` folder for a complete demo application.

## License

Copyright © 2025 Mario Pek. All rights reserved.
