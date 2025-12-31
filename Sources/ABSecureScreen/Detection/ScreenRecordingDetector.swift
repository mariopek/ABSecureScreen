//
//  ScreenRecordingDetector.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 19, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

protocol ScreenRecordingDetectorDelegate: AnyObject {
    func screenRecordingDetector(_ detector: ScreenRecordingDetector, isRecording: Bool)
}

@available(iOS 13.0, macOS 10.15, *)
class ScreenRecordingDetector {
    
    weak var delegate: ScreenRecordingDetectorDelegate?
    private var isMonitoring: Bool = false
    private var lastKnownState: Bool = false
    
    #if os(iOS)
    private var captureObserver: NSObjectProtocol?
    
    func start() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        // Get initial state without triggering delegate
        lastKnownState = UIScreen.main.isCaptured
        
        // Observe capture state changes
        captureObserver = NotificationCenter.default.addObserver(
            forName: UIScreen.capturedDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.checkRecordingStatus()
        }
    }
    
    func stop() {
        isMonitoring = false
        
        if let observer = captureObserver {
            NotificationCenter.default.removeObserver(observer)
            captureObserver = nil
        }
    }
    
    private func checkRecordingStatus() {
        let isRecording = UIScreen.main.isCaptured
        
        // Only notify if state actually changed
        if isRecording != lastKnownState {
            lastKnownState = isRecording
            delegate?.screenRecordingDetector(self, isRecording: isRecording)
        }
    }
    
    #else
    func start() {}
    func stop() {}
    #endif
    
    deinit {
        #if os(iOS)
        if let observer = captureObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        #endif
    }
}
