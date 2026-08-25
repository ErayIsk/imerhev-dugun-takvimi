//
//  FirestoreService.swift
//  ImerhevDugunTakvimi
//

import Foundation
import FirebaseFirestore

class FirestoreService {
    static let shared = FirestoreService()
    
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - Villages
    
    func fetchVillages(completion: @escaping (Result<[Village], Error>) -> Void) {
        db.collection("villages")
            .order(by: "name")
            .getDocuments { (snapshot, error) in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let snapshot = snapshot else {
                    completion(.success([]))
                    return
                }
                
                do {
                    let villages = try snapshot.documents.compactMap { doc -> Village? in
                        try doc.data(as: Village.self)
                    }
                    completion(.success(villages))
                } catch {
                    completion(.failure(error))
                }
            }
    }
    
    func seedVillagesIfNotExist() {
        db.collection("villages").limit(to: 1).getDocuments { [weak self] (snapshot, error) in
            guard let self = self else { return }
            if let error = error {
                print("Error checking villages database: \(error.localizedDescription)")
                return
            }
            
            if let snapshot = snapshot, snapshot.isEmpty {
                print("Seeding initial 20 İmerhev villages...")
                let initialVillages = [
                    Village(name: "Balıklı", localName: "Skalsimeri"),
                    Village(name: "Çağlayan", localName: "Kevsruli"),
                    Village(name: "Çağlıpınar", localName: "Hohleli"),
                    Village(name: "Çukur", localName: "Çihori"),
                    Village(name: "Demirci", localName: "Deviyeti-Daba"),
                    Village(name: "Dereici", localName: "Dasamobi"),
                    Village(name: "Dutlu", localName: "Svirevani"),
                    Village(name: "Erikli", localName: "Agara"),
                    Village(name: "Eskikale", localName: "Ustamis"),
                    Village(name: "Madenköy", localName: "Bazgireti (Badzgireti)"),
                    Village(name: "Meydancık", localName: "Diyobani"),
                    Village(name: "Mısırlı", localName: "İveti"),
                    Village(name: "Obaköy", localName: "Ube"),
                    Village(name: "Sebzeli", localName: "Cvarishkevi"),
                    Village(name: "Şenocak", localName: "Çakvelta"),
                    Village(name: "Taşköprü", localName: "İphrevi"),
                    Village(name: "Tepebaşı", localName: "Ziyosi"),
                    Village(name: "Yağlı", localName: "Zakiyeti"),
                    Village(name: "Yeşilce", localName: "Manatba"),
                    Village(name: "Yanıklı", localName: "Çihishev")
                ]
                
                let batch = self.db.batch()
                for village in initialVillages {
                    let docRef = self.db.collection("villages").document()
                    var localVillage = village
                    localVillage.id = docRef.documentID
                    do {
                        try batch.setData(from: localVillage, forDocument: docRef)
                    } catch {
                        print("Error adding village to batch: \(error)")
                    }
                }
                
                batch.commit { error in
                    if let error = error {
                        print("Error seeding villages: \(error.localizedDescription)")
                    } else {
                        print("Successfully seeded 20 villages.")
                    }
                }
            }
        }
    }
    
    func addVillage(name: String, localName: String, completion: @escaping (Result<Void, Error>) -> Void) {
        let docRef = db.collection("villages").document()
        let village = Village(id: docRef.documentID, name: name, localName: localName)
        do {
            try docRef.setData(from: village) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func updateVillage(village: Village, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let id = village.id else {
            completion(.failure(NSError(domain: "FirestoreService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Village ID is missing"])))
            return
        }
        
        do {
            try db.collection("villages").document(id).setData(from: village) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    // MARK: - Weddings
    
    func fetchWeddings(status: WeddingStatus? = nil, completion: @escaping (Result<[Wedding], Error>) -> Void) {
        var query: Query = db.collection("weddings")
        
        if let status = status {
            query = query.whereField("status", isEqualTo: status.rawValue)
        }
        
        // Ordering by date, then time
        query.order(by: "date", descending: false).getDocuments { (snapshot, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let snapshot = snapshot else {
                completion(.success([]))
                return
            }
            
            do {
                let weddings = try snapshot.documents.compactMap { doc -> Wedding? in
                    try doc.data(as: Wedding.self)
                }
                completion(.success(weddings))
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func fetchWeddingsRealtime(status: WeddingStatus? = nil, completion: @escaping (Result<[Wedding], Error>) -> Void) -> ListenerRegistration {
        var query: Query = db.collection("weddings")
        
        if let status = status {
            query = query.whereField("status", isEqualTo: status.rawValue)
        }
        
        return query.order(by: "date", descending: false).addSnapshotListener { (snapshot, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let snapshot = snapshot else {
                completion(.success([]))
                return
            }
            
            do {
                let weddings = try snapshot.documents.compactMap { doc -> Wedding? in
                    try doc.data(as: Wedding.self)
                }
                completion(.success(weddings))
            } catch {
                completion(.failure(error))
            }
        }
    }
    
    func checkDuplicateWedding(villageId: String, date: Date, title: String, completion: @escaping (Bool) -> Void) {
        // Find if a wedding with exact same village, date and similar title exists
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else {
            completion(false)
            return
        }
        
        db.collection("weddings")
            .whereField("villageId", isEqualTo: villageId)
            .whereField("date", isGreaterThanOrEqualTo: startOfDay)
            .whereField("date", isLessThan: endOfDay)
            .getDocuments { snapshot, error in
                guard let snapshot = snapshot, error == nil else {
                    completion(false)
                    return
                }
                
                let normalizedNewTitle = title.lowercased().replacingOccurrences(of: " ", with: "")
                for doc in snapshot.documents {
                    if let weddingTitle = doc.data()["title"] as? String {
                        let normalizedExistingTitle = weddingTitle.lowercased().replacingOccurrences(of: " ", with: "")
                        // Simple similarity check or exact match
                        if normalizedExistingTitle == normalizedNewTitle || 
                            normalizedExistingTitle.contains(normalizedNewTitle) || 
                            normalizedNewTitle.contains(normalizedExistingTitle) {
                            completion(true)
                            return
                        }
                    }
                }
                completion(false)
            }
    }
    
    func addWedding(wedding: Wedding, completion: @escaping (Result<Void, Error>) -> Void) {
        let docRef = db.collection("weddings").document()
        var localWedding = wedding
        localWedding.id = docRef.documentID
        
        do {
            try docRef.setData(from: localWedding) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func updateWedding(wedding: Wedding, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let id = wedding.id else {
            completion(.failure(NSError(domain: "FirestoreService", code: 400, userInfo: [NSLocalizedDescriptionKey: "Wedding ID is missing"])))
            return
        }
        
        var updatedWedding = wedding
        updatedWedding.updatedAt = Date()
        
        do {
            try db.collection("weddings").document(id).setData(from: updatedWedding) { error in
                if let error = error {
                    completion(.failure(error))
                } else {
                    completion(.success(()))
                }
            }
        } catch {
            completion(.failure(error))
        }
    }
    
    func updateWeddingStatus(weddingId: String, status: WeddingStatus, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("weddings").document(weddingId).updateData([
            "status": status.rawValue,
            "updatedAt": FieldValue.serverTimestamp()
        ]) { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
    
    func deleteWedding(weddingId: String, completion: @escaping (Result<Void, Error>) -> Void) {
        db.collection("weddings").document(weddingId).delete { error in
            if let error = error {
                completion(.failure(error))
            } else {
                completion(.success(()))
            }
        }
    }
}
