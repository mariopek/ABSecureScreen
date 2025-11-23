//
//  ABSecureScreenConfiguration.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Configuration options for ABSecureScreen SDK
@available(iOS 13.0, macOS 10.15, *)
public struct ABSecureScreenConfiguration {
    
    /// License key for premium features (optional for free tier)
    public var licenseKey: String?
    
    /// Enable screenshot prevention on initialization
    public var enableScreenshotPrevention: Bool
    
    /// Enable screen recording detection on initialization
    public var enableScreenRecordingDetection: Bool
    
    /// Enable app state monitoring on initialization
    public var enableAppStateMonitoring: Bool
    
    /// Custom overlay image for screenshot prevention (Premium only)
    #if canImport(UIKit)
    public var overlayImage: UIImage?
    #endif
    
    /// Enable advanced screenshot prevention layers (Premium only)
    public var enableAdvancedScreenshotPrevention: Bool
    
    /// Enable jailbreak detection (Premium only)
    public var enableJailbreakDetection: Bool
    
    /// Enable debugger detection (Premium only)
    public var enableDebuggerDetection: Bool
    
    /// Enable app tampering detection (Premium only)
    public var enableAppTamperingDetection: Bool
    
    /// Default initializer
    public init(
        licenseKey: String? = nil,
        enableScreenshotPrevention: Bool = true,
        enableScreenRecordingDetection: Bool = true,
        enableAppStateMonitoring: Bool = true,
        enableAdvancedScreenshotPrevention: Bool = false,
        enableJailbreakDetection: Bool = false,
        enableDebuggerDetection: Bool = false,
        enableAppTamperingDetection: Bool = false
    ) {
        self.licenseKey = licenseKey
        self.enableScreenshotPrevention = enableScreenshotPrevention
        self.enableScreenRecordingDetection = enableScreenRecordingDetection
        self.enableAppStateMonitoring = enableAppStateMonitoring
        #if canImport(UIKit)
        self.overlayImage = nil
        #endif
        self.enableAdvancedScreenshotPrevention = enableAdvancedScreenshotPrevention
        self.enableJailbreakDetection = enableJailbreakDetection
        self.enableDebuggerDetection = enableDebuggerDetection
        self.enableAppTamperingDetection = enableAppTamperingDetection
    }
}

