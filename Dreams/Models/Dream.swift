//
//  Dream.swift
//  Dreams
//
//  Created by julien tanguy on 15/05/2025.
//

import SwiftUI

struct Dream: Identifiable, Codable {
    
    var id: String
    var userId: String
    var title: String
    var content: String
    var startDate: Date
    var dateLine: Date
    var picture: String
    var isActive: Bool
    
    init(id: String,
         userId: String,
         title: String,
         content: String,
         startDate: Date,
         dateLine: Date,
         picture: String,
         isActive: Bool)
    {
        self.id = id
        self.userId = userId
        self.title = title
        self.content = content
        self.startDate = startDate
        self.dateLine = dateLine
        self.picture = picture
        self.isActive = isActive
    }
    
    
}
