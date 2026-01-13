//
//  ContentView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @EnvironmentObject var scoreManager: ScoreManager
    @EnvironmentObject var focusModeManager: FocusModeManager
    @EnvironmentObject var sessionManager: FocusSessionManager
    
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(
                scoreManager: scoreManager,
                focusModeManager: focusModeManager,
                sessionManager: sessionManager
            )
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)
            
            TimerView(
                sessionManager: sessionManager,
                focusModeManager: focusModeManager
            )
            .tabItem {
                Label("Timer", systemImage: sessionManager.isActive ? "timer" : "timer")
            }
            .tag(1)
            .badge(sessionManager.isActive ? "" : nil)
            
            ModesView(focusModeManager: focusModeManager)
                .environmentObject(screenTimeManager)
                .tabItem {
                    Label("Modes", systemImage: "square.grid.2x2")
                }
                .tag(2)
            
            SettingsView(
                scoreManager: scoreManager,
                screenTimeManager: screenTimeManager
            )
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
            .tag(3)
        }
        .onChange(of: sessionManager.isActive) { _, isActive in
            if isActive && selectedTab != 1 {
                // Automatically switch to timer tab when session starts
                selectedTab = 1
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ScreenTimeManager())
        .environmentObject(ScoreManager())
        .environmentObject(FocusModeManager())
        .environmentObject(FocusSessionManager(
            screenTimeManager: ScreenTimeManager(),
            scoreManager: ScoreManager()
        ))
}
