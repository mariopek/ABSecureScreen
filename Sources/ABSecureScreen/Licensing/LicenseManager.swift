//
//  LicenseManager.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 16, 2025
//

import Foundation

@available(iOS 13.0, macOS 10.15, *)
public enum LicenseType {
    case free
    case premium
}

@available(iOS 13.0, macOS 10.15, *)
class LicenseManager {
    
    func validateLicense(_ licenseKey: String?) -> LicenseType {
        guard let key = licenseKey, !key.isEmpty else {
            return .free
        }
        
        if isValidPremiumKey(key) {
            return .premium
        }
        
        return .free
    }
    
    private func isValidPremiumKey(_ key: String) -> Bool {
        return key.hasPrefix("PREMIUM_") || key.hasPrefix("premium_")
    }
    
    func hasPremiumAccess(_ licenseType: LicenseType) -> Bool {
        return licenseType == .premium
    }
}
