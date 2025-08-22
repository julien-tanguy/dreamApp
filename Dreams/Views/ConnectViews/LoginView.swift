//
//  LoginView.swift
//  Dreams
//
//  Created by julien tanguy on 05/05/2025.
//

import SwiftUI
import FirebaseAuth

struct LoginView: View {
    @EnvironmentObject var userManager: UserManager
    
    @State var email: String = ""
    @State var password: String = ""
    @State var errorMessage: String?
    @State var isLoading: Bool = false
    
    var body: some View {
        NavigationStack {
            if isLoading {
                VStack {
                    Spacer()
                    ProgressView("Connection en cours...")
                        .progressViewStyle(CircularProgressViewStyle())
                    Spacer()
                }
            } else {
                VStack(alignment: .leading) {
                    
                    Text("Se connecter")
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
                    // Gerer les erreurs :
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    Button() {
                        Task{
                            await userManager.login(email: email,
                                                    password: password,
                                                    errorMessage: $errorMessage,
                                                    isLoading: $isLoading)
                        }
                        
                    }label : {
                        Text("Se connecter!")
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
                    NavigationLink(destination:SignUpView()) {
                        Text("Pas encore de compte? Rejoignez-nous")
                    }
                }
                .padding()
                // Fermer le clavier quand l'utilisateur tape en dehors des champs
                .onTapGesture {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }
    
}

#Preview {
    LoginView()
}
