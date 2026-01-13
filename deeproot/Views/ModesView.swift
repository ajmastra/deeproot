//
//  ModesView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct ModesView: View {
    @ObservedObject var focusModeManager: FocusModeManager
    @EnvironmentObject var screenTimeManager: ScreenTimeManager
    @State private var showingCreateMode = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Pre-made Modes") {
                    ForEach(focusModeManager.modes.filter { !$0.isCustom }) { mode in
                        NavigationLink {
                            ModeDetailView(mode: mode, focusModeManager: focusModeManager, isEditable: false)
                        } label: {
                            ModeListRowView(mode: mode)
                        }
                    }
                }
                
                Section("Custom Modes") {
                    ForEach(focusModeManager.modes.filter { $0.isCustom }) { mode in
                        NavigationLink {
                            ModeDetailView(mode: mode, focusModeManager: focusModeManager, isEditable: true)
                        } label: {
                            ModeListRowView(mode: mode)
                        }
                    }
                }
            }
            .navigationTitle("Focus Modes")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingCreateMode = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateMode) {
                CreateModeView(focusModeManager: focusModeManager)
            }
        }
    }
}

struct ModeListRowView: View {
    let mode: FocusMode
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mode.name)
                    .font(.headline)
                Text(mode.isWhitelist ? "Allow selected apps" : "Block selected apps")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if mode.isCustom {
                Image(systemName: "pencil.circle.fill")
                    .foregroundStyle(.blue)
            }
        }
    }
}

#Preview {
    ModesView(focusModeManager: FocusModeManager())
}
