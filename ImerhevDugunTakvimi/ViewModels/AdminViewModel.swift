//
//  AdminViewModel.swift
//  ImerhevDugunTakvimi
//

import Foundation
import Combine
import FirebaseFirestore

class AdminViewModel: ObservableObject {
    @Published var allWeddings: [Wedding] = []
    @Published var villages: [Village] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var listenerRegistration: ListenerRegistration?
    
    init() {
        startListeningAllWeddings()
        fetchVillages()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
    
    func startListeningAllWeddings() {
        listenerRegistration?.remove()
        
        // Listen to all weddings (without status filter) so admin can see everything
        let query = Firestore.firestore().collection("weddings")
        
        listenerRegistration = query.order(by: "date", descending: false).addSnapshotListener { [weak self] (snapshot, error) in
            guard let self = self else { return }
            if let error = error {
                self.errorMessage = "Düğünler dinlenemedi: \(error.localizedDescription)"
                return
            }
            
            guard let snapshot = snapshot else { return }
            
            do {
                self.allWeddings = try snapshot.documents.compactMap { doc -> Wedding? in
                    try doc.data(as: Wedding.self)
                }
            } catch {
                self.errorMessage = "Düğünler çözümlenemedi: \(error.localizedDescription)"
            }
        }
    }
    
    func fetchVillages() {
        FirestoreService.shared.fetchVillages { [weak self] result in
            if case .success(let fetched) = result {
                DispatchQueue.main.async {
                    self?.villages = fetched
                }
            }
        }
    }
    
    // MARK: - Dashboard Stats
    
    var totalWeddingsCount: Int {
        allWeddings.count
    }
    
    var pendingWeddingsCount: Int {
        allWeddings.filter { $0.status == .pending }.count
    }
    
    var upcomingWeddingsCount: Int {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        return allWeddings.filter { $0.status == .approved && $0.date >= todayStart }.count
    }
    
    var totalVillagesCount: Int {
        villages.count
    }
    
    var currentMonthWeddingsCount: Int {
        let calendar = Calendar.current
        let now = Date()
        let currentComponents = calendar.dateComponents([.year, .month], from: now)
        
        return allWeddings.filter { wedding in
            let weddingComponents = calendar.dateComponents([.year, .month], from: wedding.date)
            return weddingComponents.year == currentComponents.year && weddingComponents.month == currentComponents.month
        }.count
    }
    
    var pendingWeddings: [Wedding] {
        allWeddings.filter { $0.status == .pending }
    }
    
    var approvedWeddings: [Wedding] {
        allWeddings.filter { $0.status == .approved }
    }
    
    var otherWeddings: [Wedding] {
        allWeddings.filter { $0.status == .rejected || $0.status == .cancelled }
    }
    
    // MARK: - Admin Actions
    
    func approveWedding(id: String) {
        isLoading = true
        FirestoreService.shared.updateWeddingStatus(weddingId: id, status: .approved) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .failure(let error) = result {
                    self?.errorMessage = "Onaylanamadı: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func rejectWedding(id: String) {
        isLoading = true
        FirestoreService.shared.updateWeddingStatus(weddingId: id, status: .rejected) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .failure(let error) = result {
                    self?.errorMessage = "Reddedilemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func cancelWedding(id: String) {
        isLoading = true
        FirestoreService.shared.updateWeddingStatus(weddingId: id, status: .cancelled) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .failure(let error) = result {
                    self?.errorMessage = "İptal edilemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func deleteWedding(id: String) {
        isLoading = true
        FirestoreService.shared.deleteWedding(weddingId: id) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                if case .failure(let error) = result {
                    self?.errorMessage = "Silinemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func villageName(for villageId: String) -> String {
        return villages.first(where: { $0.id == villageId })?.name ?? "Bilinmeyen Köy"
    }
    
    func villageLocalName(for villageId: String) -> String {
        return villages.first(where: { $0.id == villageId })?.localName ?? ""
    }
}
