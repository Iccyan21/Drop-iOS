//
//  DropModel.swift
//  Drop
//
//  Created by 水原樹 on 2025/07/27.
//

import SwiftUI
import MapKit


struct Drop: Identifiable {
    let id: String
    let icon: String
    let content: String
    let coordinate: CLLocationCoordinate2D
    var reactions: [String: Int]
    let timestamp: Date
    
    init(icon: String, content: String, latitude: Double, longitude: Double, reactions: [String: Int] = [:]) {
        self.id = UUID().uuidString
        self.icon = icon
        self.content = content
        self.coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        self.timestamp = Date()
        self.reactions = reactions
    }
    
    var dictionary: [String: Any] {
        return [
            "id": id,
            "icon": icon,
            "content": content,
            "lat": coordinate.latitude,
            "lng": coordinate.longitude,
            "timestamp": timestamp.timeIntervalSince1970,
            "reactions": reactions
        ]
    }
}

extension Drop {
    func addReaction(emoji: String)  -> Drop {
        var newReactions = self.reactions
        newReactions[emoji, default: 0] += 1
        
        return Drop(
            icon: self.icon,
            content: self.content,
            latitude: self.coordinate.latitude,
            longitude: self.coordinate.longitude,
            reactions: newReactions
        )
    }
    
    func removeReaction(emoji: String) -> Drop {
        var newReactions = self.reactions
        if let count = newReactions[emoji], count > 1 {
            newReactions[emoji] = count - 1
        } else {
            newReactions.removeValue(forKey: emoji)
        }
        
        return Drop(
            icon: self.icon,
            content: self.content,
            latitude: self.coordinate.latitude,
            longitude: self.coordinate.longitude,
            reactions: newReactions
        )
    }
}
