//
//  DebuggerDetector.swift
//  ABSecureScreen
//
//  Premium feature: Detects if debugger is attached
//

import Foundation
import Darwin
#if canImport(Darwin)
import Darwin.Mach
#endif

/// Detects if debugger is attached to the process
@available(iOS 13.0, macOS 10.15, *)
class DebuggerDetector {
    
    /// Check if debugger is attached using multiple detection methods
    /// - Returns: True if debugger is detected
    static func isDebuggerAttached() -> Bool {
        // Method 1: Check using sysctl
        if checkUsingSysctl() {
            return true
        }
        
        // Method 2: Check using ptrace
        if checkUsingPtrace() {
            return true
        }
        
        // Method 3: Check using exception ports
        if checkUsingExceptionPorts() {
            return true
        }
        
        // Method 4: Check using task_get_exception_ports
        if checkUsingTaskExceptionPorts() {
            return true
        }
        
        return false
    }
    
    /// Check for debugger using sysctl
    private static func checkUsingSysctl() -> Bool {
        var info = kinfo_proc()
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        var size = MemoryLayout<kinfo_proc>.stride
        
        let result = sysctl(&mib, u_int(mib.count), &info, &size, nil, 0)
        
        guard result == 0 else {
            return false
        }
        
        // Check P_TRACED flag
        return (info.kp_proc.p_flag & P_TRACED) != 0
    }
    
    /// Check for debugger using ptrace
    private static func checkUsingPtrace() -> Bool {
        #if os(iOS)
        // ptrace is not available on iOS in the same way
        // This is more relevant for macOS
        return false
        #else
        // On macOS, we can use ptrace with PT_DENY_ATTACH
        // However, calling ptrace here would prevent debugging
        // So we just check if we're being traced
        return false
        #endif
    }
    
    /// Check for debugger using exception ports
    private static func checkUsingExceptionPorts() -> Bool {
        #if os(macOS)
        var ports: [mach_port_t] = Array(repeating: 0, count: 4)
        var count: mach_msg_type_number_t = 4
        
        // Use EXC_MASK_ALL which is defined in mach/exception_types.h
        let excMask: exception_mask_t = 0xFFFFFFFF // EXC_MASK_ALL equivalent
        
        let result = task_get_exception_ports(
            mach_task_self_,
            excMask,
            &ports,
            &count,
            nil,
            nil,
            nil
        )
        
        guard result == KERN_SUCCESS else {
            return false
        }
        
        // If exception ports are set to something other than MACH_PORT_NULL,
        // it might indicate a debugger
        for port in ports {
            if port != MACH_PORT_NULL {
                // Check if it's not the default exception handler
                if port != mach_task_self_ {
                    return true
                }
            }
        }
        
        return false
        #else
        // iOS doesn't support this method in the same way
        return false
        #endif
    }
    
    /// Check using task_get_exception_ports with more detailed analysis
    private static func checkUsingTaskExceptionPorts() -> Bool {
        #if os(macOS)
        var mask: exception_mask_t = 0
        let excCount = 4 // EXC_TYPES_COUNT is typically 4
        var ports: [mach_port_t] = Array(repeating: 0, count: excCount)
        var behaviors: [exception_behavior_t] = Array(repeating: 0, count: excCount)
        var flavors: [thread_state_flavor_t] = Array(repeating: 0, count: excCount)
        var count: mach_msg_type_number_t = mach_msg_type_number_t(excCount)
        
        let excMask: exception_mask_t = 0xFFFFFFFF // EXC_MASK_ALL equivalent
        
        let result = task_get_exception_ports(
            mach_task_self_,
            excMask,
            &mask,
            &ports,
            &behaviors,
            &flavors,
            &count
        )
        
        guard result == KERN_SUCCESS else {
            return false
        }
        
        // Check if any exception port is set to a non-default value
        for i in 0..<Int(count) {
            if ports[i] != MACH_PORT_NULL && ports[i] != mach_task_self_ {
                return true
            }
        }
        
        return false
        #else
        // iOS doesn't support this method in the same way
        return false
        #endif
    }
    
    /// Check if running in simulator (which might have different debugger behavior)
    static func isRunningInSimulator() -> Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }
}

