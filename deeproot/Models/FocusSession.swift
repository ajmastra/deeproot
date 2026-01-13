//
//  FocusSession.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation

struct FocusSession: Identifiable, Codable {
    let id: UUID
    var startTime: Date
    var endTime: Date?
    var modeId: UUID
    var pointsEarned: Int
    var completed: Bool
    var duration: TimeInterval {
        let end = endTime ?? Date()
        return end.timeIntervalSince(startTime)
    }
    
    init(id: UUID = UUID(), startTime: Date, endTime: Date? = nil, modeId: UUID, pointsEarned: Int = 0, completed: Bool = false) {
        self.id = id
        self.startTime = startTime
        self.endTime = endTime
        self.modeId = modeId
        self.pointsEarned = pointsEarned
        self.completed = completed
    }
}
