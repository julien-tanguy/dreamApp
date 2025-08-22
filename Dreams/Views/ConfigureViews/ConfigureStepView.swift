//
//  ConfigureStepView.swift
//  Dreams
//
//  Created by julien tanguy on 02/06/2025.
//

import SwiftUI
import FirebaseAuth

struct ConfigureStepView: View {
    // pour l'id du dream pour le ratacher au step
    var dreamId: String

    @EnvironmentObject var userManager: UserManager
    
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var startDate: Date = Date()
    @State private var dateLine: Date = Date()
    @State var errorMessage: String?
    @State var isLoading: Bool = false
    @State var shouldNavigateToHome: Bool = false
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                HStack {
                    Text("Une dernière étape : entrez une étape (vous pourrez en ajouter d'autres plus tard)")
                        .font(.largeTitle)
                        .bold()
                    Spacer()
                }
                .padding()
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
                ScrollView {
                    VStack(spacing: 20) {
                        // Champs texte
                        TextField("Titre de votre étape", text: $title)
                            .textFieldStyle(.roundedBorder)
                        TextField("Description", text: $description)
                            .textFieldStyle(.roundedBorder)
                        DatePicker("Date de départ", selection: $startDate, in: Date()..., displayedComponents: [.date])
                            .datePickerStyle(.compact)
                        DatePicker("Date limite", selection: $dateLine, in: Date()..., displayedComponents: [.date])
                            .datePickerStyle(.compact)
                        // Bouton suivant
                        if isLoading {
                            ProgressView("Chargement...")
                                .frame(maxWidth: .infinity)
                                .padding()
                        } else {
                            Button("Enregistrer et continuer") {
                                Task {
                                    isLoading = true
                                    await handleContinue()
                                    isLoading = false
                                }
                            }
                            .disabled(isLoading)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        // Navigation vers ConfigureStepView si tout est ok :
//                        NavigationLink(
//                            destination: HomeView(),
//                            isActive: $shouldNavigateToHome
//                        ) {
//                            EmptyView()
//                        }
//                        .hidden()
                    }
                    .padding()
                }
            }
        }
    }
    
    func handleContinue() async {
        if startDate > dateLine {
            errorMessage = "La date de début ne peut pas être postérieure à la date limite."
            return
        }
        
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
//            DispatchQueue.main.async {
//                shouldNavigateToHome = true
//            }
//            Task{
//                userManager.loadInfosUserProfile()
//            }
            
            // Réinitialisation des champs
            title = ""
            description = ""
            startDate = Date()
            dateLine = Date()
        }
    }
}

#Preview {
    ConfigureStepView(dreamId: "valeur de test")
        .environmentObject(UserManager())
}
