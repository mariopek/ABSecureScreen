//
//  ABSecureScreenDelegate.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation

/// Delegate protocol for receiving security events from ABSecureScreen
@available(iOS 13.0, macOS 10.15, *)
public protocol ABSecureScreenDelegate: AnyObject {
    
    /// Called when a security event is detected
    /// - Parameters:
    ///   - manager: The ABSecureScreenManager instance
    ///   - event: The type of security event detected
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent)
    
    /// Called when an error occurs
    /// - Parameters:
    ///   - manager: The ABSecureScreenManager instance
    ///   - error: The error that occurred
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError)
}

/// Optional delegate methods
@available(iOS 13.0, macOS 10.15, *)
public extension ABSecureScreenDelegate {
    func abSecureScreen(_ manager: ABSecureScreenManager, didDetectEvent event: SecurityEvent) {}
    func abSecureScreen(_ manager: ABSecureScreenManager, didEncounterError error: ABSecureScreenError) {}
}

/// Types of security events that can be detected
@available(iOS 13.0, macOS 10.15, *)
public enum SecurityEvent {
    /// Screenshot was attempted
    case screenshotAttempted
    
    /// Screen recording started
    case screenRecordingStarted
    
    /// Screen recording stopped
    case screenRecordingStopped
    
    /// App entered background
    case appEnteredBackground
    
    /// App entered foreground
    case appEnteredForeground
    
    /// Jailbreak detected
    case jailbreakDetected
    
    /// Debugger detected
    case debuggerDetected
    
    /// App tampering detected
    case appTamperingDetected
}

/// Errors that can occur in ABSecureScreen SDK
@available(iOS 13.0, macOS 10.15, *)
public enum ABSecureScreenError: Error {
    /// Configuration error
    case configurationError(String)
    
    /// Unknown error
    case unknown(Error)
}

