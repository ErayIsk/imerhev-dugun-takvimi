//
//  VillagesViewModel.swift
//  ImerhevDugunTakvimi
//

import Foundation
import Combine
import FirebaseFirestore

class VillagesViewModel: ObservableObject {
    @Published var villages: [Village] = []
    @Published var allWeddings: [Wedding] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var listenerRegistration: ListenerRegistration?
    
    init() {
        fetchVillages()
        startListeningWeddings()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
    
    func fetchVillages() {
        isLoading = true
        FirestoreService.shared.fetchVillages { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let fetchedVillages):
                    self?.villages = fetchedVillages
                case .failure(let error):
                    self?.errorMessage = "Köyler yüklenemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func startListeningWeddings() {
        listenerRegistration?.remove()
        listenerRegistration = FirestoreService.shared.fetchWeddingsRealtime(status: .approved) { [weak self] result in
            if case .success(let fetchedWeddings) = result {
                DispatchQueue.main.async {
                    self?.allWeddings = fetchedWeddings
                }
            }
        }
    }
    
    func upcomingWeddingsCount(for villageId: String) -> Int {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        return allWeddings.filter { wedding in
            wedding.villageId == villageId && wedding.date >= todayStart
        }.count
    }
    
    func weddingsForVillage(villageId: String) -> [Wedding] {
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: Date())
        return allWeddings.filter { wedding in
            wedding.villageId == villageId && wedding.date >= todayStart
        }
    }
    
    func formattedDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
    
    func formattedTime(for time: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: time)
    }
}
