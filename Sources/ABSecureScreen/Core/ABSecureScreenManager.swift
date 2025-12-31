//
//  ABSecureScreenManager.swift
//  ABSecureScreen
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 20, 2025
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

@available(iOS 13.0, macOS 10.15, *)
public class ABSecureScreenManager {
    
    // MARK: - Singleton
    
    public static let shared = ABSecureScreenManager()
    
    // MARK: - Properties
    
    public weak var delegate: ABSecureScreenDelegate?
    public private(set) var licenseType: LicenseType = .free
    public private(set) var isProtectionActive: Bool = false
    public private(set) var isScreenRecording: Bool = false
    
    private var configuration: ABSecureScreenConfiguration?
    private let screenshotPrevention: ScreenshotPreventionManager
    private var advancedScreenshotPrevention: AdvancedScreenshotPrevention?
    private let screenRecordingDetector: ScreenRecordingDetector
    private let appStateMonitor: AppStateMonitor
    private let licenseManager: LicenseManager
    private var securityMonitoringTimer: Timer?
    
    #if os(iOS)
    private var screenshotObserver: NSObjectProtocol?
    #endif
    
    // MARK: - Initialization
    
    private init() {
        self.screenshotPrevention = ScreenshotPreventionManager()
        self.screenRecordingDetector = ScreenRecordingDetector()
        self.appStateMonitor = AppStateMonitor()
        self.licenseManager = LicenseManager()
        
        setupDelegates()
        setupObservers()
    }
    
    private func setupDelegates() {
        screenshotPrevention.delegate = self
        screenRecordingDetector.delegate = self
        appStateMonitor.delegate = self
    }
    
    // MARK: - Public Configuration
    
    public func configure(_ configuration: ABSecureScreenConfiguration = ABSecureScreenConfiguration()) {
        self.configuration = configuration
        self.licenseType = licenseManager.validateLicense(configuration.licenseKey)
        
        if configuration.enableScreenshotPrevention {
            if configuration.enableAdvancedScreenshotPrevention {
                #if os(iOS)
                enableAdvancedScreenshotPrevention(overlayImage: configuration.overlayImage)
                #endif
            } else {
                enableScreenshotPrevention()
            }
        }
        
        if configuration.enableScreenRecordingDetection {
            enableScreenRecordingDetection()
        }
        
        if configuration.enableAppStateMonitoring {
            enableAppStateMonitoring()
        }
        
        if configuration.enableJailbreakDetection {
            _ = checkJailbreakStatus()
        }
        
        if configuration.enableDebuggerDetection {
            _ = checkDebuggerStatus()
        }
        
        if configuration.enableAppTamperingDetection {
            _ = checkAppTamperingStatus()
        }
    }
    
    // MARK: - Screenshot Prevention
    
    public func enableScreenshotPrevention() {
        screenshotPrevention.enable()
        isProtectionActive = true
    }
    
    #if os(iOS)
    public func applyScreenshotPrevention(to window: UIWindow) {
        screenshotPrevention.applySecureToWindow(window)
        isProtectionActive = true
    }
    #endif
    
    public func removeScreenshotPrevention() {
        #if os(iOS)
        screenshotPrevention.removeSecureLayer()
        #endif
    }
    
    public func reapplyScreenshotPrevention() {
        screenshotPrevention.reapply()
    }
    
    public func disableScreenshotPrevention() {
        screenshotPrevention.disable()
        advancedScreenshotPrevention?.disable()
        advancedScreenshotPrevention = nil
        isProtectionActive = false
    }
    
    #if os(iOS)
    public func enableAdvancedScreenshotPrevention(overlayImage: UIImage? = nil) {
        screenshotPrevention.disable()
        let advanced = AdvancedScreenshotPrevention()
        advanced.enable()
        advancedScreenshotPrevention = advanced
        isProtectionActive = true
    }
    #endif
    
    // MARK: - Screen Recording Detection
    
    public func enableScreenRecordingDetection() {
        screenRecordingDetector.start()
    }
    
    public func disableScreenRecordingDetection() {
        screenRecordingDetector.stop()
    }
    
    public func isCurrentlyRecording() -> Bool {
        #if os(iOS)
        return UIScreen.main.isCaptured
        #else
        return false
        #endif
    }
    
    // MARK: - App State Monitoring
    
    public func enableAppStateMonitoring() {
        appStateMonitor.start()
    }
    
    public func disableAppStateMonitoring() {
        appStateMonitor.stop()
    }
    
    // MARK: - Security Features
    
    @discardableResult
    public func checkJailbreakStatus() -> Bool {
        #if os(iOS)
        let isJailbroken = JailbreakDetector.isJailbroken()
        if isJailbroken {
            delegate?.abSecureScreen(self, didDetectEvent: .jailbreakDetected)
        }
        return isJailbroken
        #else
        return false
        #endif
    }
    
    @discardableResult
    public func checkDebuggerStatus() -> Bool {
        let isDebuggerAttached = DebuggerDetector.isDebuggerAttached()
        if isDebuggerAttached {
            delegate?.abSecureScreen(self, didDetectEvent: .debuggerDetected)
        }
        return isDebuggerAttached
    }
    
    @discardableResult
    public func checkAppTamperingStatus() -> Bool {
        let isTampered = AppTamperingDetector.isAppTampered()
        if isTampered {
            delegate?.abSecureScreen(self, didDetectEvent: .appTamperingDetected)
        }
        return isTampered
    }
    
    #if os(iOS)
    public func getJailbreakDetails() -> [String: Any] {
        return JailbreakDetector.getJailbreakDetails()
    }
    #endif
    
    public func startSecurityMonitoring(interval: TimeInterval = 5.0) {
        stopSecurityMonitoring()
        securityMonitoringTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.performSecurityCheck()
        }
        performSecurityCheck()
    }
    
    public func stopSecurityMonitoring() {
        securityMonitoringTimer?.invalidate()
        securityMonitoringTimer = nil
    }
    
    private func performSecurityCheck() {
        guard let config = configuration else { return }
        if config.enableJailbreakDetection { _ = checkJailbreakStatus() }
        if config.enableDebuggerDetection { _ = checkDebuggerStatus() }
        if config.enableAppTamperingDetection { _ = checkAppTamperingStatus() }
    }
    
    // MARK: - Private Methods
    
    private func setupObservers() {
        #if os(iOS)
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(applicationWillEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        // Screenshot detection observer
        screenshotObserver = NotificationCenter.default.addObserver(
            forName: UIApplication.userDidTakeScreenshotNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self = self else { return }
            self.delegate?.abSecureScreen(self, didDetectEvent: .screenshotAttempted)
        }
        #endif
    }
    
    #if os(iOS)
    @objc private func applicationDidEnterBackground() {
        delegate?.abSecureScreen(self, didDetectEvent: .appEnteredBackground)
    }
    
    @objc private func applicationWillEnterForeground() {
        delegate?.abSecureScreen(self, didDetectEvent: .appEnteredForeground)
    }
    
    @objc private func applicationDidBecomeActive() {
        isScreenRecording = UIScreen.main.isCaptured
    }
    #endif
    
    deinit {
        stopSecurityMonitoring()
        #if os(iOS)
        if let observer = screenshotObserver {
            NotificationCenter.default.removeObserver(observer)
        }
        #endif
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - ScreenshotPreventionDelegate

@available(iOS 13.0, macOS 10.15, *)
extension ABSecureScreenManager: ScreenshotPreventionDelegate {
    func screenshotPrevention(_ manager: ScreenshotPreventionManager, didDetectScreenshot: Bool) {
        // Screenshot event is now handled by the observer in setupObservers()
    }
}

// MARK: - ScreenRecordingDetectorDelegate

@available(iOS 13.0, macOS 10.15, *)
extension ABSecureScreenManager: ScreenRecordingDetectorDelegate {
    func screenRecordingDetector(_ detector: ScreenRecordingDetector, isRecording: Bool) {
        guard isScreenRecording != isRecording else { return }
        isScreenRecording = isRecording
        
        if isRecording {
            delegate?.abSecureScreen(self, didDetectEvent: .screenRecordingStarted)
        } else {
            delegate?.abSecureScreen(self, didDetectEvent: .screenRecordingStopped)
        }
    }
}

// MARK: - AppStateMonitorDelegate

@available(iOS 13.0, macOS 10.15, *)
extension ABSecureScreenManager: AppStateMonitorDelegate {
    func appStateMonitor(_ monitor: AppStateMonitor, didChangeState: AppState) {
        switch didChangeState {
        case .background:
            delegate?.abSecureScreen(self, didDetectEvent: .appEnteredBackground)
        case .foreground:
            delegate?.abSecureScreen(self, didDetectEvent: .appEnteredForeground)
        }
    }
}
