//
//  TimerView.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import SwiftUI

struct TimerView: View {
    @ObservedObject var sessionManager: FocusSessionManager
    @ObservedObject var focusModeManager: FocusModeManager
    @Environment(\.dismiss) var dismiss
    @State private var showingModeSelection = false
    @State private var iconScale: CGFloat = 1.0
    
    var body: some View {
        VStack(spacing: 40) {
            if sessionManager.isActive {
                // Active session view
                activeSessionView
            } else {
                // Inactive/start view
                startSessionView
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            ZStack {
                // Animated gradient background
                if sessionManager.isActive {
                    AnimatedGradientBackground(isActive: sessionManager.isActive && !sessionManager.isPaused)
                        .ignoresSafeArea()
                } else {
                    LinearGradient(
                        colors: [.gray.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .ignoresSafeArea()
                }
            }
        )
        .animation(.easeInOut(duration: 0.3), value: sessionManager.isActive)
        .sheet(isPresented: $showingModeSelection) {
            ModeSelectionView(
                focusModeManager: focusModeManager,
                sessionManager: sessionManager
            )
        }
    }
    
    private var activeSessionView: some View {
        Group {
            // Mode indicator with animation
            if let mode = sessionManager.currentMode {
                Text(mode.name)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
            
            // Timer display with animations
            VStack(spacing: 8) {
                Text(timeString(from: sessionManager.elapsedTime))
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(
                        LinearGradient(
                            colors: sessionManager.isPaused ? [.gray, .gray] : [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.2), value: sessionManager.elapsedTime)
                
                // Animated points counter
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundStyle(.yellow)
                        .font(.caption)
                        .scaleEffect(sessionManager.currentPoints > 0 ? 1.2 : 1.0)
                        .animation(.spring(response: 0.3, dampingFraction: 0.6).repeatCount(1, autoreverses: true), value: sessionManager.currentPoints)
                    
                    Text("\(sessionManager.currentPoints) points")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, .mint],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .contentTransition(.numericText())
                }
            }
            .padding(.vertical, 40)
            .transition(.scale.combined(with: .opacity))
            
            // Control buttons with animations
            HStack(spacing: 20) {
                if sessionManager.isPaused {
                    Button {
                        sessionManager.resumeSession()
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .frame(width: 70, height: 70)
                            .background(
                                LinearGradient(
                                    colors: [.blue, .cyan],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: Circle()
                            )
                            .shadow(color: .blue.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: sessionManager.isPaused)
                } else {
                    Button {
                        sessionManager.pauseSession()
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .frame(width: 70, height: 70)
                            .background(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: Circle()
                            )
                            .shadow(color: .orange.opacity(0.5), radius: 10, x: 0, y: 5)
                    }
                    .scaleEffect(1.0)
                    .animation(.spring(response: 0.3, dampingFraction: 0.6), value: sessionManager.isPaused)
                }
                
                Button {
                    Task {
                        await sessionManager.stopSession()
                    }
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.title)
                        .foregroundStyle(.white)
                        .frame(width: 70, height: 70)
                        .background(
                            LinearGradient(
                                colors: [.red, .pink],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            in: Circle()
                        )
                        .shadow(color: .red.opacity(0.5), radius: 10, x: 0, y: 5)
                }
            }
            .transition(.scale.combined(with: .opacity))
            
            Spacer()
            
            // Animated status indicator
            HStack(spacing: 8) {
                if sessionManager.isActive && !sessionManager.isPaused {
                    PulsingCircle(color: .green)
                } else {
                    Circle()
                        .fill(.gray)
                        .frame(width: 12, height: 12)
                }
                
                Text(sessionManager.isActive && !sessionManager.isPaused ? "Focusing" : sessionManager.isPaused ? "Paused" : "Inactive")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .transition(.opacity)
        }
    }
    
    private var startSessionView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Animated timer icon
            Image(systemName: "timer")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .scaleEffect(iconScale)
                .onAppear {
                    withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                        iconScale = 1.1
                    }
                }
            
            Text("No Active Session")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
            
            Text("Start a focus session to begin tracking your deep work time")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            // Animated start button
            Button {
                showingModeSelection = true
            } label: {
                HStack {
                    Image(systemName: "play.circle.fill")
                        .font(.title2)
                    Text("Start Focus Session")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 16)
                )
                .shadow(color: .blue.opacity(0.3), radius: 15, x: 0, y: 8)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
            .scaleEffect(1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: UUID())
        }
        .transition(.opacity)
    }
    
    private func timeString(from timeInterval: TimeInterval) -> String {
        let hours = Int(timeInterval) / 3600
        let minutes = Int(timeInterval) / 60 % 60
        let seconds = Int(timeInterval) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

// Animated gradient background
struct AnimatedGradientBackground: View {
    let isActive: Bool
    @State private var gradientOffset: CGFloat = 0
    
    var body: some View {
        GeometryReader { geometry in
            LinearGradient(
                colors: [
                    .blue.opacity(0.15),
                    .purple.opacity(0.15),
                    .blue.opacity(0.1),
                    .purple.opacity(0.1)
                ],
                startPoint: UnitPoint(x: gradientOffset, y: 0),
                endPoint: UnitPoint(x: 1 - gradientOffset, y: 1)
            )
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear {
            if isActive {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: true)) {
                    gradientOffset = 1.0
                }
            }
        }
        .onChange(of: isActive) { _, newValue in
            if newValue {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: true)) {
                    gradientOffset = 1.0
                }
            } else {
                gradientOffset = 0
            }
        }
    }
}


#Preview {
    TimerView(
        sessionManager: FocusSessionManager(
            screenTimeManager: ScreenTimeManager(),
            scoreManager: ScoreManager()
        ),
        focusModeManager: FocusModeManager()
    )
}
