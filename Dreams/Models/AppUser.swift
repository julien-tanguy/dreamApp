//
//  AppUser.swift
//  Dreams
//
//  Created by julien tanguy on 15/05/2025.
//

import SwiftUI

// Codable permet de faire la conversion entre Swift et les données Firebase, mais il ne fait pas les lectures/écritures lui-même.
struct AppUser: Identifiable, Codable {
    
    var id: String
    var name: String
    var email: String
    var bio: String?
    var profilePicture: String?
    var dreamsCount: Int
    var createdAt: Date

    // Init :
    init(id: String,
         name: String,
         email: String,
         bio: String? = nil,
         profilePicture: String? = nil,
         dreamsCount: Int,
         createdAt: Date,) {
        self.id = id
        self.name = name
        self.email = email
        self.bio = bio
        self.profilePicture = profilePicture
        self.dreamsCount = dreamsCount
        self.createdAt = createdAt
    }
    
}
