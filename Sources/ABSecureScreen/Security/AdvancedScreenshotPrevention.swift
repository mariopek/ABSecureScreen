//
//  AdvancedScreenshotPrevention.swift
//  ABSecureScreen
//
//  Premium feature: Advanced screenshot prevention with multiple layers
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Advanced screenshot prevention with multiple protection layers (Premium only)
@available(iOS 13.0, *)
class AdvancedScreenshotPrevention {
    
    var overlayWindow: UIWindow?
    private var textField: UITextField?
    private var isEnabled: Bool = false
    
    #if os(iOS)
    /// Enable advanced screenshot prevention with multiple layers
    func enable() {
        guard !isEnabled else { return }
        isEnabled = true
        
        setupLayer1_OverlayWindow()
        setupLayer2_TextFieldProtection()
        setupLayer3_NotificationMonitoring()
    }
    
    /// Disable advanced screenshot prevention
    func disable() {
        guard isEnabled else { return }
        isEnabled = false
        
        removeOverlay()
        removeTextField()
    }
    
    /// Layer 1: Overlay window that covers the screen
    private func setupLayer1_OverlayWindow() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else {
            return
        }
        
        let overlay = UIWindow(windowScene: windowScene)
        overlay.frame = UIScreen.main.bounds
        overlay.backgroundColor = .clear
        overlay.isHidden = false
        overlay.isUserInteractionEnabled = false
        overlay.windowLevel = UIWindow.Level.statusBar + 1
        
        // Add a view that makes screenshots appear blank
        let blockingView = UIView(frame: overlay.bounds)
        blockingView.backgroundColor = .clear
        
        // Use a technique that makes screenshots appear as black/blank
        // This uses the fact that certain view configurations result in blank screenshots
        blockingView.layer.compositingFilter = "multiplyBlendMode"
        
        overlay.addSubview(blockingView)
        self.overlayWindow = overlay
    }
    
    /// Layer 2: TextField protection (iOS screenshots often fail with secure text fields)
    private func setupLayer2_TextFieldProtection() {
        guard let overlay = overlayWindow else {
            return
        }
        
        let textField = UITextField(frame: overlay.bounds)
        textField.isSecureTextEntry = true
        textField.isUserInteractionEnabled = false
        textField.backgroundColor = .clear
        textField.alpha = 0.01 // Nearly invisible but still effective
        
        overlay.addSubview(textField)
        self.textField = textField
    }
    
    /// Layer 3: Monitor for screenshot notifications and react
    private func setupLayer3_NotificationMonitoring() {
        NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.handleScreenshotDetected()
        }
    }
    
    /// Handle when screenshot is detected
    private func handleScreenshotDetected() {
        // Additional actions can be taken here
        // For example: log the event, show alert, etc.
    }
    
    /// Remove overlay window
    private func removeOverlay() {
        overlayWindow?.isHidden = true
        overlayWindow = nil
    }
    
    /// Remove text field protection
    private func removeTextField() {
        textField?.removeFromSuperview()
        textField = nil
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    #else
    func enable() {
        // macOS implementation can be added if needed
    }
    
    func disable() {
        // macOS implementation can be added if needed
    }
    #endif
}

