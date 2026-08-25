//
//  AuthService.swift
//  ImerhevDugunTakvimi
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import Combine

class AuthService: ObservableObject {
    static let shared = AuthService()
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var currentUser: FirebaseAuth.User?
    @Published var userRole: String = "guest"
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private init() {
        // Listen to auth state changes
        auth.addStateDidChangeListener { [weak self] (_, user) in
            guard let self = self else { return }
            self.currentUser = user
            if let user = user {
                self.fetchUserRole(uid: user.uid)
            } else {
                self.userRole = "guest"
            }
        }
    }
    
    func signInAnonymously() {
        guard auth.currentUser == nil else { return }
        
        isLoading = true
        errorMessage = nil
        
        auth.signInAnonymously { [weak self] (result, error) in
            guard let self = self else { return }
            self.isLoading = false
            if let error = error {
                self.errorMessage = "Misafir girişi yapılamadı: \(error.localizedDescription)"
                return
            }
            if let user = result?.user {
                self.createUserDocumentIfNotExist(uid: user.uid, role: "guest")
            }
        }
    }
    
    func signInAsAdmin(email: String, password: String, completion: @escaping (Bool) -> Void) {
        isLoading = true
        errorMessage = nil
        
        auth.signIn(withEmail: email, password: password) { [weak self] (result, error) in
            guard let self = self else { return }
            if let error = error {
                self.isLoading = false
                self.errorMessage = "Yönetici girişi başarısız: \(error.localizedDescription)"
                completion(false)
                return
            }
            
            guard let user = result?.user else {
                self.isLoading = false
                completion(false)
                return
            }
            
            // Verify role in Firestore
            self.db.collection("users").document(user.uid).getDocument { (document, error) in
                self.isLoading = false
                if let error = error {
                    self.errorMessage = "Kullanıcı yetkisi sorgulanamadı: \(error.localizedDescription)"
                    self.signOut()
                    completion(false)
                    return
                }
                
                if let document = document, document.exists,
                   let data = document.data(),
                   let role = data["role"] as? String,
                   role == "admin" {
                    self.userRole = "admin"
                    completion(true)
                } else {
                    self.errorMessage = "Yönetici yetkiniz bulunmuyor."
                    self.signOut()
                    completion(false)
                }
            }
        }
    }
    
    func signOut() {
        do {
            try auth.signOut()
            self.currentUser = nil
            self.userRole = "guest"
            // Re-authenticate anonymously to keep guest session alive
            signInAnonymously()
        } catch {
            self.errorMessage = "Çıkış yapılamadı: \(error.localizedDescription)"
        }
    }
    
    private func fetchUserRole(uid: String) {
        db.collection("users").document(uid).getDocument { [weak self] (document, error) in
            guard let self = self else { return }
            if let document = document, document.exists,
               let data = document.data(),
               let role = data["role"] as? String {
                self.userRole = role
            } else {
                self.userRole = "guest"
            }
        }
    }
    
    private func createUserDocumentIfNotExist(uid: String, role: String) {
        let userDocRef = db.collection("users").document(uid)
        
        userDocRef.getDocument { (document, error) in
            if let document = document, !document.exists {
                let userData: [String: Any] = [
                    "id": uid,
                    "role": role,
                    "createdAt": FieldValue.serverTimestamp()
                ]
                userDocRef.setData(userData) { error in
                    if let error = error {
                        print("Error creating user document: \(error)")
                    }
                }
            }
        }
    }
}
