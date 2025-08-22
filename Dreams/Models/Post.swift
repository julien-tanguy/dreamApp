//
//  Post.swift
//  Dreams
//
//  Created by julien tanguy on 21/07/2025.
//


import SwiftUI

struct Post: Identifiable, Codable {
    
    var id: String
    var userId: String
    var content: String
    var date: Date
    
    init(id: String,
         userId: String,
         content: String,
         date: Date)
    {
        self.id = id
        self.userId = userId
        self.content = content
        self.date = date
    }
    
}
