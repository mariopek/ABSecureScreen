//
//  LicenseManager.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation

/// License type enumeration
@available(iOS 13.0, macOS 10.15, *)
public enum LicenseType {
    case free
    case premium
}

/// Manages license validation and premium feature access
@available(iOS 13.0, macOS 10.15, *)
class LicenseManager {
    
    /// Validates a license key and returns the license type
    /// - Parameter licenseKey: Optional license key string
    /// - Returns: LicenseType (free or premium)
    func validateLicense(_ licenseKey: String?) -> LicenseType {
        guard let key = licenseKey, !key.isEmpty else {
            return .free
        }
        
        // Basic validation - in production, this would validate against a server
        // For now, we'll use a simple check (can be enhanced later)
        if isValidPremiumKey(key) {
            return .premium
        }
        
        return .free
    }
    
    /// Checks if a license key is a valid premium key
    /// - Parameter key: License key to validate
    /// - Returns: True if premium, false otherwise
    private func isValidPremiumKey(_ key: String) -> Bool {
        // Simple validation - in production, this should:
        // 1. Validate format
        // 2. Check against server/backend
        // 3. Verify signature/cryptography
        // 4. Check expiration
        
        // For now, we'll accept keys that start with "PREMIUM_" as premium
        // This is just for development/testing
        return key.hasPrefix("PREMIUM_") || key.hasPrefix("premium_")
    }
    
    /// Checks if premium features are available
    /// - Parameter licenseType: Current license type
    /// - Returns: True if premium features are available
    func hasPremiumAccess(_ licenseType: LicenseType) -> Bool {
        return licenseType == .premium
    }
}

