//
//  AppStateMonitor.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Protocol for app state monitor delegate
protocol AppStateMonitorDelegate: AnyObject {
    func appStateMonitor(_ monitor: AppStateMonitor, didChangeState: AppState)
}

/// App state enumeration
enum AppState {
    case foreground
    case background
}

/// Monitors app state changes (foreground/background)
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

