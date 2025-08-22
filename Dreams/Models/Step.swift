//
//  Step.swift
//  Dreams
//
//  Created by julien tanguy on 15/05/2025.
//

import SwiftUI

struct Step: Identifiable, Codable {
    
    var id: String
    var dreamId: String 
    var title: String
    var description: String
    var startDate: Date
    var dateLine: Date
    var isCompleted: Bool
    
    init(id: String,
         dreamId: String,
         title: String,
         description: String,
         startDate: Date,
         dateLine: Date,
         isCompleted: Bool)
    {
        self.id = id
        self.dreamId = dreamId
        self.title = title
        self.description = description
        self.startDate = startDate
        self.dateLine = dateLine
        self.isCompleted = isCompleted
    }
}
