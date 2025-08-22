//
//  PersonView.swift
//  Dreams
//
//  Created by julien tanguy on 15/07/2025.
//
import SwiftUI

struct PersonView: View {
    @EnvironmentObject var userManager: UserManager

    var body: some View {
        NavigationStack {
            List(userManager.allUsers) { user in
                NavigationLink(destination: PersonProfileView(user: user)) {
                    PersonPresentation(user: user)
                }
                .listRowBackground(Color(.systemGroupedBackground)) // fond custom pour chaque ligne
                .listRowSeparator(.hidden) // supprime le séparateur
            }
           .listStyle(.plain) // empêche les sections groupées de changer le fond
           .scrollContentBackground(.hidden) // empêche le fond gris automatique de la liste
           .background(Color(.systemGroupedBackground))
            // .onAppear {} est un modificateur SwiftUI qui permet d’exécuter un bloc de code lorsqu’une vue apparaît à l’écran
            .onAppear {
                userManager.fetchAllUsers()
            }
        }
    }
}

#Preview {
    PersonView()
}
