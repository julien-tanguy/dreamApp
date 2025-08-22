//
//  ConfigureDreamView.swift
//  Dreams
//
//  Created by julien tanguy on 27/05/2025.
//

import SwiftUI
import FirebaseAuth

struct ConfigureDreamView: View {
    
    @EnvironmentObject var userManager: UserManager
    
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var selectedImage: UIImage? = nil
    @State private var isImagePickerPresented = false
    @State private var dateLine: Date = Date()
    @State var errorMessage: String?
    @State var isLoading: Bool = false
    @State var shouldNavigateToStep: Bool = false
    @State var dreamIdForStep: String = ""
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading) {
                HStack {
                    Text("Votre Dream")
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
                        // Photo de profil
                        Button(action: {
                            isImagePickerPresented.toggle()
                        }) {
                            if let image = selectedImage {
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(Circle())
                                    .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            } else {
                                Circle()
                                    .fill(Color.gray.opacity(0.3))
                                    .frame(width: 100, height: 100)
                                    .overlay(Text("Photo").foregroundColor(.blue))
                            }
                        }
                        
                        // Champs texte
                        TextField("Titre de votre Dream", text: $title)
                            .textFieldStyle(.roundedBorder)
                        TextField("Description", text: $content)
                            .textFieldStyle(.roundedBorder)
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
                        NavigationLink(
                            destination: ConfigureStepView(dreamId : dreamIdForStep),
                            isActive: $shouldNavigateToStep
                        ) {
                            EmptyView()
                        }
                        .hidden()
                    }
                    .padding()
                }
            }
            // sheet = modificateur SwiftUI qui permet d’afficher une vue en plein écran (modal) qui glisse par-dessus l'écran principal.
            .sheet(isPresented: $isImagePickerPresented) {
                ImagePicker(image: $selectedImage)
            }
        }
    }
    
    func handleContinue() async {
        do {
            guard let image = selectedImage else{
                errorMessage = "Veuillez sélectionner une image"
                return
            }
            let url = try await userManager.uploadPicture(image: image, folderPicture: "dream_pictures")
            
            // createDreamId = valeur de retour de la fonction configureDream
            let createdDreamId : String? = await userManager.configureDream(title: title, content: content, dreamPicture: url.absoluteString, dateLine: dateLine, errorMessage: $errorMessage, isLoading: $isLoading)
                // Passer shouldNavigateToDream a true si il n'y a pas d'erreur pour declencher la navigation
                if let id = createdDreamId, errorMessage == nil {
                    dreamIdForStep = id
                    shouldNavigateToStep = true
                    // Réinitialiser les champs pour une question de sécurité et de performance
                    title = ""
                    content = ""
                    selectedImage = nil
                }
        } catch {
            errorMessage = "Erreur lors de l'upload de l'image : \(error.localizedDescription)"
        }
        
        
    }
}

#Preview {
    ConfigureDreamView()
}
