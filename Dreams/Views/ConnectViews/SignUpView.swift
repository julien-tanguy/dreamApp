//
//  SignUpView.swift
//  Dreams
//
//  Created by julien tanguy on 05/05/2025.
//

import SwiftUI
import FirebaseAuth

struct SignUpView: View {
    
    @EnvironmentObject var userManager: UserManager
    
    @State var email: String = ""
    @State var password: String = ""
    @State var repeatedPassword: String = ""
    @State var errorMessage: String?
    @State var isUserLoggedIn: Bool = false
    @State var isLoading: Bool = false
    
    var body: some View {
        NavigationStack {
            if isLoading {
                VStack {
                    Spacer()
                    ProgressView("Création du compte...")
                        .progressViewStyle(CircularProgressViewStyle())
                    Spacer()
                }
            } else {
                VStack(alignment: .leading) {
                    
                    Text("S'inscrire!")
                        .font(.largeTitle)
                        .padding()
                        .bold()
                    TextField("email", text: $email)
                        .padding()
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .keyboardType(.emailAddress)
                    SecureField("Mot de passe", text: $password)
                        .padding()
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    SecureField("Répéter mot de passe", text: $repeatedPassword)
                        .padding()
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    // Gerer les erreurs :
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    Button() {
                        //Task en Swift est un mécanisme pour lancer une opération asynchrone dans un environnement qui ne l’est pas
                       
                             userManager.signUp(
                                email: email,
                                password: password,
                                repeatedPassword: repeatedPassword,
                                errorMessage: $errorMessage,
                                isLoading: $isLoading,
                                isUserLoggedIn: $isUserLoggedIn)
                        
                    }label: {
                        Text("Nous rejoindre!")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding()
                    // Desactive le bouton quand isLoading est true
                    .disabled(isLoading)
                    // Ajoute le bouton return sur le clavier :
                    .submitLabel(.done)
                    NavigationLink(destination: LoginView()) {
                        Text("Déja un compte? Connectez-vous")
                    }
                }
                .padding()
                // Fermer le clavier quand l'utilisateur tape en dehors des champs
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                
                // Gérer la navigation conditionnelle
                NavigationLink(destination: ConfigureProfileView(), isActive: $isUserLoggedIn) {
                    EmptyView()
                }.hidden()
                
            }
        }
    }
}

#Preview {
    SignUpView()
}
