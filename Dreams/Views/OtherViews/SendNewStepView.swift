//
//  SendNewStep.swift
//  Dreams
//
//  Created by julien tanguy on 14/08/2025.
//

import SwiftUI

struct SendNewStepView: View {
    @EnvironmentObject var userManager: UserManager
    
    var dreamId: String {
        userManager.userDream?.id ?? "0"
    }
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var startDate: Date = Date()
    @State private var dateLine: Date = Date()
    @State var errorMessage: String?
    @State var isLoading: Bool = false
    @Environment(\.dismiss) var dismiss // pour quitter la vue après envoi

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            GradientText(text: "Nouvelle étapes 💪", font: .title)
                .frame(maxWidth: .infinity, alignment: .center)
            
            TextField("Titre de votre étape", text: $title)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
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
            TextField("Description", text: $description)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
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
            DatePicker("Date de départ", selection: $startDate, in: Date()..., displayedComponents: [.date])
                .datePickerStyle(.compact)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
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
            DatePicker("Date limite", selection: $dateLine, in: Date()..., displayedComponents: [.date])
                .datePickerStyle(.compact)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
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
                    isLoading = true
                    await handleContinue()
                    isLoading = false
                }
            } label: {
                if isLoading {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("Ajouter")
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
            .disabled(isLoading)
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding()
        // Fermer le clavier quand l'utilisateur tape en dehors des champs
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
    
    func handleContinue() async {
        if startDate > dateLine {
            errorMessage = "La date de début ne peut pas être postérieure à la date limite."
            return
        }
        guard !title.isEmpty else {
            errorMessage = "Veuillez entrer un titre."
            return
        }
        guard !description.isEmpty else {
            errorMessage = "Veuillez entrer une description."
            return
        }
        
        // Purger les éventuelle ancienne erreur
        errorMessage = nil
        
        await userManager.configureStep(
            title: title,
            dreamId: dreamId,
            description: description,
            startDate: startDate,
            dateLine: dateLine,
            errorMessage: $errorMessage,
            isLoading: $isLoading
        )
        
        if errorMessage == nil {
            // Revenir a la page précedente
            dismiss()
            // Réinitialisation des champs
            title = ""
            description = ""
            startDate = Date()
            dateLine = Date()
        }
    }
}

