//
//  AdvancedScreenshotPrevention.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 25, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Advanced screenshot prevention using secure text field layer technique
@available(iOS 13.0, *)
class AdvancedScreenshotPrevention {
    
    #if os(iOS)
    var overlayWindow: UIWindow?
    private var secureField: UITextField?
    private var isEnabled: Bool = false
    private var screenshotObserver: NSObjectProtocol?
    private weak var protectedWindow: UIWindow?
    
    /// Enable advanced screenshot prevention
    func enable() {
        guard !isEnabled else { return }
        isEnabled = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.applyProtection()
            self?.setupObservers()
        }
    }
    
    /// Disable advanced screenshot prevention
    func disable() {
        guard isEnabled else { return }
        isEnabled = false
        
        DispatchQueue.main.async { [weak self] in
            self?.removeProtection()
            self?.removeObservers()
        }
    }
    
    // MARK: - Protection
    
    private func applyProtection() {
        guard let window = getKeyWindow() else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.applyProtection()
            }
            return
        }
        
        makeSecure(window: window)
    }
    
    /// Apply the secure text field layer manipulation
    private func makeSecure(window: UIWindow) {
        guard secureField == nil else { return }
        
        protectedWindow = window
        
        // Create secure text field
        let field = UITextField()
        field.isSecureTextEntry = true
        field.isUserInteractionEnabled = false
        field.backgroundColor = .clear
        
        // Container for leftView
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        
        // Add to window
        window.addSubview(field)
        field.frame = CGRect(x: 0, y: 0, width: 1, height: 1)
        
        guard let windowSuperlayer = window.layer.superlayer else {
            secureField = field
            return
        }
        
        // Add field layer to superlayer
        windowSuperlayer.addSublayer(field.layer)
        field.layer.frame = window.layer.frame
        
        // Force layout
        field.layoutIfNeeded()
        
        // Get secure layer
        guard let secureLayer = field.layer.sublayers?.last else {
            secureField = field
            return
        }
        
        secureLayer.frame = field.layer.bounds
        
        // Add window layer to secure layer
        secureLayer.addSublayer(window.layer)
        
        // Fix position
        window.layer.position = CGPoint(x: secureLayer.bounds.midX, y: secureLayer.bounds.midY)
        
        // Set leftView
        field.leftView = containerView
        field.leftViewMode = .always
        
        secureField = field
    }
    
    private func removeProtection() {
        guard let field = secureField,
              let window = protectedWindow,
              let fieldSuperlayer = field.layer.superlayer else {
            secureField?.removeFromSuperview()
            secureField = nil
            return
        }
        
        // Restore window layer
        window.layer.removeFromSuperlayer()
        fieldSuperlayer.addSublayer(window.layer)
        window.layer.position = CGPoint(x: fieldSuperlayer.bounds.midX, y: fieldSuperlayer.bounds.midY)
        
        // Clean up
        field.layer.removeFromSuperlayer()
        field.removeFromSuperview()
        
        secureField = nil
        protectedWindow = nil
    }
    
    // MARK: - Window Discovery
    
    private func getKeyWindow() -> UIWindow? {
        if let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }) {
            return windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
        }
        
        for scene in UIApplication.shared.connectedScenes {
            if let windowScene = scene as? UIWindowScene {
                return windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
            }
        }
        
        return UIApplication.shared.windows.first(where: { $0.isKeyWindow }) ?? UIApplication.shared.windows.first
    }
    
    // MARK: - Observers
    
    private func setupObservers() {
        screenshotObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { _ in
            print("[ABSecureScreen] Screenshot detected - content was protected")
        }
    }
    
    private func removeObservers() {
        if let observer = screenshotObserver {
            NotificationCenter.default.removeObserver(observer)
            screenshotObserver = nil
        }
    }
    
    deinit {
        removeObservers()
    }
    
    #else
    var overlayWindow: AnyObject?
    func enable() {}
    func disable() {}
    #endif
}
