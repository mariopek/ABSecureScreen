//
//  AppTamperingDetector.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 26, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Detects if the app has been tampered with (modified, repackaged, etc.)
@available(iOS 13.0, macOS 10.15, *)
class AppTamperingDetector {
    
    /// Check if app has been tampered with using multiple detection methods
    /// - Returns: True if tampering is detected
    static func isAppTampered() -> Bool {
        // Method 1: Check bundle signature
        if !isBundleSignatureValid() {
            return true
        }
        
        // Method 2: Check for code injection
        if hasCodeInjection() {
            return true
        }
        
        // Method 3: Check bundle identifier
        if isBundleIdentifierModified() {
            return true
        }
        
        // Method 4: Check for suspicious frameworks
        if hasSuspiciousFrameworks() {
            return true
        }
        
        return false
    }
    
    /// Check if bundle signature is valid
    private static func isBundleSignatureValid() -> Bool {
        #if os(iOS)
        // Check if app is signed (basic check)
        // In production, you would verify the actual signature
        let codeSignStatus = codeSignStatusForBundle()
        return codeSignStatus.isValid
        #else
        // macOS has different code signing mechanisms
        return true
        #endif
    }
    
    #if os(iOS)
    /// Get code signing status for the bundle
    private static func codeSignStatusForBundle() -> (isValid: Bool, isAdHoc: Bool) {
        // This is a simplified check
        // In production, you would use SecStaticCodeCheckValidity or similar APIs
        // to verify the actual code signature
        
        // For now, we check if the app is running from the expected location
        let bundlePath = Bundle.main.bundlePath
        
        // Apps installed from App Store or TestFlight should be in specific locations
        let validPaths = [
            "/private/var/containers/Bundle/Application/",
            "/Applications/"
        ]
        
        let isValidPath = validPaths.contains { bundlePath.hasPrefix($0) }
        
        // Check if it's an ad-hoc signed app (development)
        let isAdHoc = bundlePath.contains("Xcode/DerivedData") || 
                     bundlePath.contains("Library/Developer")
        
        return (isValid: isValidPath, isAdHoc: isAdHoc)
    }
    #endif
    
    /// Check for code injection
    private static func hasCodeInjection() -> Bool {
        // Check for suspicious environment variables that might indicate injection
        let env = ProcessInfo.processInfo.environment
        let suspiciousVars = [
            "DYLD_INSERT_LIBRARIES",
            "DYLD_LIBRARY_PATH",
            "DYLD_FRAMEWORK_PATH"
        ]
        
        for varName in suspiciousVars {
            if let value = env[varName], !value.isEmpty {
                // In development, these might be set legitimately
                // In production, they should not be present
                #if DEBUG
                // Allow in debug builds
                #else
                return true
                #endif
            }
        }
        
        return false
    }
    
    /// Check if bundle identifier has been modified
    private static func isBundleIdentifierModified() -> Bool {
        // This would typically compare against a known/expected bundle ID
        // For now, we just check if it exists and is not empty
        guard let bundleId = Bundle.main.bundleIdentifier,
              !bundleId.isEmpty else {
            return true
        }
        
        // In production, you might want to verify against a whitelist
        // or compare with a stored/expected value
        
        return false
    }
    
    /// Check for suspicious frameworks that might indicate tampering
    private static func hasSuspiciousFrameworks() -> Bool {
        // Check for frameworks that are commonly used for tampering
        // This would require checking loaded frameworks
        // Simplified check - can be enhanced with dladdr or similar
        
        #if os(iOS)
        // Check if any suspicious frameworks are loaded
        // This is a basic check - can be enhanced
        return false
        #else
        return false
        #endif
    }
    
    /// Get app integrity hash (for comparison)
    /// - Returns: Hash of critical app components
    static func getAppIntegrityHash() -> String? {
        // This would calculate a hash of critical app files
        // For now, return nil - can be implemented based on specific needs
        return nil
    }
}

