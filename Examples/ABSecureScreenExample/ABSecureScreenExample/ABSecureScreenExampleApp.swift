//
//  ABSecureScreenExampleApp.swift
//  ABSecureScreenExample
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 28, 2025
//

import SwiftUI
import ABSecureScreen

@main
struct ABSecureScreenExampleApp: App {
    @Environment(\.scenePhase) var scenePhase
    
    init() {
        configureSDK()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhaseChange(newPhase)
        }
    }
    
    private func configureSDK() {
        // Configure SDK with all security features enabled
        let config = ABSecureScreenConfiguration(
            enableScreenshotPrevention: true,           // Block screenshots (appear black)
            enableScreenRecordingDetection: true,       // Detect & block screen recording
            enableAppStateMonitoring: false,            // Disabled - ABSecureScreenManager handles this internally
            enableAdvancedScreenshotPrevention: true,   // Use multi-layer protection
            enableJailbreakDetection: true,             // Detect jailbroken devices
            enableDebuggerDetection: true,              // Detect debugger attachment
            enableAppTamperingDetection: true           // Detect app modification
        )
        
        ABSecureScreenManager.shared.configure(config)
        ABSecureScreenManager.shared.delegate = SDKDelegate.shared
        
        // Optional: Start continuous security monitoring (checks every 5 seconds)
        // This is for jailbreak/debugger/tampering detection only
        // Screenshot/recording protection works automatically
        ABSecureScreenManager.shared.startSecurityMonitoring(interval: 5.0)
    }
    
    private func handleScenePhaseChange(_ newPhase: ScenePhase) {
        switch newPhase {
        case .active:
            // Re-apply protection when app becomes active
            ABSecureScreenManager.shared.reapplyScreenshotPrevention()
        case .inactive, .background:
            // Protection stays active in background
            break
        @unknown default:
            break
        }
    }
}

// MARK: - SDK Delegate

class SDKDelegate: ABSecureScreenDelegate {
    static let shared = SDKDelegate()
    
    private init() {}
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent) {
        let eventName: String
        let emoji: String
        
        switch event {
        case .screenshotAttempted:
            eventName = "Screenshot Attempted"
            emoji = "📸"
        case .screenRecordingStarted:
            eventName = "Screen Recording Started"
            emoji = "🎥"
        case .screenRecordingStopped:
            eventName = "Screen Recording Stopped"
            emoji = "⏹️"
        case .appEnteredBackground:
            eventName = "App Entered Background"
            emoji = "🔙"
        case .appEnteredForeground:
            eventName = "App Entered Foreground"
            emoji = "🔜"
        case .jailbreakDetected:
            eventName = "Jailbreak Detected"
            emoji = "⚠️"
        case .debuggerDetected:
            eventName = "Debugger Detected"
            emoji = "🐛"
        case .appTamperingDetected:
            eventName = "App Tampering Detected"
            emoji = "🔓"
        }
        
        print("\(emoji) Security Event: \(eventName)")
        
        // Post notification for UI updates
        NotificationCenter.default.post(
            name: NSNotification.Name("SecurityEventDetected"),
            object: nil,
            userInfo: ["event": event, "name": eventName, "emoji": emoji]
        )
    }
    
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError) {
        print("❌ SDK Error: \(error)")
    }
}
