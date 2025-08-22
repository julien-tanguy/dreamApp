//
//  ProfileView.swift
//  Dreams
//
//  Created by julien tanguy on 24/06/2025.
//
import SwiftUI
import FirebaseAuth

struct ProfileView: View {
    @EnvironmentObject var userManager: UserManager
    
    @State private var isShowingDrem = false
    @State private var isShowingSheet = false
    @State var isUserLoggedOut: Bool = false
    //@State var toggleCompleted: Bool
    
    var body: some View {
        ScrollView {
                VStack(alignment: .leading) {
                    HStack{
                        Text("\(userManager.userDream?.title ?? "Erreur lors du chargement du rêve")")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        // Prendre toute la largeur :
                            .frame(maxWidth: .infinity)
                    }
                    .padding(.vertical, 90) // ou la hauteur que tu veux pour la bannière
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.blue, Color.cyan]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    HStack{
                        if let url = URL(string: userManager.userInfos?.profilePicture ?? "") {
                            AsyncImage(url: url) { phase in
                                switch phase {
                                case .success(let image):
                                    image
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                                case .failure(_):
                                    Image(systemName: "person.crop.circle.fill")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                                case .empty:
                                    Image(systemName: "person.crop.circle.fill")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                                @unknown default:
                                    Image(systemName: "person.crop.circle.fill")
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 80, height: 80)
                                        .clipShape(Circle())
                                        .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                                }
                            }
                        }
                        GradientText(text: "\(userManager.userInfos?.name ?? "inconnu")", font: .title)
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity, alignment: .center)
                    Text("\(userManager.userInfos?.bio ?? "inconnu")")
                        .font(.subheadline)
                        .padding()
                    // Prendre toute la largeur :
                        .frame(maxWidth: .infinity)
                    .frame(maxWidth: .infinity, alignment: .center)
                    VStack {
                        Button(action: {
                            isShowingDrem = true
                        }) {
                            Text("Mon Dream >")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                        }
                        Button(action: {
                            isShowingSheet = true
                        }) {
                            Text("Ajouter une étape >")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    GradientText(text: "Mes étapes :", font: .headline)
                        .padding()
                    // id: \.id = Utilise la propriété id de chaque objet comme identifiant unique
                    ForEach(userManager.userSteps, id: \.id){ step in
                        HStack {
                            Button(action: {
                                //toggleCompleted = step.isCompleted
                                userManager.toggleIsCompleted(step: step)
                                //toggleCompleted.toggle()
                            }) {
                                Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(step.isCompleted ? .green : .gray)
                                    .font(.title2)
                            }
                            VStack(alignment: .leading, spacing: 4) {
                                Text(step.title)
                                    .font(.headline)
                                Text(step.description)
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Divider()
                            }
                        }
                        .padding()
                    }
                    GradientText(text: "Mes posts :", font: .headline)
                        .padding()
                    ForEach(userManager.userPosts) { post in
                        VStack(alignment: .leading, spacing: 6) {
                                    Text(post.content)
                                        .font(.body)
                                        .foregroundColor(.white)
                                        .padding(10)
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [Color.blue, Color.cyan]),
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 16))

                                    Text(post.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .padding(.leading, 6)
                                }
                                .padding(.horizontal)
                    }
                }
                .navigationBarBackButtonHidden(true)
        }
        .ignoresSafeArea()
        Spacer()
        .sheet(isPresented: $isShowingSheet, onDismiss: {
            userManager.loadUserDream()
        }) {
            SendNewStepView()
        }
        .sheet(isPresented: $isShowingDrem, onDismiss: {
            userManager.loadUserDream()
        }) {
            ShowDreamView()
        }
        .onAppear {
            userManager.fetchUserPosts(userId: userManager.userInfos?.id ?? "0")
            userManager.loadUserDream()
        }
        // Gérer la navigation conditionnelle
        .navigationDestination(isPresented: $isUserLoggedOut) {
            LoginView()  // La destination après une deconnexion réussie
        }
    }
    
}

#Preview {
    ProfileView()
}
