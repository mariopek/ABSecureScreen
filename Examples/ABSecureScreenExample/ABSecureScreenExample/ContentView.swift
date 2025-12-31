//
//  ContentView.swift
//  ABSecureScreenExample
//
//  Copyright © 2025 Mario Pek. All rights reserved.
//  Created: January 28, 2025
//

import SwiftUI
import ABSecureScreen

struct ContentView: View {
    @State private var events: [EventItem] = []
    @State private var isJailbroken = false
    @State private var isRecording = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    protectionCard
                    securityCard
                    
                    Button(action: checkSecurity) {
                        Label("Refresh Status", systemImage: "arrow.clockwise")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
                    eventsCard
                }
                .padding()
            }
            .background(Color.black.ignoresSafeArea())
            .navigationTitle("🔒 ABSecureScreen")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .onAppear {
                setupNotifications()
                checkSecurity()
                addEvent("✅", "SDK Active - Content Protected")
            }
        }
        .navigationViewStyle(.stack)
    }
    
    private var protectionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "shield.checkered")
                    .font(.title2)
                    .foregroundColor(.green)
                Text("Protection Active")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Screenshots → Black")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("Screen Recording → Black")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
            }
            
            if isRecording {
                HStack {
                    Image(systemName: "video.fill")
                        .foregroundColor(.red)
                    Text("Recording Detected")
                        .foregroundColor(.red)
                        .font(.subheadline.bold())
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(16)
    }
    
    private var securityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "lock.shield")
                    .font(.title2)
                    .foregroundColor(.blue)
                Text("Device Security")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            HStack {
                Text("Jailbreak")
                    .foregroundColor(.gray)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: isJailbroken ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                    Text(isJailbroken ? "Detected" : "Safe")
                }
                .foregroundColor(isJailbroken ? .red : .green)
                .font(.subheadline.bold())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(16)
    }
    
    private var eventsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "list.bullet.rectangle")
                    .foregroundColor(.orange)
                Text("Event Log")
                    .font(.headline)
                    .foregroundColor(.white)
                Spacer()
                if !events.isEmpty {
                    Button("Clear") {
                        events.removeAll()
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                }
            }
            
            if events.isEmpty {
                Text("No events yet")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 20)
            } else {
                ForEach(events) { event in
                    HStack(spacing: 10) {
                        Text(event.emoji)
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(event.description)
                                .font(.subheadline)
                                .foregroundColor(.white)
                            Text(event.formattedTime)
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(white: 0.1))
        .cornerRadius(16)
    }
    
    private func setupNotifications() {
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("SecurityEventDetected"),
            object: nil,
            queue: .main
        ) { notification in
            if let emoji = notification.userInfo?["emoji"] as? String,
               let name = notification.userInfo?["name"] as? String {
                addEvent(emoji, name)
                
                if let event = notification.userInfo?["event"] as? SecurityEvent {
                    if event == .screenRecordingStarted {
                        isRecording = true
                    } else if event == .screenRecordingStopped {
                        isRecording = false
                    }
                }
            }
        }
    }
    
    private func checkSecurity() {
        isJailbroken = ABSecureScreenManager.shared.checkJailbreakStatus()
        isRecording = ABSecureScreenManager.shared.isCurrentlyRecording()
    }
    
    private func addEvent(_ emoji: String, _ description: String) {
        let event = EventItem(emoji: emoji, description: description, timestamp: Date())
        events.insert(event, at: 0)
        if events.count > 30 { events = Array(events.prefix(30)) }
    }
}

struct EventItem: Identifiable {
    let id = UUID()
    let emoji: String
    let description: String
    let timestamp: Date
    
    var formattedTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .medium
        return formatter.string(from: timestamp)
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
