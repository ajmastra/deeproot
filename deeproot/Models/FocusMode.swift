//
//  FocusMode.swift
//  deeproot
//
//  Created by AJ Mastrangelo on 1/12/26.
//

import Foundation
import FamilyControls

struct FocusMode: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var token: Data? // Encoded FamilyActivitySelection token data
    var isCustom: Bool
    var isWhitelist: Bool // true = whitelist (allow only), false = blacklist (block only)
    
    init(id: UUID = UUID(), name: String, token: Data? = nil, isCustom: Bool, isWhitelist: Bool = false) {
        self.id = id
        self.name = name
        self.token = token
        self.isCustom = isCustom
        self.isWhitelist = isWhitelist
    }
    
    // Hashable conformance (excluding token for hashing)
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
        hasher.combine(name)
        hasher.combine(isCustom)
        hasher.combine(isWhitelist)
    }
    
    // Equatable conformance (excluding token for equality)
    static func == (lhs: FocusMode, rhs: FocusMode) -> Bool {
        lhs.id == rhs.id &&
        lhs.name == rhs.name &&
        lhs.isCustom == rhs.isCustom &&
        lhs.isWhitelist == rhs.isWhitelist
    }
    
    // Pre-made modes
    static let deepWork = FocusMode(
        name: "Deep Work",
        isCustom: false,
        isWhitelist: false
    )
    
    static let study = FocusMode(
        name: "Study",
        isCustom: false,
        isWhitelist: true
    )
    
    static let digitalDetox = FocusMode(
        name: "Digital Detox",
        isCustom: false,
        isWhitelist: true
    )
    
    static var defaultModes: [FocusMode] {
        [.deepWork, .study, .digitalDetox]
    }
}

// Token is stored as Data, which is already Codable
