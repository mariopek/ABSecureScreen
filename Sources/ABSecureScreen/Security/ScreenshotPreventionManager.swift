//
//  ScreenshotPreventionManager.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 22, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

protocol ScreenshotPreventionDelegate: AnyObject {
    func screenshotPrevention(_ manager: ScreenshotPreventionManager, didDetectScreenshot: Bool)
}

@available(iOS 13.0, macOS 10.15, *)
class ScreenshotPreventionManager {
    
    weak var delegate: ScreenshotPreventionDelegate?
    private var isEnabled: Bool = false
    
    #if os(iOS)
    private weak var secureTextField: UITextField?
    private var screenshotObserver: NSObjectProtocol?
    #endif
    
    func enable() {
        guard !isEnabled else { return }
        isEnabled = true
        
        #if os(iOS)
        setupScreenshotNotificationObserver()
        setupScreenshotPrevention()
        #endif
    }
    
    func disable() {
        guard isEnabled else { return }
        isEnabled = false
        
        #if os(iOS)
        removeSecureLayer()
        removeScreenshotNotificationObserver()
        #endif
    }
    
    func reapply() {
        #if os(iOS)
        if isEnabled {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                
                var targetWindow: UIWindow?
                
                if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                    targetWindow = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
                }
                
                if targetWindow == nil {
                    targetWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) ?? UIApplication.shared.windows.first
                }
                
                if let window = targetWindow {
                    self.applySecureToWindow(window)
                }
            }
        }
        #endif
    }
    
    #if os(iOS)
    
    private func setupScreenshotPrevention() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self, self.isEnabled else { return }
            
            var targetWindow: UIWindow?
            
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                targetWindow = windowScene.windows.first(where: { $0.isKeyWindow }) ?? windowScene.windows.first
            }
            
            if targetWindow == nil {
                targetWindow = UIApplication.shared.windows.first(where: { $0.isKeyWindow }) ?? UIApplication.shared.windows.first
            }
            
            if let window = targetWindow, window.layer.superlayer != nil {
                self.applySecureToWindow(window)
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    self.setupScreenshotPrevention()
                }
            }
        }
    }
    
    func applySecureToWindow(_ window: UIWindow) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.applySecureToWindow(window)
            }
            return
        }
        
        // Remove existing secure field if any
        if let existingField = secureTextField {
            secureTextField = nil
            existingField.removeFromSuperview()
            existingField.layer.removeFromSuperlayer()
        }
        
        // Create secure text field
        let field = UITextField()
        let view = UIView(frame: CGRect(x: 0, y: 0, width: field.frame.size.width, height: field.frame.size.height))
        
        field.isSecureTextEntry = true
        field.isUserInteractionEnabled = false
        
        window.addSubview(field)
        
        // Layer manipulation - this is what makes screenshots black
        if let superlayer = window.layer.superlayer {
            superlayer.addSublayer(field.layer)
            field.layer.layoutIfNeeded()
            
            if let lastSublayer = field.layer.sublayers?.last {
                lastSublayer.addSublayer(window.layer)
            }
        }
        
        field.leftView = view
        field.leftViewMode = .always
        
        self.secureTextField = field
    }
    
    func removeSecureLayer() {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.removeSecureLayer()
            }
            return
        }
        
        if let field = secureTextField {
            secureTextField = nil
            field.removeFromSuperview()
            field.layer.removeFromSuperlayer()
        }
    }
    
    private func setupScreenshotNotificationObserver() {
        screenshotObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            self.delegate?.screenshotPrevention(self, didDetectScreenshot: true)
        }
    }
    
    private func removeScreenshotNotificationObserver() {
        if let observer = screenshotObserver {
            NotificationCenter.default.removeObserver(observer)
            screenshotObserver = nil
        }
    }
    
    #endif
    
    deinit {
        #if os(iOS)
        removeScreenshotNotificationObserver()
        #endif
    }
}
