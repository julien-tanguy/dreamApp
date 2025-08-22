//
//  PersonProfileView.swift
//  Dreams
//
//  Created by julien tanguy on 15/07/2025.
//

import SwiftUI
import FirebaseAuth

struct PersonProfileView: View {
    @EnvironmentObject var userManager: UserManager
    @State var isFollowing : Bool = false
    var user: AppUser
    
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading) {
                HStack{
                    if let url = URL(string: user.profilePicture ?? "") {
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
                    GradientText(text: "\(user.name)", font: .title)
                }
                .padding(.vertical, 20)
                .frame(maxWidth: .infinity, alignment: .center)
                Text("\(user.bio ?? "inconnu")")
                    .font(.subheadline)
                    .padding()
                // Prendre toute la largeur :
                    .frame(maxWidth: .infinity)
                HStack{
                    if isFollowing{
                        Button {
                            userManager.unFollowUser(followingId: user.id)
                            isFollowing = false
                        } label: {
                            Text("ne plus suivre")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.red, Color.orange]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(20)
                        }
                        .padding()
                    } else {
                        Button {
                            userManager.followUser(followingId: user.id)
                            isFollowing = true
                        } label: {
                            Text("suivre")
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
                        .padding()
                    }
                }
                .frame(maxWidth: .infinity, alignment: .center)
                GradientText(text: "Le Dream de \(user.name) :", font: .headline)
                    .padding()
                GradientText(text: ("\(userManager.profileDream?.title ?? "Erreur lors du chargement du rêve")"), font: .title)
                    .frame(maxWidth: .infinity, alignment: .center)
                GradientText(text: "Ses étapes :", font: .headline)
                    .padding()
                // id: \.id = Utilise la propriété id de chaque objet comme identifiant unique
                ForEach(userManager.profileSteps, id: \.id) { step in
                    HStack {
                        Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(step.isCompleted ? .green : .gray)
                            .font(.title2)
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
                GradientText(text: "Ses posts :", font: .headline)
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
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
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
            .ignoresSafeArea()
            .onAppear {
                userManager.fetchProfileInfos(user: user)
                userManager.fetchUserPosts(userId: user.id)
                userManager.checkIsFollowing(followingId: user.id){ result in
                    isFollowing = result
                }
            }
        }
    }
}

//#Preview {
//    PersonProfileView()
//}
