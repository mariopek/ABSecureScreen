//
//  DebuggerDetector.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 24, 2025
//

import Foundation
import Darwin

@available(iOS 13.0, macOS 10.15, *)
class DebuggerDetector {
    
    static func isDebuggerAttached() -> Bool {
        #if DEBUG
        return false
        #else
        return checkUsingSysctl()
        #endif
    }
    
    private static func checkUsingSysctl() -> Bool {
        var info = kinfo_proc()
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        var size = MemoryLayout<kinfo_proc>.stride
        
        let result = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
        
        guard result == 0 else { return false }
        
        return (info.kp_proc.p_flag & P_TRACED) != 0
    }
    
    static func isRunningInSimulator() -> Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
}
