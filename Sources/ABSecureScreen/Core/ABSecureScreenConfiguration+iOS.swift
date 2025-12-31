//
//  ABSecureScreenConfiguration+iOS.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 18, 2025
//

#if canImport(UIKit)
import UIKit

@available(iOS 13.0, *)
extension ABSecureScreenConfiguration {
    /// iOS-specific initializer with overlay image support
    public init(
        licenseKey: String? = nil,
        enableScreenshotPrevention: Bool = true,
        enableScreenRecordingDetection: Bool = true,
        enableAppStateMonitoring: Bool = true,
        overlayImage: UIImage? = nil,
        enableAdvancedScreenshotPrevention: Bool = false,
        enableJailbreakDetection: Bool = false,
        enableDebuggerDetection: Bool = false,
        enableAppTamperingDetection: Bool = false
    ) {
        self.licenseKey = licenseKey
        self.enableScreenshotPrevention = enableScreenshotPrevention
        self.enableScreenRecordingDetection = enableScreenRecordingDetection
        self.enableAppStateMonitoring = enableAppStateMonitoring
        self.overlayImage = overlayImage
        self.enableAdvancedScreenshotPrevention = enableAdvancedScreenshotPrevention
        self.enableJailbreakDetection = enableJailbreakDetection
        self.enableDebuggerDetection = enableDebuggerDetection
        self.enableAppTamperingDetection = enableAppTamperingDetection
    }
}
#endif
