//
//  PostView.swift
//  Dreams
//
//  Created by julien tanguy on 22/07/2025.
//

import SwiftUI

struct PostView: View {
    @State private var isShowingSheet = false

    var body: some View {
        ZStack {
            // IMAGE DE FOND
            Image("postBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .blur(radius: 2)
                .overlay(Color.black.opacity(0.3)) // assombrir un peu

            VStack(spacing: 24) {
                Text("Où en es-tu dans ton rêve ?")
                    .padding()
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)

                Text("Partage une avancée, un blocage ou une victoire. Ce que tu veux ✨")
                    .padding()
                    .font(.title3)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.9))

                Button {
                    isShowingSheet = true
                } label: {
                    Text("Exprimer mes progrès")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 24)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(25)
                }
            }
            .padding()
        }
        .sheet(isPresented: $isShowingSheet) {
            SendPostView()
        }
    }
}
