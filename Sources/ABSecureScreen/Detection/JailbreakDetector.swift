//
//  JailbreakDetector.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 24, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif
#if canImport(MachO)
import MachO
#endif

@available(iOS 13.0, *)
public class JailbreakDetector {
    
    public static func isJailbroken() -> Bool {
        #if targetEnvironment(simulator)
        return false
        #elseif os(iOS)
        var positiveChecks = 0
        let threshold = 2
        
        if checkJailbreakFiles() { positiveChecks += 1 }
        if canWriteToRestrictedDirectories() { positiveChecks += 1 }
        if hasSuspiciousEnvironmentVariables() { positiveChecks += 1 }
        if canOpenJailbreakURLSchemes() { positiveChecks += 1 }
        if hasSuspiciousDylibs() { positiveChecks += 1 }
        
        return positiveChecks >= threshold
        #else
        return false
        #endif
    }
    
    #if os(iOS)
    
    public static func getJailbreakDetails() -> [String: Any] {
        return [
            "isJailbroken": isJailbroken(),
            "jailbreakFilesFound": checkJailbreakFiles(),
            "canWriteRestricted": canWriteToRestrictedDirectories(),
            "suspiciousEnvVars": hasSuspiciousEnvironmentVariables(),
            "jailbreakURLSchemes": canOpenJailbreakURLSchemes(),
            "suspiciousDylibs": hasSuspiciousDylibs()
        ]
    }
    
    private static func checkJailbreakFiles() -> Bool {
        let jailbreakPaths = [
            "/Applications/Cydia.app/Cydia",
            "/Applications/Sileo.app/Sileo",
            "/Applications/Zebra.app/Zebra",
            "/var/lib/cydia",
            "/var/lib/dpkg/info/cydia.list",
            "/private/var/lib/cydia",
            "/Library/MobileSubstrate/MobileSubstrate.dylib",
            "/Library/MobileSubstrate/DynamicLibraries/LiveClock.plist",
            "/usr/sbin/sshd",
            "/etc/ssh/sshd_config",
            "/private/var/containers/Bundle/.installed_unc0ver",
            "/.installed_electra",
            "/var/checkra1n.dmg"
        ]
        
        for path in jailbreakPaths {
            if FileManager.default.fileExists(atPath: path) {
                return true
            }
        }
        return false
    }
    
    private static func canWriteToRestrictedDirectories() -> Bool {
        let testPath = "/private/jailbreak_test_\(UUID().uuidString)"
        do {
            try "test".write(toFile: testPath, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(atPath: testPath)
            return true
        } catch {
            return false
        }
    }
    
    private static func hasSuspiciousEnvironmentVariables() -> Bool {
        let env = ProcessInfo.processInfo.environment
        
        if let dyldInsert = env["DYLD_INSERT_LIBRARIES"], !dyldInsert.isEmpty {
            let suspiciousLibs = ["substrate", "substitute", "frida", "cycript"]
            for lib in suspiciousLibs {
                if dyldInsert.lowercased().contains(lib) {
                    return true
                }
            }
        }
        
        if env["_MSSafeMode"] != nil {
            return true
        }
        
        return false
    }
    
    private static func canOpenJailbreakURLSchemes() -> Bool {
        let jailbreakSchemes = ["cydia://", "sileo://", "zbra://"]
        
        for scheme in jailbreakSchemes {
            if let url = URL(string: scheme) {
                var canOpen = false
                if Thread.isMainThread {
                    canOpen = UIApplication.shared.canOpenURL(url)
                } else {
                    DispatchQueue.main.sync {
                        canOpen = UIApplication.shared.canOpenURL(url)
                    }
                }
                if canOpen { return true }
            }
        }
        return false
    }
    
    private static func hasSuspiciousDylibs() -> Bool {
        let suspiciousDylibs = [
            "MobileSubstrate", "CydiaSubstrate", "SubstrateLoader",
            "libhooker", "substitute", "FridaGadget", "frida-agent"
        ]
        
        #if canImport(MachO)
        let imageCount = _dyld_image_count()
        
        for i in 0..<imageCount {
            guard let imageName = _dyld_get_image_name(i) else { continue }
            let name = String(cString: imageName).lowercased()
            
            for suspicious in suspiciousDylibs {
                if name.contains(suspicious.lowercased()) {
                    return true
                }
            }
        }
        #endif
        
        return false
    }
    
    #endif
}
