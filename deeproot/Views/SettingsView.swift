//
//  SettingsView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI
import FamilyControls

struct SettingsView: View {
    @ObservedObject var scoreManager: ScoreManager
    @ObservedObject var screenTimeManager: ScreenTimeManager
    @State private var showingResetConfirmation = false
    @State private var showingAuthorizationError = false
    @State private var isRequestingAuthorization = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Total Score")
                        Spacer()
                        Text("\(scoreManager.profile.totalScore)")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Total Focus Time")
                        Spacer()
                        Text("\(formatTime(scoreManager.profile.totalFocusTime))")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Current Streak")
                        Spacer()
                        Text("\(scoreManager.profile.currentStreak) days")
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Longest Streak")
                        Spacer()
                        Text("\(scoreManager.profile.longestStreak) days")
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("Statistics")
                }
                
                Section {
                    HStack {
                        Text("Screen Time Permission")
                        Spacer()
                        statusBadge
                    }
                    
                    if screenTimeManager.authorizationStatus != .approved {
                        Button {
                            Task {
                                isRequestingAuthorization = true
                                do {
                                    try await screenTimeManager.requestAuthorization()
                                } catch {
                                    showingAuthorizationError = true
                                }
                                isRequestingAuthorization = false
                            }
                        } label: {
                            HStack {
                                if isRequestingAuthorization {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                }
                                Text(isRequestingAuthorization ? "Requesting..." : "Request Permission")
                            }
                        }
                        .disabled(isRequestingAuthorization)
                    }
                    
                    if let error = screenTimeManager.authorizationError {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                } header: {
                    Text("Permissions")
                } footer: {
                    #if targetEnvironment(simulator)
                    Text("⚠️ Screen Time API is not available on iOS Simulator. Please test on a real device.")
                    #else
                    Text("Screen Time permission is required to block apps during focus sessions.")
                    #endif
                }
                
                Section {
                    Button(role: .destructive) {
                        showingResetConfirmation = true
                    } label: {
                        Label("Reset All Data", systemImage: "trash")
                    }
                } header: {
                    Text("Data")
                } footer: {
                    Text("This will delete all your scores, streaks, and session history.")
                }
            }
            .navigationTitle("Settings")
        }
        .alert("Reset All Data", isPresented: $showingResetConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                scoreManager.resetScore()
            }
        } message: {
            Text("Are you sure you want to reset all data? This action cannot be undone.")
        }
        .alert("Authorization Error", isPresented: $showingAuthorizationError) {
            Button("OK", role: .cancel) { }
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            if let error = screenTimeManager.authorizationError {
                Text(error)
            } else {
                Text("Failed to request Screen Time permission. Please enable it in Settings > Screen Time.")
            }
        }
    }
    
    private var statusBadge: some View {
        Group {
            switch screenTimeManager.authorizationStatus {
            case .approved:
                Label("Approved", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            case .denied:
                Label("Denied", systemImage: "xmark.circle.fill")
                    .foregroundStyle(.red)
            case .notDetermined:
                Label("Not Set", systemImage: "questionmark.circle.fill")
                    .foregroundStyle(.orange)
            @unknown default:
                Label("Unknown", systemImage: "questionmark.circle.fill")
                    .foregroundStyle(.gray)
            }
        }
        .font(.caption)
    }
    
    private func formatTime(_ timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

#Preview {
    SettingsView(
        scoreManager: ScoreManager(),
        screenTimeManager: ScreenTimeManager()
    )
}
