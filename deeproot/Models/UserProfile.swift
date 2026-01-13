//
//  UserProfile.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation

struct UserProfile: Codable {
    var totalScore: Int
    var currentStreak: Int
    var longestStreak: Int
    var totalFocusTime: TimeInterval // in seconds
    var lastFocusDate: Date?
    
    init(totalScore: Int = 0, currentStreak: Int = 0, longestStreak: Int = 0, totalFocusTime: TimeInterval = 0, lastFocusDate: Date? = nil) {
        self.totalScore = totalScore
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.totalFocusTime = totalFocusTime
        self.lastFocusDate = lastFocusDate
    }
}
