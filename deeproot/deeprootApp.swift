//
//  deeprootApp.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

@main
struct deeprootApp: App {
    @StateObject private var screenTimeManager = ScreenTimeManager()
    @StateObject private var scoreManager = ScoreManager()
    @StateObject private var focusModeManager = FocusModeManager()
    @StateObject private var sessionManager: FocusSessionManager
    
    init() {
        let screenTime = ScreenTimeManager()
        let score = ScoreManager()
        let mode = FocusModeManager()
        let session = FocusSessionManager(screenTimeManager: screenTime, scoreManager: score)
        
        _screenTimeManager = StateObject(wrappedValue: screenTime)
        _scoreManager = StateObject(wrappedValue: score)
        _focusModeManager = StateObject(wrappedValue: mode)
        _sessionManager = StateObject(wrappedValue: session)
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(screenTimeManager)
                .environmentObject(scoreManager)
                .environmentObject(focusModeManager)
                .environmentObject(sessionManager)
        }
    }
}
