//
//  ScoreManager.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation
import Combine

@MainActor
class ScoreManager: ObservableObject {
    @Published var profile: UserProfile = UserProfile()
    @Published var sessions: [FocusSession] = []
    
    private let userDefaults = UserDefaults.standard
    private let profileKey = "userProfile"
    private let sessionsKey = "focusSessions"
    
    init() {
        loadProfile()
        loadSessions()
    }
    
    func loadProfile() {
        if let data = userDefaults.data(forKey: profileKey),
           let loadedProfile = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = loadedProfile
        }
    }
    
    func saveProfile() {
        if let data = try? JSONEncoder().encode(profile) {
            userDefaults.set(data, forKey: profileKey)
        }
    }
    
    func addSession(_ session: FocusSession) {
        // Check if session already exists (prevent duplicates)
        if sessions.contains(where: { $0.id == session.id }) {
            print("Session \(session.id) already exists, skipping duplicate save")
            return
        }
        
        // Add points
        profile.totalScore += session.pointsEarned
        
        // Update focus time
        profile.totalFocusTime += session.duration
        
        // Update streak
        updateStreak(for: session)
        
        // Save session
        saveSession(session)
        
        // Save profile
        saveProfile()
    }
    
    private func updateStreak(for session: FocusSession) {
        guard session.completed else {
            // Reset streak if session wasn't completed
            if profile.currentStreak > 0 {
                profile.currentStreak = 0
            }
            return
        }
        
        let calendar = Calendar.current
        let sessionDate = calendar.startOfDay(for: session.startTime)
        
        if let lastDate = profile.lastFocusDate {
            let lastFocusDay = calendar.startOfDay(for: lastDate)
            let daysSince = calendar.dateComponents([.day], from: lastFocusDay, to: sessionDate).day ?? 0
            
            if daysSince == 0 {
                // Same day, maintain streak
                return
            } else if daysSince == 1 {
                // Consecutive day, increment streak
                profile.currentStreak += 1
            } else {
                // Streak broken
                profile.currentStreak = 1
            }
        } else {
            // First session
            profile.currentStreak = 1
        }
        
        // Update longest streak
        if profile.currentStreak > profile.longestStreak {
            profile.longestStreak = profile.currentStreak
        }
        
        profile.lastFocusDate = sessionDate
    }
    
    func getAllSessions() -> [FocusSession] {
        return sessions
    }
    
    private func loadSessions() {
        guard let data = userDefaults.data(forKey: sessionsKey),
              let loadedSessions = try? JSONDecoder().decode([FocusSession].self, from: data) else {
            sessions = []
            return
        }
        // Remove any duplicates based on ID
        var uniqueSessions: [FocusSession] = []
        var seenIds: Set<UUID> = []
        
        for session in loadedSessions.sorted(by: { $0.startTime > $1.startTime }) {
            if !seenIds.contains(session.id) {
                uniqueSessions.append(session)
                seenIds.insert(session.id)
            }
        }
        
        sessions = uniqueSessions
    }
    
    private func saveSession(_ session: FocusSession) {
        // Add to in-memory array
        sessions.append(session)
        
        // Sort by start time (newest first)
        sessions.sort { $0.startTime > $1.startTime }
        
        // Keep only last 100 sessions
        if sessions.count > 100 {
            sessions = Array(sessions.prefix(100))
        }
        
        // Save to UserDefaults
        if let data = try? JSONEncoder().encode(sessions) {
            userDefaults.set(data, forKey: sessionsKey)
        }
    }
    
    func resetScore() {
        profile = UserProfile()
        sessions = []
        saveProfile()
        userDefaults.removeObject(forKey: sessionsKey)
    }
}
