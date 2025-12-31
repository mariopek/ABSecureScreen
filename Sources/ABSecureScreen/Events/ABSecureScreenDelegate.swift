//
//  ABSecureScreenDelegate.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 17, 2025
//

import Foundation

@available(iOS 13.0, macOS 10.15, *)
public protocol ABSecureScreenDelegate: AnyObject {
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent)
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError)
}

@available(iOS 13.0, macOS 10.15, *)
public extension ABSecureScreenDelegate {
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent) {}
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError) {}
}

@available(iOS 13.0, macOS 10.15, *)
public enum SecurityEvent {
    case screenshotAttempted
    case screenRecordingStarted
    case screenRecordingStopped
    case appEnteredBackground
    case appEnteredForeground
    case jailbreakDetected
    case debuggerDetected
    case appTamperingDetected
}

@available(iOS 13.0, macOS 10.15, *)
public enum ABSecureScreenError: Error {
    case configurationError(String)
    case unknown(Error)
}
