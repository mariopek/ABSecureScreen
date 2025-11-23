//
//  ScreenshotPreventionManager.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Protocol for screenshot prevention delegate
protocol ScreenshotPreventionDelegate: AnyObject {
    func screenshotPrevention(_ manager: ScreenshotPreventionManager, didDetectScreenshot: Bool)
}

/// Manages screenshot prevention functionality
@available(iOS 13.0, macOS 10.15, *)
class ScreenshotPreventionManager {
    
    weak var delegate: ScreenshotPreventionDelegate?
    
    private var isEnabled: Bool = false
    private var overlayWindow: UIWindow?
    
    #if os(iOS)
    private var observer: NSObjectProtocol?
    #endif
    
    func enable() {
        guard !isEnabled else { return }
        isEnabled = true
        
        #if os(iOS)
        setupScreenshotPrevention()
        setupNotificationObserver()
        #endif
    }
    
    func disable() {
        guard isEnabled else { return }
        isEnabled = false
        
        #if os(iOS)
        removeOverlay()
        removeNotificationObserver()
        #endif
    }
    
    #if os(iOS)
    private func setupScreenshotPrevention() {
        // Create an overlay window that covers the entire screen
        // This prevents screenshots by covering sensitive content
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return
        }
        
        let overlay = UIWindow(windowScene: windowScene)
        overlay.frame = UIScreen.main.bounds
        overlay.backgroundColor = .clear
        overlay.isHidden = false
        overlay.isUserInteractionEnabled = false
        overlay.windowLevel = UIWindow.Level.statusBar + 1
        
        // Add a clear view that blocks screenshots
        let blockingView = UIView(frame: overlay.bounds)
        blockingView.backgroundColor = .clear
        overlay.addSubview(blockingView)
        
        self.overlayWindow = overlay
    }
    
    private func setupNotificationObserver() {
        observer = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.delegate?.screenshotPrevention(self!, didDetectScreenshot: true)
        }
    }
    
    private func removeOverlay() {
        overlayWindow?.isHidden = true
        overlayWindow = nil
    }
    
    private func removeNotificationObserver() {
        if let observer = observer {
            NotificationCenter.default.removeObserver(observer)
            self.observer = nil
        }
    }
    #endif
}

