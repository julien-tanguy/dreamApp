//
//  SettingsView.swift
//  Dreams
//
//  Created by julien tanguy on 22/07/2025.
//

import SwiftUI
import FirebaseAuth

struct SettingsView: View {
    @EnvironmentObject var userManager: UserManager
    
    @State var isUserLoggedOut: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Réglages")
                .font(.largeTitle)
                .padding()
                .bold()
            List {
                Section("Général") {
                    NavigationLink("Compte") {
                        DetailView(title: "Compte")
                    }
                    NavigationLink("Gestion des cookies") {
                        DetailView(title: "Gestion des cookies")
                    }
                    NavigationLink("Historique d'activité") {
                        DetailView(title: "Gérer vos informations")
                    }
                }
                Section("Mentions légales") {
                    NavigationLink("Conditions de service") {
                        DetailView(title: "Conditions de service")
                    }
                    NavigationLink("Politique de confidentialité") {
                        DetailView(title: "Politique de confidentialité")
                    }
                    NavigationLink("Gérer vos informations") {
                        DetailView(title: "Gérer vos informations")
                    }
                }
            }
            .listStyle(.insetGrouped) // Style réglages iOS
            .scrollDisabled(true)
            Button() {
                Task {
                    await userManager.signOut(isUserLoggedOut: $isUserLoggedOut)
                }
            }label: {
                Text("Deconnexion")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.vertical, 8)
                    .padding(.horizontal, 16)
                    .background(Color.red)
                    .cornerRadius(20)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding()
        }
        
        // Gérer la navigation conditionnelle
        .navigationDestination(isPresented: $isUserLoggedOut) {
            LoginView()  // La destination après une deconnexion réussie
        }
        
    }
    
}

// Page de détail d'exemple
struct DetailView: View {
    let title: String
    var body: some View {
        ScrollView {
            Text("Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas. Iaculis massa nisl malesuada lacinia integer nunc posuere. Ut hendrerit semper vel class aptent taciti sociosqu. Ad litora torquent per conubia nostra inceptos himenaeos.")
                .padding()
            Text("Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas. Iaculis massa nisl malesuada lacinia integer nunc posuere. Ut hendrerit semper vel class aptent taciti sociosqu. Ad litora torquent per conubia nostra inceptos himenaeos.")
                .padding()
             Text("Lorem ipsum dolor sit amet consectetur adipiscing elit. Quisque faucibus ex sapien vitae pellentesque sem placerat. In id cursus mi pretium tellus duis convallis. Tempus leo eu aenean sed diam urna tempor. Pulvinar vivamus fringilla lacus nec metus bibendum egestas. Iaculis massa nisl malesuada lacinia integer nunc posuere. Ut hendrerit semper vel class aptent taciti sociosqu. Ad litora torquent per conubia nostra inceptos himenaeos.")
                .padding()
                
        }
        .navigationTitle(title)
    }
}

#Preview {
    SettingsView()
}

