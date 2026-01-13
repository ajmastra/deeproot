//
//  FocusSessionManager.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation
import Combine

@MainActor
class FocusSessionManager: ObservableObject {
    @Published var isActive: Bool = false
    @Published var isPaused: Bool = false
    @Published var elapsedTime: TimeInterval = 0
    @Published var currentPoints: Int = 0
    @Published var currentMode: FocusMode?
    
    private var startTime: Date?
    private var pausedTime: TimeInterval = 0
    private var pauseStartTime: Date?
    private var timer: Timer?
    private let pointsPerMinute = 10
    
    private let screenTimeManager: ScreenTimeManager
    private let scoreManager: ScoreManager
    
    init(screenTimeManager: ScreenTimeManager, scoreManager: ScoreManager) {
        self.screenTimeManager = screenTimeManager
        self.scoreManager = scoreManager
    }
    
    func startSession(mode: FocusMode) async {
        guard !isActive else { return }
        
        // Ensure mode has token loaded if needed
        let modeWithToken = mode
        
        currentMode = modeWithToken
        startTime = Date()
        isActive = true
        isPaused = false
        elapsedTime = 0
        currentPoints = 0
        pausedTime = 0
        
        // Enable app blocking
        await screenTimeManager.enableBlocking(for: modeWithToken)
        
        // Start timer
        startTimer()
    }
    
    func pauseSession() {
        guard isActive, !isPaused else { return }
        
        isPaused = true
        pauseStartTime = Date()
        timer?.invalidate()
        timer = nil
    }
    
    func resumeSession() {
        guard isActive, isPaused else { return }
        
        // Add the paused duration to pausedTime
        if let pauseStart = pauseStartTime {
            pausedTime += Date().timeIntervalSince(pauseStart)
            pauseStartTime = nil
        }
        
        isPaused = false
        startTimer()
    }
    
    func stopSession() async {
        guard isActive else { return }
        
        timer?.invalidate()
        timer = nil
        
        let completed = !isPaused && elapsedTime > 60 // At least 1 minute to count as completed
        
        // Calculate final points
        let minutes = Int(elapsedTime / 60)
        let finalPoints = minutes * pointsPerMinute
        
        // Bonus for completing session
        let bonusPoints = completed ? 20 : 0
        let totalPoints = finalPoints + bonusPoints
        
        // Save session
        if let startTime = startTime, let modeId = currentMode?.id {
            let session = FocusSession(
                startTime: startTime,
                endTime: Date(),
                modeId: modeId,
                pointsEarned: totalPoints,
                completed: completed
            )
            
            scoreManager.addSession(session)
        }
        
        // Disable app blocking
        await screenTimeManager.disableBlocking()
        
        // Reset state
        isActive = false
        isPaused = false
        elapsedTime = 0
        currentPoints = 0
        currentMode = nil
        startTime = nil
        pausedTime = 0
    }
    
    private func startTimer() {
        // Use RunLoop to ensure timer works properly
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let strongSelf = self else { return }
            
            // Access MainActor-isolated properties on MainActor
            Task { @MainActor [strongSelf] in
                guard let startTime = strongSelf.startTime else { return }
                
                if !strongSelf.isPaused {
                    let totalElapsed = Date().timeIntervalSince(startTime) - strongSelf.pausedTime
                    strongSelf.elapsedTime = totalElapsed
                    
                    // Update points (10 points per minute)
                    let minutes = Int(totalElapsed / 60)
                    strongSelf.currentPoints = minutes * strongSelf.pointsPerMinute
                }
            }
        }
        // Add timer to common run loop modes so it continues when scrolling
        RunLoop.current.add(timer!, forMode: .common)
    }
    
    deinit {
        timer?.invalidate()
    }
}
