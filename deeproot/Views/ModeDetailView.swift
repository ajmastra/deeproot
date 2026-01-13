//
//  ModeDetailView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct ModeDetailView: View {
    let mode: FocusMode
    @ObservedObject var focusModeManager: FocusModeManager
    let isEditable: Bool
    @Environment(\.dismiss) var dismiss
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        Form {
            Section {
                Text(mode.name)
                    .font(.headline)
            } header: {
                Text("Name")
            }
            
            Section {
                Text(mode.isWhitelist ? "Allow selected apps only" : "Block selected apps")
            } header: {
                Text("Mode Type")
            }
            
            if isEditable {
                Section {
                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Label("Delete Mode", systemImage: "trash")
                    }
                }
            }
        }
        .navigationTitle(mode.name)
        .navigationBarTitleDisplayMode(.inline)
        .alert("Delete Mode", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                focusModeManager.deleteMode(mode)
                dismiss()
            }
        } message: {
            Text("Are you sure you want to delete this mode? This action cannot be undone.")
        }
    }
}

#Preview {
    NavigationStack {
        ModeDetailView(
            mode: FocusMode(name: "Test Mode", isCustom: true),
            focusModeManager: FocusModeManager(),
            isEditable: true
        )
    }
}
