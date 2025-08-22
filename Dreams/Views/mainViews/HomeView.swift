//
//  HomView.swift
//  Dreams
//
//  Created by julien tanguy on 05/05/2025.
//

import SwiftUI
import FirebaseAuth

struct HomeView: View {
    @EnvironmentObject var userManager: UserManager
    
    @State var isUserLoggedOut: Bool = false
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Bonjour \(userManager.userInfos?.name ?? "Inconnu")")
                .font(.title)
                .padding()
                .bold()
            ScrollView {
                
                    VStack(spacing: 20) {
                        ForEach(userManager.allPosts) { post in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text("Nouveau message :") // Remplace par le nom si tu le veux plus tard
                                            .font(.subheadline)
                                            .bold()
                                        Text(post.date.formatted(date: .abbreviated, time: .shortened))
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    Spacer()
                                }
                                .padding()
                                HStack(alignment: .top) {
                                    Text(post.content)
                                        .font(.title3)
                                        .foregroundColor(.white)
                                        .padding()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(minHeight: 120) // Hauteur minimale
                                .background(
                                    LinearGradient(
                                        colors: [Color.blue.opacity(0.7), Color.cyan.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                HStack(spacing: 20) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "heart")
                                        Text("0")
                                            .font(.caption)
                                    }
                                    HStack(spacing: 4) {
                                        Image(systemName: "bubble.right")
                                        Text("0")
                                            .font(.caption)
                                    }
                                    Spacer()
                                }
                                .padding()
                            }
                            .background(Color.white)
                            .cornerRadius(20)
                            .shadow(color: Color.black.opacity(0.15), radius: 5, x: 0, y: 3)
                            .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                }
                .navigationTitle("Home")
            
        }
        Spacer()
        .onAppear {
            userManager.fetchUserPosts(userId: userManager.userInfos?.id ?? "0")
            userManager.fetchFollowsPosts() 
        }
    }
}


#Preview {
    HomeView()
}
