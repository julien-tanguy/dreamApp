//
//  DreamsApp.swift
//  Dreams
//
//  Created by julien tanguy on 30/04/2025.
//
import SwiftUI
import Firebase

@main
struct DreamsApp: App {
    // Declaration UserManager :
    @StateObject private var userManager = UserManager()
    //Configurer Firebase dans un init avant meme la premiere vue sinon,
    // tu bloques l’accès à tous les services Firebase
    init () {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                // Injection UserManager :
                .environmentObject(userManager)
            
        }
    }
}
