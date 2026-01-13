//
//  FocusModeManager.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation
import Combine

@MainActor
class FocusModeManager: ObservableObject {
    @Published var modes: [FocusMode] = []
    
    private let userDefaults = UserDefaults.standard
    private let modesKey = "savedFocusModes"
    
    init() {
        loadModes()
    }
    
    func loadModes() {
        // Start with default modes
        var loadedModes = FocusMode.defaultModes
        
        // Load custom modes from UserDefaults
        if let data = userDefaults.data(forKey: modesKey),
           let customModes = try? JSONDecoder().decode([FocusMode].self, from: data) {
            loadedModes.append(contentsOf: customModes)
        }
        
        modes = loadedModes
    }
    
    func saveMode(_ mode: FocusMode) {
        // Don't save pre-made modes
        guard mode.isCustom else { return }
        
        // Remove existing mode with same ID if present
        modes.removeAll { $0.id == mode.id }
        
        // Add the updated/new mode
        modes.append(mode)
        
        // Save token data separately if present
        if let tokenData = mode.token {
            saveToken(tokenData, for: mode.id)
        }
        
        // Save only custom modes (without tokens)
        let customModes = modes.filter { $0.isCustom }
        if let data = try? JSONEncoder().encode(customModes) {
            userDefaults.set(data, forKey: modesKey)
        }
    }
    
    private func saveToken(_ tokenData: Data, for modeId: UUID) {
        // Store token data directly
        userDefaults.set(tokenData, forKey: "modeToken_\(modeId.uuidString)")
    }
    
    func loadToken(for modeId: UUID) -> Data? {
        return userDefaults.data(forKey: "modeToken_\(modeId.uuidString)")
    }
    
    func getModeWithToken(by id: UUID) -> FocusMode? {
        guard var mode = modes.first(where: { $0.id == id }) else {
            return nil
        }
        
        // Load token if not already loaded
        if mode.token == nil {
            mode = FocusMode(
                id: mode.id,
                name: mode.name,
                token: loadToken(for: id),
                isCustom: mode.isCustom,
                isWhitelist: mode.isWhitelist
            )
        }
        
        return mode
    }
    
    func deleteMode(_ mode: FocusMode) {
        guard mode.isCustom else { return }
        
        modes.removeAll { $0.id == mode.id }
        
        // Save updated list
        let customModes = modes.filter { $0.isCustom }
        if let data = try? JSONEncoder().encode(customModes) {
            userDefaults.set(data, forKey: modesKey)
        } else {
            userDefaults.removeObject(forKey: modesKey)
        }
    }
    
    func getMode(by id: UUID) -> FocusMode? {
        modes.first { $0.id == id }
    }
}
