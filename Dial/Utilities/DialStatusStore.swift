//
//  DialStatusStore.swift
//  Dial
//

import Foundation

struct DialStatusSnapshot: Codable, Equatable {
    var isConnected: Bool
    var serialNumber: String?
    var batteryPercent: Int?
    var updatedAt: Date
    
    static let empty = DialStatusSnapshot(
        isConnected: false,
        serialNumber: nil,
        batteryPercent: nil,
        updatedAt: .distantPast
    )
}

enum DialStatusStore {
    static let appGroupID = "group.studio.nnn.Dial"
    static let widgetKind = "DialStatusWidget"
    
    private static let snapshotKey = "dialStatusSnapshot"
    
    static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }
    
    static func load() -> DialStatusSnapshot {
        guard
            let data = defaults.data(forKey: snapshotKey),
            let snapshot = try? JSONDecoder().decode(DialStatusSnapshot.self, from: data)
        else {
            return .empty
        }
        
        return snapshot
    }
    
    static func save(_ snapshot: DialStatusSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: snapshotKey)
    }
}
