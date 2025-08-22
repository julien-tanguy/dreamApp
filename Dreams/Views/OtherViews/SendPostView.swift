//
//  SendPostView.swift
//  Dreams
//
//  Created by julien tanguy on 21/07/2025.
//

import SwiftUI

struct SendPostView: View {
    @EnvironmentObject var userManager: UserManager

    @State private var content: String = ""
    @State private var errorMessage: String?
    @State private var isLoading = false
    @Environment(\.dismiss) var dismiss // pour quitter la vue après envoi

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            GradientText(text: "Exprime-toi 💬", font: .title)
                .frame(maxWidth: .infinity, alignment: .center)

            TextEditor(text: $content)
                .frame(height: 150)
                    .padding(4) // pour éviter que le texte colle aux bords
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

            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }

            Button {
                Task {
                        let success = await userManager.addPost(
                            content: content,
                            errorMessage: $errorMessage,
                            isLoading: $isLoading
                        )
                        if success {
                            dismiss()
                        }
                    }
            } label: {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Publier")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .background(
                            LinearGradient(
                                gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(20)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding()
        // Fermer le clavier quand l'utilisateur tape en dehors des champs
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}
