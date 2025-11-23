//
//  JailbreakDetector.swift
//  ABSecureScreen
//
//  Premium feature: Detects if device is jailbroken
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Detects jailbreak status on iOS devices
@available(iOS 13.0, *)
class JailbreakDetector {
    
    /// Check if device is jailbroken using multiple detection methods
    /// - Returns: True if jailbreak is detected
    static func isJailbroken() -> Bool {
        #if os(iOS)
        // Method 1: Check for common jailbreak files
        let jailbreakPaths = [
            "/Applications/Cydia.app",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/bin/bash",
            "/usr/sbin/sshd",
            "/etc/apt",
            "/private/var/lib/apt/",
            "/private/var/lib/cydia",
            "/private/var/mobile/Library/SBSettings/Themes",
            "/private/var/tmp/cydia.log",
            "/Applications/MxTube.app",
            "/Applications/RockApp.app",
            "/Applications/Icy.app",
            "/usr/libexec/ssh-keysign",
            "/Applications/WinterBoard.app",
            "/Applications/SBSettings.app",
            "/Applications/MobileTerminal.app",
            "/Applications/IntelliScreen.app",
            "/Applications/FakeCarrier.app",
            "/Applications/blackra1n.app",
            "/Library/MobileSubstrate/DynamicLibraries/Veency.plist",
            "/Library/MobileSubstrate/DynamicLibraries/LiveClock.plist",
            "/private/var/lib/dpkg/info/cydia.list",
            "/System/Library/LaunchDaemons/com.ikey.bbot.plist",
            "/Library/MobileSubstrate/DynamicLibraries/refit.dylib",
            "/private/var/mobile/Library/SBSettings/Themes",
            "/private/var/stash",
            "/usr/libexec/sftp-server",
            "/usr/bin/sshd",
            "/etc/ssh/sshd_config",
            "/Applications/FlyJB.app",
            "/Applications/Zebra.app",
            "/Applications/Sileo.app"
        ]
        
        for path in jailbreakPaths {
            if FileManager.default.fileExists(atPath: path) {
                return true
            }
        }
        
        // Method 2: Check if we can write to restricted directories
        if canWriteToRestrictedDirectories() {
            return true
        }
        
        // Method 3: Check for suspicious processes
        if hasSuspiciousProcesses() {
            return true
        }
        
        // Method 4: Check for suspicious environment variables
        if hasSuspiciousEnvironmentVariables() {
            return true
        }
        
        // Method 5: Check for suspicious libraries
        if hasSuspiciousLibraries() {
            return true
        }
        
        // Method 6: Check for URL schemes used by jailbreak tools
        if canOpenJailbreakURLSchemes() {
            return true
        }
        
        return false
        #else
        // macOS doesn't have jailbreak concept
        return false
        #endif
    }
    
    #if os(iOS)
    /// Check if app can write to restricted directories (indicates jailbreak)
    private static func canWriteToRestrictedDirectories() -> Bool {
        let testPath = "/private/jailbreak_test"
        do {
            try "test".write(toFile: testPath, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(atPath: testPath)
            return true
        } catch {
            return false
        }
    }
    
    /// Check for suspicious processes that indicate jailbreak
    private static func hasSuspiciousProcesses() -> Bool {
        // This is a simplified check - in production, you might want to use
        // more sophisticated process detection
        // Note: Full process enumeration requires additional permissions
        // This is a basic check that can be enhanced
        return false
    }
    
    /// Check for suspicious environment variables
    private static func hasSuspiciousEnvironmentVariables() -> Bool {
        let env = ProcessInfo.processInfo.environment
        let suspiciousKeys = [
            "DYLD_INSERT_LIBRARIES",
            "DYLD_LIBRARY_PATH"
        ]
        
        for key in suspiciousKeys {
            if env[key] != nil {
                return true
            }
        }
        
        return false
    }
    
    /// Check for suspicious dynamic libraries
    private static func hasSuspiciousLibraries() -> Bool {
        // Check for common jailbreak libraries
        // This would require runtime library enumeration
        // Simplified check - can be enhanced with dladdr or similar
        return false
    }
    
    /// Check if jailbreak URL schemes can be opened
    private static func canOpenJailbreakURLSchemes() -> Bool {
        let jailbreakSchemes = [
            "cydia://",
            "sileo://",
            "zbra://",
            "activator://"
        ]
        
        for scheme in jailbreakSchemes {
            if let url = URL(string: scheme),
               UIApplication.shared.canOpenURL(url) {
                return true
            }
        }
        
        return false
    }
    #endif
}

