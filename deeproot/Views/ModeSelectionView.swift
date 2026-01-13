//
//  ModeSelectionView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct ModeSelectionView: View {
    @ObservedObject var focusModeManager: FocusModeManager
    @ObservedObject var sessionManager: FocusSessionManager
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section("Pre-made Modes") {
                    ForEach(focusModeManager.modes.filter { !$0.isCustom }) { mode in
                        ModeRowView(mode: mode) {
                            Task {
                                // Load token if needed
                                let modeWithToken = focusModeManager.getModeWithToken(by: mode.id) ?? mode
                                await sessionManager.startSession(mode: modeWithToken)
                                dismiss()
                            }
                        }
                    }
                }
                
                Section("Custom Modes") {
                    ForEach(focusModeManager.modes.filter { $0.isCustom }) { mode in
                        ModeRowView(mode: mode) {
                            Task {
                                // Load token if needed
                                let modeWithToken = focusModeManager.getModeWithToken(by: mode.id) ?? mode
                                await sessionManager.startSession(mode: modeWithToken)
                                dismiss()
                            }
                        }
                    }
                }
            }
            .navigationTitle("Select Focus Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct ModeRowView: View {
    let mode: FocusMode
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(mode.name)
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text(mode.isWhitelist ? "Allow selected apps" : "Block selected apps")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    ModeSelectionView(
        focusModeManager: FocusModeManager(),
        sessionManager: FocusSessionManager(
            screenTimeManager: ScreenTimeManager(),
            scoreManager: ScoreManager()
        )
    )
}
