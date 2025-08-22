//
//  GradientText.swift
//  Dreams
//
//  Created by julien tanguy on 26/06/2025.
//

import SwiftUI

struct GradientText: View {
    var text: String
    var font: Font
    
    var body: some View {
        Text(text)
            .font(font)
            .bold()
            .foregroundColor(.clear) // rend le texte transparent
            .overlay(
                LinearGradient(
                    gradient: Gradient(colors: [Color.blue, Color.cyan]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .mask(
                Text(text)
                    .font(font)
                    .bold()
            )
            
    }
}
