//
//  Follow.swift
//  Dreams
//
//  Created by julien tanguy on 20/05/2025.
//

import SwiftUI

struct Follow: Identifiable, Codable {
    var id: String
    var followerId: String   // Celui qui suit
    var followingId: String  // Celui qui est suivi
    
    init(id: String, followerId: String, followingId: String) {
        self.id = id
        self.followerId = followerId
        self.followingId = followingId
    }
}
