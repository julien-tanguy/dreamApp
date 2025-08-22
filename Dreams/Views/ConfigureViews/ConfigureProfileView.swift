//
//  ConfigureProfileView.swift
//  Dreams
//
//  Created by julien tanguy on 20/05/2025.
//

import SwiftUI
import FirebaseAuth

struct ConfigureProfileView: View {
    
    @EnvironmentObject var userManager: UserManager
    
    @State private var name: String = ""
    @State private var bio: String = ""
    @State private var selectedImage: UIImage? = nil
    @State private var isImagePickerPresented = false
    @State var errorMessage: String?
    @State var isLoading: Bool = false
    @State var shouldNavigateToDream = false
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text("À propos de vous")
                    .font(.largeTitle)
                    .bold()
                Spacer()
            }
            .padding()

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
                    TextField("Nom d'utilisateur", text: $name)
                        .textFieldStyle(.roundedBorder)

                    TextField("Bio (facultatif)", text: $bio)
                        .textFieldStyle(.roundedBorder)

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
                    // Navigation vers ConfigureDreamView si tout est ok :
                    NavigationLink(
                        destination: ConfigureDreamView(),
                        isActive: $shouldNavigateToDream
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
    
    func handleContinue() async {
        do {
            guard let image = selectedImage else{
                errorMessage = "Veuillez sélectionner une image"
                return
            }
            let url = try await userManager.uploadPicture(image: image, folderPicture: "profile_pictures" )
            
            await userManager.configureProfile(name: name, bio: bio, profilePicture: url.absoluteString, errorMessage: $errorMessage, isLoading: $isLoading)
        } catch {
            errorMessage = "Erreur lors de l'upload de l'image : \(error.localizedDescription)"
        }
        
        // Passer shouldNavigateToDream a true si il n'y a aps d'erreur pour declencher la navigation
        if errorMessage == nil {
            shouldNavigateToDream = true
            // Réinitialiser les champs pour une question de sécurité et de performance
            name = ""
            bio = ""
            selectedImage = nil
        }
    }
}

#Preview {
    ConfigureProfileView()
}

