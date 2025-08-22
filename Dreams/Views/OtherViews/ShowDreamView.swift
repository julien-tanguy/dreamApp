//
//  ShowDreamView.swift
//  Dreams
//
//  Created by julien tanguy on 14/08/2025.
//

import SwiftUI

struct ShowDreamView: View {
    @EnvironmentObject var userManager: UserManager

    @Environment(\.dismiss) var dismiss // pour quitter la vue après envoi

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            GradientText(text: "Mon Dream ⭐️", font: .title)
                .frame(maxWidth: .infinity, alignment: .center)
            if let url = URL(string: userManager.userDream?.picture ?? "") {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            .frame(maxWidth: .infinity, alignment: .center)
                    case .failure(_):
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            .frame(maxWidth: .infinity, alignment: .center)
                    case .empty:
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            .frame(maxWidth: .infinity, alignment: .center)
                    @unknown default:
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .scaledToFill()
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.blue, lineWidth: 2))
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }

            Text("\(userManager.userDream?.title ?? "Erreur lors du chargement du rêve")")
                .frame(maxWidth: .infinity, alignment: .center)
                .font(.title3)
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
            Text("\(userManager.userDream?.content ?? "Erreur lors du chargement du rêve")")
                .frame(maxWidth: .infinity, alignment: .center)
                .font(.title3)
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
            if let dreamStartDate = userManager.userDream?.startDate {
                Text("Début : \(dreamStartDate.formatted(date: .abbreviated, time: .omitted))")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.title3)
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
            if let dreamEndDate = userManager.userDream?.dateLine {
                Text("Fin : \(dreamEndDate.formatted(date: .abbreviated, time: .omitted))")
                    .frame(maxWidth: .infinity, alignment: .center)
                    .font(.title3)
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
            Button {
                dismiss()
            } label: {
                Text("Fermer")
                    .font(.title3)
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
            .frame(maxWidth: .infinity, alignment: .center)

            Spacer()
        }
        .padding()
        // Fermer le clavier quand l'utilisateur tape en dehors des champs
        .onTapGesture {
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        }
    }
}

