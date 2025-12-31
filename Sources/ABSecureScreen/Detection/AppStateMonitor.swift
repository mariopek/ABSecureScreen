//
//  AppStateMonitor.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 19, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

protocol AppStateMonitorDelegate: AnyObject {
    func appStateMonitor(_ monitor: AppStateMonitor, didChangeState: AppState)
}

enum AppState {
    case foreground
    case background
}

@available(iOS 13.0, macOS 10.15, *)
class AppStateMonitor {
    
    weak var delegate: AppStateMonitorDelegate?
    private var isMonitoring: Bool = false
    private var backgroundObserver: NSObjectProtocol?
    private var foregroundObserver: NSObjectProtocol?
    
    func start() {
        guard !isMonitoring else { return }
        isMonitoring = true
        
        #if os(iOS)
        backgroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.delegate?.appStateMonitor(self!, didChangeState: .background)
        }
        
        foregroundObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.willEnterForegroundNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.delegate?.appStateMonitor(self!, didChangeState: .foreground)
        }
        #endif
    }
    
    func stop() {
        isMonitoring = false
        
        if let observer = backgroundObserver {
            NotificationCenter.default.removeObserver(observer)
            backgroundObserver = nil
        }
        
        if let observer = foregroundObserver {
            NotificationCenter.default.removeObserver(observer)
            foregroundObserver = nil
        }
    }
}
