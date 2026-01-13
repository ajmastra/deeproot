//
//  CreateModeView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI
import FamilyControls

struct CreateModeView: View {
    @ObservedObject var focusModeManager: FocusModeManager
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @Environment(\.dismiss) var dismiss
    
    @State private var modeName: String = ""
    @State private var isWhitelist: Bool = false
    @State private var selection = FamilyActivitySelection()
    @State private var showingPicker = false
    @State private var showingAuthorizationAlert = false
    @State private var isRequestingAuthorization = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Mode Name", text: $modeName)
                } header: {
                    Text("Name")
                }
                
                Section {
                    Picker("Mode Type", selection: $isWhitelist) {
                        Text("Block selected apps").tag(false)
                        Text("Allow selected apps only").tag(true)
                    }
                } header: {
                    Text("Mode Type")
                } footer: {
                    Text(isWhitelist ? "Only selected apps will be accessible during focus sessions." : "Selected apps will be blocked during focus sessions.")
                }
                
                Section {
                    Button {
                        if screenTimeManager.authorizationStatus == .approved {
                            showingPicker = true
                        } else {
                            // Request authorization first
                            Task {
                                isRequestingAuthorization = true
                                do {
                                    try await screenTimeManager.requestAuthorization()
                                    if screenTimeManager.authorizationStatus == .approved {
                                        showingPicker = true
                                    } else {
                                        showingAuthorizationAlert = true
                                    }
                                } catch {
                                    showingAuthorizationAlert = true
                                }
                                isRequestingAuthorization = false
                            }
                        }
                    } label: {
                        HStack {
                            if isRequestingAuthorization {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isRequestingAuthorization ? "Requesting Permission..." : "Select Apps")
                            Spacer()
                            if !selection.applicationTokens.isEmpty || !selection.webDomainTokens.isEmpty {
                                Text("\(selection.applicationTokens.count + selection.webDomainTokens.count) selected")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(isRequestingAuthorization)
                } header: {
                    Text("Apps")
                } footer: {
                    #if targetEnvironment(simulator)
                    Text("⚠️ Screen Time API is not available on iOS Simulator.")
                    #else
                    if screenTimeManager.authorizationStatus != .approved {
                        Text("Screen Time permission is required to select apps.")
                    }
                    #endif
                }
                
                Section {
                    Button {
                        saveMode()
                    } label: {
                        Text("Create Mode")
                            .frame(maxWidth: .infinity)
                    }
                    .disabled(modeName.isEmpty || (selection.applicationTokens.isEmpty && selection.webDomainTokens.isEmpty))
                }
            }
            .navigationTitle("New Focus Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .familyActivityPicker(isPresented: $showingPicker, selection: $selection)
            .alert("Screen Time Permission Required", isPresented: $showingAuthorizationAlert) {
                Button("Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                if let error = screenTimeManager.authorizationError {
                    Text(error)
                } else {
                    Text("Please grant Screen Time permissions in Settings to select apps.")
                }
            }
        }
    }
    
    private func saveMode() {
        // Store the entire FamilyActivitySelection (which is Codable)
        // This is more reliable than trying to store just the token
        var tokenData: Data? = nil
        do {
            // Encode the entire selection
            tokenData = try JSONEncoder().encode(selection)
        } catch {
            print("Failed to encode selection: \(error)")
        }
        
        let newMode = FocusMode(
            name: modeName,
            token: tokenData,
            isCustom: true,
            isWhitelist: isWhitelist
        )
        
        focusModeManager.saveMode(newMode)
        dismiss()
    }
}

#Preview {
    CreateModeView(focusModeManager: FocusModeManager())
}
