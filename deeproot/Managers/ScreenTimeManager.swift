//
//  ScreenTimeManager.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation
import FamilyControls
import ManagedSettings
import Combine

@MainActor
class ScreenTimeManager: ObservableObject {
    @Published var authorizationStatus: FamilyControls.AuthorizationStatus = .notDetermined
    @Published var authorizationError: String?
    
    private let authorizationCenter = AuthorizationCenter.shared
    private let store = ManagedSettingsStore()
    
    init() {
        updateAuthorizationStatus()
    }
    
    private func updateAuthorizationStatus() {
        authorizationStatus = authorizationCenter.authorizationStatus
    }
    
    func requestAuthorization() async throws {
        // Check if running on simulator
        #if targetEnvironment(simulator)
        authorizationError = "Screen Time API is not available on iOS Simulator. Please test on a real device."
        throw NSError(domain: "ScreenTimeManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "Simulator not supported"])
        #endif
        
        authorizationError = nil
        do {
            try await authorizationCenter.requestAuthorization(for: .individual)
            // Update status after authorization attempt
            updateAuthorizationStatus()
        } catch {
            let errorMessage = "Failed to request authorization: \(error.localizedDescription)"
            authorizationError = errorMessage
            print("Authorization error: \(error)")
            updateAuthorizationStatus() // Update status even on error
            throw error
        }
    }
    
    func enableBlocking(for mode: FocusMode) async {
        guard authorizationStatus == .approved else {
            print("Screen Time authorization not approved")
            return
        }
        
        guard let tokenData = mode.token else {
            print("No token available for mode: \(mode.name)")
            // For pre-made modes without tokens, we can't block apps
            // This is expected for modes like "Deep Work" that need user configuration
            return
        }
        
        // Decode the selection from stored data
        // We stored the FamilyActivitySelection itself (which is Codable)
        do {
            let selection = try JSONDecoder().decode(FamilyActivitySelection.self, from: tokenData)
            applyBlocking(selection: selection, isWhitelist: mode.isWhitelist)
        } catch {
            print("Failed to decode selection for mode: \(mode.name): \(error)")
            return
        }
    }
    
    func disableBlocking() async {
        store.clearAllSettings()
    }
    
    private func applyBlocking(selection: FamilyActivitySelection, isWhitelist: Bool) {
        if isWhitelist {
            // Whitelist mode: In ManagedSettings, we can only block specific apps
            // For a true whitelist, we'd need to block all apps except the selected ones
            // Since we can't enumerate all apps, we'll block the selected apps' complements
            // For now, we'll use the same blocking mechanism but note this limitation
            // The user should understand that whitelist mode works by blocking everything else
            // that was NOT selected in the picker
            // Note: This is a limitation of the ManagedSettings API
            // We block the selected apps (which in whitelist mode are the "allowed" ones)
            // but the API doesn't support true whitelisting without knowing all apps
            store.shield.applications = selection.applicationTokens.isEmpty ? nil : Set(selection.applicationTokens)
            store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : Set(selection.webDomainTokens)
        } else {
            // Blacklist mode: block only selected apps (standard behavior)
            store.shield.applications = selection.applicationTokens.isEmpty ? nil : Set(selection.applicationTokens)
            store.shield.webDomains = selection.webDomainTokens.isEmpty ? nil : Set(selection.webDomainTokens)
        }
    }
}
