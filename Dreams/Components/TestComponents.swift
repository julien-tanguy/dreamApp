//
//  TestComponents.swift
//  Dreams
//
//  Created by julien tanguy on 26/06/2025.
//

import SwiftUI

struct TestComponents: View {
    

//    var id: String
//    var dreamId: String
//    var title: String
//    var description: String
//    var startDate: Date
//    var dateLine: Date
//    var isCompleted: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack{
                    Text("titre du step")
                    .foregroundColor(.white)
                    .font(.title)
                    .fontWeight(.semibold)
                    .padding(4)
            }
            HStack{
                    Text("Erreur lors du chargement du rêve")
                    .foregroundColor(.white)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .padding(4)
            }
            HStack{
                Text("debut : 11 Jul 2025")
                    .font(.subheadline)
                    .padding(4)
                    .foregroundColor(.white)
                Spacer()
                Text("fin :11 Jul 2025")
                    .font(.subheadline)
                    .padding(4)
                    .foregroundColor(.white)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .fontWeight(.semibold)
        .foregroundColor(.white)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue, Color.cyan]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.blue, Color.cyan]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 2
                )
        )
        .cornerRadius(12)
        .padding()
    }
}

#Preview {
    TestComponents()
}

