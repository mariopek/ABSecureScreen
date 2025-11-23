//
//  ScreenRecordingDetector.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation
#if canImport(UIKit)
import UIKit
import ReplayKit
#endif

/// Protocol for screen recording detector delegate
protocol ScreenRecordingDetectorDelegate: AnyObject {
    func screenRecordingDetector(_ detector: ScreenRecordingDetector, isRecording: Bool)
}

/// Detects when screen recording is active
@available(iOS 13.0, macOS 10.15, *)
class ScreenRecordingDetector {
    
    weak var delegate: ScreenRecordingDetectorDelegate?
    
    private var isMonitoring: Bool = false
    private var timer: Timer?
    private var wasRecording: Bool = false
    
    #if os(iOS)
    func start() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        // Check immediately
        checkRecordingStatus()
        
        // Set up periodic checking
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkRecordingStatus()
        }
    }
    
    func stop() {
        isMonitoring = false
        timer?.invalidate()
        timer = nil
    }
    
    private func checkRecordingStatus() {
        let isRecording = UIScreen.main.isCaptured
        
        if isRecording != wasRecording {
            wasRecording = isRecording
            delegate?.screenRecordingDetector(self, isRecording: isRecording)
        }
    }
    #else
    func start() {
        // macOS implementation can be added if needed
    }
    
    func stop() {
        // macOS implementation can be added if needed
    }
    #endif
}

