//
//  ContentView.swift
//  Dreams
//
//  Created by julien tanguy on 30/04/2025.
//

import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @EnvironmentObject var userManager: UserManager

    var body: some View {
        NavigationStack {
            if userManager.userIsConnected {
                TabView {
                    NavigationStack {
                        HomeView()
                    }
                    .tabItem {
                        Image(systemName: "square.grid.2x2.fill")
                        Text("home")
                    }

                    NavigationStack {
                        PersonView()
                    }
                    .tabItem {
                        Image(systemName: "person.3.sequence.fill")
                        Text("person")
                    }
                    NavigationStack {
                        PostView()
                    }
                    .tabItem {
                        Image(systemName: "plus.message.fill")
                        Text("post")
                    }
                    NavigationStack {
                        ProfileView()
                    }
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("profile")
                    }

                    NavigationStack {
                        SettingsView()
                    }
                    .tabItem {
                        Image(systemName: "gear")
                        Text("Réglages")
                    }
                }
            }else {
                LoginView()
            }
        }
        // .onAppear {} est un modificateur SwiftUI qui permet d’exécuter un bloc de code lorsqu’une vue apparaît à l’écran
        .onAppear {
            userManager.checkUserIsConnected()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(UserManager())
}
