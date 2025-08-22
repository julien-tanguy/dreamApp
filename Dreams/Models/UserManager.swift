//
//  UserManager.swift
//  Dreams
//
//  Created by julien tanguy on 15/05/2025.
//

import SwiftUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

@MainActor
class UserManager: ObservableObject {
    @Published var user: User?
    @Published var userIsConnected: Bool = false
    @Published var didFinishStepConfiguration = false
    
    init() {
        checkUserIsConnected()
    }
    
    func userFullyReady() -> Bool {
        return userIsConnected &&
               userInfos != nil &&
               userDream != nil &&
               !userSteps.isEmpty
    }
    
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!CHECKUSERISCONNECTED!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    func checkUserIsConnected() {
        if Auth.auth().currentUser != nil {
            userIsConnected = true
            Task {
                loadUserInfos()
                loadUserDream()
                
            }
        }else{
            userIsConnected = false
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!RESET!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func reset() {
        userInfos = nil
        userDream = nil
        userSteps = []
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!LOGOUT!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func signOut(isUserLoggedOut: Binding<Bool>) async {
        do {
            try Auth.auth().signOut()
            reset()
            isUserLoggedOut.wrappedValue = true
            self.userIsConnected = false
        } catch {
            print("Erreur de déconnexion : \(error.localizedDescription)")
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!SIGNUP!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func signUp(email: String,
                password: String,
                repeatedPassword: String,
                errorMessage: Binding<String?>,
                isLoading: Binding<Bool>,
                isUserLoggedIn: Binding<Bool>)  {
        // guard est conçu pour gérer des conditions qui doivent absolument être vraies pour que le reste du code continue à s'exécuter. En d'autres termes, c'est souvent utilisé pour des préconditions.
        
        // Si la condition guard échoue, tu dois sortir immédiatement du bloc de code en cours (généralement avec return
        
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage.wrappedValue = "l'adresse mail et/ou le mot de passe sont vide(s)"
            return
        }
        
        guard isValidEmail(email) else {
            errorMessage.wrappedValue = "L'adresse email n'est pas valide"
            return
        }
        
        guard password == repeatedPassword else {
            errorMessage.wrappedValue = "Les mots de passe ne sont pas identiques"
            return
        }
        
        guard password.count >= 6 else{
            errorMessage.wrappedValue = "Le mot de passe doit contenir au moins 6 caractères"
            return
        }
        isLoading.wrappedValue = true
        // La fonction createUser(...) est asynchrone. Elle te donne deux valeurs en sortie : result et error
        Auth.auth().createUser(withEmail: email, password: password) { result, error in
            isLoading.wrappedValue = false
            //Si la variable error contient une valeur (c’est-à-dire qu’il y a une erreur), alors crée une constante locale appelée aussi error qui contient cette valeur non-optionnelle, et exécute le bloc.
            
            // Dans Firebase, error est de type Error? (le protocole Swift). Pour accéder aux codes d'erreur spécifiques, il faut le convertir en NSError avec un cast
            
            if let error = error as NSError?{
                switch AuthErrorCode(rawValue: error.code){
                case .emailAlreadyInUse :
                    errorMessage.wrappedValue = "l'email est déja utilisé"
                case .invalidEmail:
                    errorMessage.wrappedValue = "L'adresse e-mail est invalide."
                case .weakPassword:
                    errorMessage.wrappedValue = "Le mot de passe est trop faible."
                default:
                    errorMessage.wrappedValue = error.localizedDescription
                }
            } else {
                // on efface le message précédent
                errorMessage.wrappedValue = nil
                // Remettre les champs à zéro après inscription,
                self.reset()
                isUserLoggedIn.wrappedValue = true
                self.userIsConnected = true
            }
        }
    }
    
    func isValidEmail(_ email: String) -> Bool {
        let emailFormat = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailFormat)
        return emailPredicate.evaluate(with: email)
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!LOGIN!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func login(email: String,
               password: String,
               errorMessage: Binding<String?>,
//               isUserLoggedIn: Binding<Bool>,
               isLoading: Binding<Bool>) async{
        // guard est conçu pour gérer des conditions qui doivent absolument être vraies pour que le reste du code continue à s'exécuter. En d'autres termes, c'est souvent utilisé pour des préconditions.
        
        // Si la condition guard échoue, tu dois sortir immédiatement du bloc de code en cours (généralement avec return
        
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage.wrappedValue = "l'adresse mail et/ou le mot de passe sont vide(s)"
            return
        }
        guard password.count >= 6 else{
            errorMessage.wrappedValue = "Le mot de passe doit contenir au moins 6 caractères"
            return
        }
        isLoading.wrappedValue = true
        Auth.auth().signIn(withEmail: email, password: password) { authResult, error in
            isLoading.wrappedValue = false
            if let error = error as NSError?{
                if let errorCode = AuthErrorCode(rawValue: error.code){
                    switch errorCode{
                    case .missingEmail :
                        errorMessage.wrappedValue = "l'email ou le mot de passe est incorrect"
                    case .invalidEmail:
                        errorMessage.wrappedValue = "L'adresse e-mail est invalide."
                    case .wrongPassword:
                        errorMessage.wrappedValue = "l'email ou le mot de passe est incorrect"
                    case .userNotFound:
                        errorMessage.wrappedValue = "l'email ou le mot de passe est incorrect"
                    case .invalidCredential:
                        errorMessage.wrappedValue = "l'email ou le mot de passe est incorrect"
                    default:
                        errorMessage.wrappedValue = error.localizedDescription
                    }
                } else {
                    // Si pour une raison quelconque le cast échoue
                    errorMessage.wrappedValue = error.localizedDescription
                }
            }else {
                // on efface le message précédent
                errorMessage.wrappedValue = nil
                //isUserLoggedIn.wrappedValue = true
                //self.userIsConnected = true
                self.checkUserIsConnected()
            }
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!CONFIGUREPROFILE!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func configureProfile(name: String,
                          bio: String?, // recuperer via le form
                          profilePicture: String?, // recuperer via le form
                          errorMessage: Binding<String?>, // pour gerer les erreur
                          isLoading: Binding<Bool>) async{
        // S'assurer qu'il y a un currentUser
        guard let firebaseUser = Auth.auth().currentUser else {
                errorMessage.wrappedValue = "Utilisateur introuvable"
                return
            }
        
        guard !name.isEmpty else {
            errorMessage.wrappedValue = "ton nom d'utilisateur est vide"
            return
        }
        
        let userId = firebaseUser.uid
        let userEmail = firebaseUser.email ?? ""
        let createdDate = Date()
        
        // Vérifier si le nom existe déjà :
        let query = Firestore.firestore().collection("users").whereField("name", isEqualTo: name)

        do {
            let snapshot = try await query.getDocuments()
            if !snapshot.documents.isEmpty {
                // Nom déjà pris
                errorMessage.wrappedValue = "Ce nom d'utilisateur est déjà pris"
                return
            }
        } catch {
                errorMessage.wrappedValue = "Erreur lors de la vérification du nom : \(error.localizedDescription)"
                return
            }
        
        // Si ok, on crée l'AppUser :
        let appUser = AppUser(id: userId,
                              name: name,
                              email: userEmail,
                              bio: bio,
                              profilePicture: profilePicture,
                              dreamsCount: 0,
                              createdAt: createdDate)
        
        isLoading.wrappedValue = true
        defer { isLoading.wrappedValue = false }
        do{
            try Firestore.firestore().collection("users").document(userId).setData(from: appUser)
        }catch{
            errorMessage.wrappedValue = "Erreur lors de la configuration du profil : \(error.localizedDescription)"
            isLoading.wrappedValue = false
        }
        isLoading.wrappedValue = false
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!CONFIGUREDREAM!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func configureDream(title: String,
                        content: String, // recuperer via le form
                        dreamPicture: String, // recuperer via le form
                        dateLine: Date,
                        errorMessage: Binding<String?>, // pour gerer les erreur
                        isLoading: Binding<Bool>) async -> String{
        // S'assurer qu'il y a un currentUser
        guard let firebaseUser = Auth.auth().currentUser else {
                errorMessage.wrappedValue = "Utilisateur introuvable"
            return ""
            }
        
        guard !title.isEmpty else {
            errorMessage.wrappedValue = "Done un titre à ton dream"
            return ""
        }
        
        guard !content.isEmpty else {
            errorMessage.wrappedValue = "Décris ton dream en détail"
            return ""
        }
        
        
        let dreamId = UUID().uuidString
        // Relie le dream a l'AppUser associé, je recupere donc l'id de l'user connecté
        let userId = firebaseUser.uid
        let startDate = Date()
        let isActive = true //<-- modification pour ajouter isActive ici
        
        // Si ok, on crée l'AppUser :
        let dream = Dream(id: dreamId,
                          userId: userId,
                          title: title,
                          content: content,
                          startDate: startDate,
                          dateLine: dateLine,
                          picture: dreamPicture,
                          isActive: isActive)
        
        isLoading.wrappedValue = true
        defer { isLoading.wrappedValue = false }
        do{
            try Firestore.firestore().collection("dreams").document(dreamId).setData(from: dream)
            self.userDream = dream
            return dreamId
        }catch{
            errorMessage.wrappedValue = "Erreur lors de la configuration du dream : \(error.localizedDescription)"
            isLoading.wrappedValue = false
            return ""
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!CONFIGURESTEP!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func configureStep(title: String,
                       // Relie le step a son Dream associé, je recupere donc l'id du dream passé en parametre
                       dreamId: String,
                       description: String,
                       startDate: Date,
                       dateLine: Date,
                       errorMessage: Binding<String?>, // pour gerer les erreur
                       isLoading: Binding<Bool>) async{

        guard !title.isEmpty else {
            errorMessage.wrappedValue = "Done un titre à ton étape"
            return
        }
        
        guard !description.isEmpty else {
            errorMessage.wrappedValue = "Done une description à ton étape"
            return
        }
        
        
        let stepId = UUID().uuidString
        let isCompleted = false
        
        // Si ok, on crée le step :
        let step = Step(id: stepId,
                        dreamId: dreamId,
                        title: title,
                        description: description,
                        startDate: startDate,
                        dateLine: dateLine,
                        isCompleted: isCompleted)
        
        isLoading.wrappedValue = true
        defer { isLoading.wrappedValue = false }
        do{
            try Firestore.firestore().collection("steps").document(stepId).setData(from: step)
        }catch{
            errorMessage.wrappedValue = "Erreur lors de la configuration de l'étape : \(error.localizedDescription)"
            isLoading.wrappedValue = false
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!UPLOADPROFILEPICTURE!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!! !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func uploadPicture(image: UIImage, folderPicture: String) async throws -> URL {
        // image.jpegData(...) convertit ton UIImage en fichier JPEG compressé.
        // compressionQuality: 0.8 : la qualité va de 0.0 (très compressée, mauvaise qualité) à 1.0 (pas compressée).
        // Le guard vérifie que la conversion fonctionne, sinon on lève une erreur personnalisée.
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw NSError(domain: "UploadError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Impossible de convertir l'image."])
        }
        // Point d’entrée vers Firebase Storage
        let storageRef = Storage.storage().reference()
        // Génère un identifiant unique (UUID) pour éviter les conflits entre fichiers
        let fileName = UUID().uuidString + ".jpg"
        // Crée une référence au fichier dans un dossier "profile_pictures"
        let imageRef = storageRef.child("\(folderPicture)/\(fileName)")
        
        // PutDataAsync(...) est la version asynchrone pour envoyer les Data dans Firebase Storage
        // Let _ = J'appelle cette fonction qui retourne une valeur, mais je n’ai pas besoin d’utiliser cette valeur, donc ne me la donne même pas
        let _ = try await imageRef.putDataAsync(imageData, metadata: nil)
        // Download l'url de l'image avec une fonction lié a firebase (imageRef.downloadURL())
        let url = try await imageRef.downloadURL()

        return url
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!USERINFOS!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    @Published var userInfos: AppUser?
    
    func callFirebaseForConectedUser(uid: String) {
        Firestore.firestore().collection("users").document(uid).getDocument { documentSnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let document = documentSnapshot, document.exists else {
                print("Document introuvable")
                return
            }
            do {
                self.userInfos = try document.data(as: AppUser.self)
            } catch{
                print("Erreur décodage User : \(error.localizedDescription)")
                return
            }
            
        }
    }
    
    func loadUserInfos() {
        
        //1 - verifier que l'utilisateur est connecté (peut etre pas necessaire)
        guard let uid = Auth.auth().currentUser?.uid else { return }
        //2 - appelle a Firebase pour recuperer le User via son UID - //3 - stocker ses informations dans la @Published var userInfos
         callFirebaseForConectedUser(uid: uid)
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!USERDREAM!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    @Published var userDream: Dream?

    func fetchUserDream(uid: String) {
        Firestore.firestore().collection("dreams").whereField("userId", isEqualTo: uid).whereField("isActive", isEqualTo: true).getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let document = querySnapshot?.documents.first else {
                print("Aucun rêve trouvé pour cet utilisateur.")
                return
            }
            do {
                let dream = try document.data(as: Dream.self)
                    DispatchQueue.main.async {
                        self.userDream = dream
                        // On a maintenant le dream.id, on peut charger les steps
                        self.fetchDreamSteps(dreamId: dream.id)
                    }
            } catch{
                print("Erreur décodage User : \(error.localizedDescription)")
                return
            }
        }
    }

    func loadUserDream()  {
        //1 - verifier que l'utilisateur est connecté (peut etre pas necessaire)
        guard let uid = Auth.auth().currentUser?.uid else { return }
        //2 - appelle a Firebase pour recuperer le User via son UID - //3 - stocker ses informations dans la @Published var userInfos
        fetchUserDream(uid: uid)
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!FETCHUSERSTEPS!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    @Published var userSteps: [Step] = []

    func fetchDreamSteps(dreamId: String) {
        Firestore.firestore().collection("steps").whereField("dreamId", isEqualTo: dreamId).getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let documents = querySnapshot?.documents else {
                print("Aucun rêve trouvé pour cet utilisateur.")
                return
            }
            // Transforme les documents en [Step]
            // Ignore les nil (c’est ce qui différencie compactMap de map)
            let steps: [Step] = documents.compactMap { doc in
                // Tente de décoder le document en un objet Step, retourne nil si le décodage échoue (grâce au try?)
                try? doc.data(as: Step.self)
            }
            // Mets à jour la propriété @Published
            DispatchQueue.main.async {
                self.userSteps = steps
            }
            
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!FETCHALLUSER!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    @Published var allUsers: [AppUser] = []

    func fetchAllUsers() {
        Firestore.firestore().collection("users").getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let documents = querySnapshot?.documents else {
                print("Aucun utilisateur trouvé")
                return
            }
            // Transforme les documents en [User]
            // Ignore les nil (c’est ce qui différencie compactMap de map)
            let users: [AppUser] = documents.compactMap { doc in
                // Tente de décoder le document en un objet User, retourne nil si le décodage échoue
                try? doc.data(as: AppUser.self)
            }
            // Mets à jour la propriété @Published
            DispatchQueue.main.async {
                self.allUsers = users
            }
            
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!FETCHPROFILEINFOS!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    @Published var profileDream: Dream?
    @Published var profileSteps: [Step] = []
    
    func fetchProfileInfos(user: AppUser) {
        
        // Réinitialiser les anciennes données avant de charger les nouvelles pour éviter d’afficher de fausses données si une erreur survient ensuite
        self.profileDream = nil
        self.profileSteps = []
        
        Firestore.firestore().collection("dreams").whereField("userId", isEqualTo: user.id).whereField("isActive", isEqualTo: true).getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let document = querySnapshot?.documents.first else {
                print("Aucun rêve trouvé pour cet utilisateur.")
                return
            }
            do {
                let dream = try document.data(as: Dream.self)
                    DispatchQueue.main.async {
                        self.profileDream = dream
                        // On a maintenant le dream.id, on peut charger les steps
                        Firestore.firestore().collection("steps").whereField("dreamId", isEqualTo: dream.id).getDocuments { querySnapshot, error in
                            if let error = error {
                                print("Erreur de lecture du document: \(error)")
                                return
                            }
                            // Verifier que le document existe (documentSnapshot n’est pas nil)
                            guard let documents = querySnapshot?.documents else {
                                print("Aucun rêve trouvé pour cet utilisateur.")
                                return
                            }
                            // Transforme les documents en [Step]
                            // Ignore les nil (c’est ce qui différencie compactMap de map)
                            let steps: [Step] = documents.compactMap { doc in
                                // Tente de décoder le document en un objet Step, retourne nil si le décodage échoue (grâce au try?)
                                try? doc.data(as: Step.self)
                            }
                            // Mets à jour la propriété @Published
                            DispatchQueue.main.async {
                                self.profileSteps = steps
                            }
                            
                        }
                    }
            } catch{
                print("Erreur décodage User : \(error.localizedDescription)")
                return
            }
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!ADDPOST!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func addPost(content: String,
                 errorMessage: Binding<String?>, // pour gerer les erreur
                 isLoading: Binding<Bool>) async -> Bool {
        
        // S'assurer qu'il y a un currentUser
        guard let firebaseUser = Auth.auth().currentUser else {
                errorMessage.wrappedValue = "Utilisateur introuvable"
            return false
            }

        guard !content.isEmpty else {
            errorMessage.wrappedValue = "Le post est vide :("
            return false
        }
        
        let userId = firebaseUser.uid
        let date = Date()
        let postId = UUID().uuidString
        
        // Si ok, on crée le post :
        let post = Post(id: postId, userId: userId, content: content, date: date)
        
        isLoading.wrappedValue = true
        defer { isLoading.wrappedValue = false }
        do{
            try Firestore.firestore().collection("posts").document(postId).setData(from: post)
            return true
        }catch{
            errorMessage.wrappedValue = "Erreur lors de la configuration du post : \(error.localizedDescription)"
            isLoading.wrappedValue = false
            return false
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!FETCHUSERPOST!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    @Published var userPosts: [Post] = []

    func fetchUserPosts(userId: String) {
        
        Firestore.firestore().collection("posts").whereField("userId", isEqualTo: userId).order(by: "date", descending: true).getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let documents = querySnapshot?.documents else {
                print("Aucun post trouvé pour cet utilisateur.")
                return
            }
            // Transforme les documents en [Post]
            // Ignore les nil (c’est ce qui différencie compactMap de map)
            let posts: [Post] = documents.compactMap { doc in
                // Tente de décoder le document en un objet Step, retourne nil si le décodage échoue (grâce au try?)
                try? doc.data(as: Post.self)
            }
            // Mets à jour la propriété @Published
            DispatchQueue.main.async {
                print("Posts assignés : \(posts.map { $0.content })")
                self.userPosts = posts
                self.updateAllPosts()
            }
            
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!FETCHFOLLOWSPOST!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    @Published var followingPosts: [Post] = []
    
    func fetchFollowsPosts() {
        
        
        guard let firebaseUser = Auth.auth().currentUser else {
        return
        }
        
        let userId = firebaseUser.uid
        
        
        //recupere Id suivi
        Firestore.firestore().collection("follows").whereField("followerId", isEqualTo: userId).getDocuments { querySnapshot, error in
            if let error = error {
                print("Erreur de lecture du document: \(error)")
                return
            }
            // Verifier que le document existe (documentSnapshot n’est pas nil)
            guard let documents = querySnapshot?.documents else {
                print("Aucun follow trouvé pour cet utilisateur.")
                return
            }
            // Transforme les document en objet Follow
            let follows: [Follow] = documents.compactMap { doc in
                // Tente de décoder le document en un objet Follow, retourne nil si le décodage échoue (grâce au try?)
                try? doc.data(as: Follow.self)
            }
            print("Follows récupérés : \(follows)")
            // recupere les followingId des follows
            //map { ... } transforme chaque élément d’un tableau en quelque chose d’autre.
            //$0 est le raccourci pour dire "l’élément courant du tableau" (ici un Follow).
            //$0.followingId → ça prend seulement la propriété followingId du Follow.
            let followingIds = follows.map { $0.followingId }
                //recuperer les post id suivi
                Firestore.firestore().collection("posts").whereField("userId", in: followingIds).order(by: "date", descending: true).getDocuments { querySnapshot, error in
                    if let error = error {
                        print("Erreur de lecture du document: \(error)")
                        return
                    }
                    // Verifier que le document existe (documentSnapshot n’est pas nil)
                    guard let documents = querySnapshot?.documents else {
                        print("Aucun post trouvé pour cet utilisateur.")
                        return
                    }
                    // Transforme les documents en [Post]
                    // Ignore les nil (c’est ce qui différencie compactMap de map)
                    let posts: [Post] = documents.compactMap { doc in
                        // Tente de décoder le document en un objet Step, retourne nil si le décodage échoue (grâce au try?)
                        try? doc.data(as: Post.self)
                    }
                    // Mets à jour la propriété @Published
                    DispatchQueue.main.async {
                        print("Posts assignés : \(posts.map { $0.content })")
                        self.followingPosts = posts
                        self.updateAllPosts()
                    }
                }
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!FETCHALLPOST!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    @Published var allPosts: [Post] = []
    
    func updateAllPosts() {
        allPosts = (userPosts + followingPosts).sorted { $0.date > $1.date }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!FOLLOWUSER!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func followUser(followingId: String) {
        
        // S'ssurer qu'un utilisateur est connécté, c'est lui qui va follow
        guard let firebaseUser = Auth.auth().currentUser else {
        return
        }
        // Stocker son id
        let userId = firebaseUser.uid
        // Cree UID pour firebase
        let followId = UUID().uuidString
        
        // Ensuite on crée le Follow
        let follow = Follow(id: followId, followerId: userId, followingId: followingId)
        
        //Check si deja follow
        checkIsFollowing(followingId: followingId) { isFollowing in
            if isFollowing {
                print("✅ Tu suis déjà cet utilisateur")
            } else {
                // Création dans Firebase
                do{
                    try Firestore.firestore().collection("follows").document(followId).setData(from: follow)
                    print("✅ Follow ajouté avec succès")
                }catch{
                    print("❌ Erreur lors de l'ajout du follow :", error.localizedDescription)
                }
            }
        }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!CHECKISFOLLOWING!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func checkIsFollowing(followingId: String, completion: @escaping (Bool) -> Void) {
        guard let userId = Auth.auth().currentUser?.uid else {
            completion(false)
            return
        }

        if userId == followingId {
            completion(false)
            return
        }

        Firestore.firestore()
            .collection("follows")
            .whereField("followerId", isEqualTo: userId)
            .whereField("followingId", isEqualTo: followingId)
            .getDocuments { snapshot, error in
                if let error = error {
                    print("❌ Erreur Firestore :", error.localizedDescription)
                    completion(false)
                    return
                }

                let isFollowing = (snapshot?.documents.count ?? 0) > 0
                completion(isFollowing)
            }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!UNFOLLOWUSER!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    
    func unFollowUser(followingId: String) {
        guard let firebaseUser = Auth.auth().currentUser else {
            return
        }

        let userId = firebaseUser.uid

        Firestore.firestore()
            .collection("follows")
            .whereField("followerId", isEqualTo: userId)
            .whereField("followingId", isEqualTo: followingId)
            .getDocuments { (snapshot, error) in
                if let error = error {
                    print("❌ Erreur lors de la récupération du follow : \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else {
                    print("❌ Aucun follow trouvé à supprimer.")
                    return
                }

                for document in documents {
                    document.reference.delete { error in
                        if let error = error {
                            print("❌ Erreur lors de la suppression : \(error.localizedDescription)")
                        } else {
                            print("✅ Follow supprimé avec succès")
                        }
                    }
                }
            }
    }
    
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!CHECKISCOMPLETED!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    func toggleIsCompleted(step: Step) {
        guard let index = userSteps.firstIndex(where: { $0.id == step.id }) else { return }
        
        // On inverse localement
        userSteps[index].isCompleted.toggle()
        
        // Puis on envoie sur Firestore
        let stepId = step.id
        let isCompleted = userSteps[index].isCompleted
        
        Firestore.firestore().collection("steps").document(stepId).updateData([
            "isCompleted": isCompleted
        ]) { error in
            if let error = error {
                print("Erreur lors de la mise à jour: \(error.localizedDescription)")
            }
        }
    }

    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!USERNAMEFORPOSTS!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    //!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

    
    @Published var userNames: [String: String] = [:] // stocke les noms déjà récupérés
        
        func fetchUserName(userId: String, completion: @escaping (String) -> Void) {
            // Si le nom est déjà en cache, on l'envoie directement
            if let cachedName = userNames[userId] {
                completion(cachedName)
                return
            }
            
            // Sinon, on le récupère depuis Firestore
            Firestore.firestore().collection("users").document(userId)
                .getDocument { doc, error in
                    guard let doc = doc, doc.exists, let name = doc.get("username") as? String else {
                        completion("Inconnu")
                        return
                    }
                    
                    DispatchQueue.main.async {
                        // On stocke dans le cache pour éviter les futurs fetch
                        self.userNames[userId] = name
                        completion(name)
                    }
                }
        }

}






