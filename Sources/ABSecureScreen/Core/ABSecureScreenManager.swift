//
//  ABSecureScreenManager.swift
//  ABSecureScreen
//
//  Created on [Date]
//

import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// Main manager class for ABSecureScreen SDK
@available(iOS 13.0, macOS 10.15, *)
public class ABSecureScreenManager {
    
    // MARK: - Singleton
    
    /// Shared instance of ABSecureScreenManager
    public static let shared = ABSecureScreenManager()
    
    // MARK: - Properties
    
    /// Delegate to receive security events
    public weak var delegate: ABSecureScreenDelegate?
    
    /// Current license type
    public private(set) var licenseType: LicenseType = .free
    
    /// Configuration settings
    private var configuration: ABSecureScreenConfiguration?
    
    /// Screenshot prevention manager
    private let screenshotPrevention: ScreenshotPreventionManager
    
    /// Advanced screenshot prevention (Premium only)
    private var advancedScreenshotPrevention: AdvancedScreenshotPrevention?
    
    /// Screen recording detector
    private let screenRecordingDetector: ScreenRecordingDetector
    
    /// App state monitor
    private let appStateMonitor: AppStateMonitor
    
    /// License manager
    private let licenseManager: LicenseManager
    
    // MARK: - Initialization
    
    private init() {
        self.screenshotPrevention = ScreenshotPreventionManager()
        self.screenRecordingDetector = ScreenRecordingDetector()
        self.appStateMonitor = AppStateMonitor()
        self.licenseManager = LicenseManager()
        
        setupObservers()
    }
    
    // MARK: - Public Methods
    
    /// Configure the SDK with optional settings
    /// - Parameter configuration: Configuration object with custom settings
    public func configure(_ configuration: ABSecureScreenConfiguration = ABSecureScreenConfiguration()) {
        self.configuration = configuration
        self.licenseType = licenseManager.validateLicense(configuration.licenseKey)
        
        // Apply configuration
        if configuration.enableScreenshotPrevention {
            if configuration.enableAdvancedScreenshotPrevention {
                enableAdvancedScreenshotPrevention(overlayImage: configuration.overlayImage)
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
        
        // Security features (all currently free)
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
    
    /// Enable screenshot prevention
    public func enableScreenshotPrevention() {
        screenshotPrevention.enable()
        screenshotPrevention.delegate = self
    }
    
    /// Disable screenshot prevention
    public func disableScreenshotPrevention() {
        screenshotPrevention.disable()
        advancedScreenshotPrevention?.disable()
        advancedScreenshotPrevention = nil
    }
    
    /// Enable advanced screenshot prevention
    /// - Parameter overlayImage: Optional custom overlay image
    /// - Note: All features are currently free. Premium model can be introduced later based on usage.
    public func enableAdvancedScreenshotPrevention(overlayImage: UIImage? = nil) {
        #if os(iOS)
        // Disable basic screenshot prevention first
        disableScreenshotPrevention()
        
        // Enable advanced prevention
        let advanced = AdvancedScreenshotPrevention()
        advanced.enable()
        advancedScreenshotPrevention = advanced
        
        // Apply custom overlay image if provided
        if let overlayImage = overlayImage {
            applyCustomOverlay(overlayImage)
        }
        #endif
    }
    
    #if os(iOS)
    /// Apply custom overlay image for screenshot prevention
    private func applyCustomOverlay(_ image: UIImage) {
        guard let overlayWindow = advancedScreenshotPrevention?.overlayWindow else {
            return
        }
        
        let imageView = UIImageView(image: image)
        imageView.frame = overlayWindow.bounds
        imageView.contentMode = .scaleAspectFill
        imageView.alpha = 0.01 // Nearly invisible but still effective
        overlayWindow.addSubview(imageView)
    }
    #endif
    
    /// Enable screen recording detection
    public func enableScreenRecordingDetection() {
        screenRecordingDetector.start()
        screenRecordingDetector.delegate = self
    }
    
    /// Disable screen recording detection
    public func disableScreenRecordingDetection() {
        screenRecordingDetector.stop()
    }
    
    /// Enable app state monitoring (background/foreground detection)
    public func enableAppStateMonitoring() {
        appStateMonitor.start()
        appStateMonitor.delegate = self
    }
    
    /// Disable app state monitoring
    public func disableAppStateMonitoring() {
        appStateMonitor.stop()
    }
    
    // MARK: - Security Features
    // Note: All features are currently free. Premium model can be introduced later based on usage.
    
    /// Check if device is jailbroken
    /// - Returns: True if jailbreak is detected
    /// - Note: All features are currently free. Premium model can be introduced later based on usage.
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
    
    /// Check if debugger is attached
    /// - Returns: True if debugger is detected
    /// - Note: All features are currently free. Premium model can be introduced later based on usage.
    public func checkDebuggerStatus() -> Bool {
        let isDebuggerAttached = DebuggerDetector.isDebuggerAttached()
        if isDebuggerAttached {
            delegate?.abSecureScreen(self, didDetectEvent: .debuggerDetected)
        }
        return isDebuggerAttached
    }
    
    /// Check if app has been tampered with
    /// - Returns: True if tampering is detected
    /// - Note: All features are currently free. Premium model can be introduced later based on usage.
    public func checkAppTamperingStatus() -> Bool {
        let isTampered = AppTamperingDetector.isAppTampered()
        if isTampered {
            delegate?.abSecureScreen(self, didDetectEvent: .appTamperingDetected)
        }
        return isTampered
    }
    
    /// Start continuous monitoring for security threats
    /// This will periodically check for jailbreak, debugger, and tampering
    /// - Parameter interval: Check interval in seconds (default: 5.0)
    /// - Note: All features are currently free. Premium model can be introduced later based on usage.
    public func startSecurityMonitoring(interval: TimeInterval = 5.0) {
        // Start periodic checks
        Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            #if os(iOS)
            _ = self.checkJailbreakStatus()
            #endif
            _ = self.checkDebuggerStatus()
            _ = self.checkAppTamperingStatus()
        }
    }
    
    // MARK: - Private Methods
    
    private func setupObservers() {
        #if os(iOS)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationDidEnterBackground),
            name: UIApplication.didEnterBackgroundNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(applicationWillEnterForeground),
            name: UIApplication.willEnterForegroundNotification,
            object: nil
        )
        #endif
    }
    
    #if os(iOS)
    @objc private func applicationDidEnterBackground() {
        delegate?.abSecureScreen(self, didDetectEvent: .appEnteredBackground)
    }
    
    @objc private func applicationWillEnterForeground() {
        delegate?.abSecureScreen(self, didDetectEvent: .appEnteredForeground)
    }
    #endif
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - ScreenshotPreventionDelegate

extension ABSecureScreenManager: ScreenshotPreventionDelegate {
    func screenshotPrevention(_ manager: ScreenshotPreventionManager, didDetectScreenshot: Bool) {
        delegate?.abSecureScreen(self, didDetectEvent: .screenshotAttempted)
    }
}

// MARK: - ScreenRecordingDetectorDelegate

extension ABSecureScreenManager: ScreenRecordingDetectorDelegate {
    func screenRecordingDetector(_ detector: ScreenRecordingDetector, isRecording: Bool) {
        if isRecording {
            delegate?.abSecureScreen(self, didDetectEvent: .screenRecordingStarted)
        } else {
            delegate?.abSecureScreen(self, didDetectEvent: .screenRecordingStopped)
        }
    }
}

// MARK: - AppStateMonitorDelegate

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

