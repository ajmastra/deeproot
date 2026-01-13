//
//  HomeView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var scoreManager: ScoreManager
    @ObservedObject var focusModeManager: FocusModeManager
    @ObservedObject var sessionManager: FocusSessionManager
    @State private var showingModeSelection = false
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Score Card
                    scoreCard
                    
                    // Streak Card
                    streakCard
                    
                    // Quick Start
                    quickStartSection
                    
                    // Recent Sessions
                    recentSessionsSection
                }
                .padding()
            }
            .navigationTitle("Deep Root")
            .sheet(isPresented: $showingModeSelection) {
                ModeSelectionView(
                    focusModeManager: focusModeManager,
                    sessionManager: sessionManager
                )
            }
        }
    }
    
    private var scoreCard: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Total Score")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                // Active session indicator
                if sessionManager.isActive {
                    HStack(spacing: 6) {
                        PulsingCircle(color: .green, size: 8)
                        Text("Active")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
            }
            
            Text("\(scoreManager.profile.totalScore)")
                .font(.system(size: 48, weight: .bold))
                .foregroundStyle(
                    sessionManager.isActive ?
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) : LinearGradient(colors: [.primary], startPoint: .leading, endPoint: .trailing)
                )
                .contentTransition(.numericText())
                .animation(.spring(response: 0.3, dampingFraction: 0.7), value: scoreManager.profile.totalScore)
            
            HStack {
                Label("\(Int(scoreManager.profile.totalFocusTime / 60)) min", systemImage: "clock")
                Spacer()
                Label("\(scoreManager.profile.currentStreak) day streak", systemImage: "flame.fill")
                    .foregroundStyle(
                        scoreManager.profile.currentStreak > 0 ?
                        LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .leading,
                            endPoint: .trailing
                        ) : LinearGradient(colors: [.secondary], startPoint: .leading, endPoint: .trailing)
                    )
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background {
            if sessionManager.isActive {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.blue.opacity(0.5), .purple.opacity(0.5)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
            } else {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.ultraThinMaterial)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: sessionManager.isActive)
    }
    
    private var streakCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Streak")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(scoreManager.profile.currentStreak) days")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Longest Streak")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("\(scoreManager.profile.longestStreak) days")
                    .font(.title2)
                    .fontWeight(.semibold)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
    
    private var quickStartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Start")
                .font(.title2)
                .fontWeight(.bold)
            
            Button {
                showingModeSelection = true
            } label: {
                HStack {
                    Image(systemName: sessionManager.isActive ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title2)
                        .rotationEffect(.degrees(sessionManager.isActive ? 0 : 0))
                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: sessionManager.isActive)
                    Text(sessionManager.isActive ? "Session Active" : "Start Focus Session")
                        .fontWeight(.semibold)
                    Spacer()
                    if !sessionManager.isActive {
                        Image(systemName: "chevron.right")
                    }
                }
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background {
                    if sessionManager.isActive {
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(
                    color: sessionManager.isActive ? .green.opacity(0.3) : .blue.opacity(0.3),
                    radius: sessionManager.isActive ? 15 : 10,
                    x: 0,
                    y: sessionManager.isActive ? 8 : 5
                )
            }
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: sessionManager.isActive)
        }
    }
    
    private var recentSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Sessions")
                .font(.title2)
                .fontWeight(.bold)
            
            let recentSessions = Array(scoreManager.sessions.prefix(5))
            
            if recentSessions.isEmpty {
                Text("No sessions yet. Start your first focus session!")
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                ForEach(recentSessions) { session in
                    SessionRowView(session: session, mode: focusModeManager.getMode(by: session.modeId))
                }
            }
        }
    }
}

struct SessionRowView: View {
    let session: FocusSession
    let mode: FocusMode?
    
    private var timeString: String {
        let calendar = Calendar.current
        let sessionDate = session.startTime
        
        if calendar.isDateInToday(sessionDate) {
            // Show time for today's sessions
            let formatter = DateFormatter()
            formatter.timeStyle = .short
            return formatter.string(from: sessionDate)
        } else if calendar.isDateInYesterday(sessionDate) {
            return "Yesterday"
        } else {
            // Show date for older sessions
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            formatter.timeStyle = .none
            return formatter.string(from: sessionDate)
        }
    }
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(mode?.name ?? "Unknown Mode")
                    .font(.headline)
                Text(timeString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(session.duration / 60)) min")
                    .font(.headline)
                Text("+\(session.pointsEarned) pts")
                    .font(.caption)
                    .foregroundStyle(.green)
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
}


#Preview {
    HomeView(
        scoreManager: ScoreManager(),
        focusModeManager: FocusModeManager(),
        sessionManager: FocusSessionManager(
            screenTimeManager: ScreenTimeManager(),
            scoreManager: ScoreManager()
        )
    )
}
