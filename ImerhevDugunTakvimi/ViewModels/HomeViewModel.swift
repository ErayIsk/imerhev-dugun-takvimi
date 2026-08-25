//
//  HomeViewModel.swift
//  ImerhevDugunTakvimi
//

import Foundation
import Combine
import FirebaseFirestore

class HomeViewModel: ObservableObject {
    @Published var allWeddings: [Wedding] = []
    @Published var villages: [Village] = []
    @Published var villageMap: [String: Village] = [:] // id -> Village mapping
    @Published var searchText = ""
    @Published var selectedVillageId: String? = nil
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var listenerRegistration: ListenerRegistration?
    private var cancellables = Set<AnyCancellable>()
    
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
                    self?.villageMap = Dictionary(uniqueKeysWithValues: fetchedVillages.compactMap { village in
                        guard let id = village.id else { return nil }
                        return (id, village)
                    })
                case .failure(let error):
                    self?.errorMessage = "Köyler yüklenemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func startListeningWeddings() {
        // Fetch approved weddings in realtime
        listenerRegistration?.remove()
        listenerRegistration = FirestoreService.shared.fetchWeddingsRealtime(status: .approved) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let fetchedWeddings):
                    self?.allWeddings = fetchedWeddings
                case .failure(let error):
                    self?.errorMessage = "Düğünler yüklenemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    // Filtered weddings computed property
    var filteredWeddings: [Wedding] {
        var list = allWeddings
        
        // Filter by village
        if let selectedVillageId = selectedVillageId {
            list = list.filter { $0.villageId == selectedVillageId }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            list = list.filter { wedding in
                let titleMatch = wedding.title.lowercased().contains(query)
                let locationMatch = wedding.location.lowercased().contains(query)
                
                // Village name match
                var villageMatch = false
                if let village = villageMap[wedding.villageId] {
                    villageMatch = village.name.lowercased().contains(query) ||
                                   village.localName.lowercased().contains(query)
                }
                
                // Date formatting check
                let formatter = DateFormatter()
                formatter.dateFormat = "dd MMMM yyyy"
                formatter.locale = Locale(identifier: "tr_TR")
                let dateString = formatter.string(from: wedding.date).lowercased()
                let dateMatch = dateString.contains(query)
                
                return titleMatch || locationMatch || villageMatch || dateMatch
            }
        }
        
        return list
    }
    
    // Get formatted date string for a wedding card
    func formattedDate(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
    
    // Get formatted time string for a wedding card
    func formattedTime(for time: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: time)
    }
    
    func villageName(for villageId: String) -> String {
        return villageMap[villageId]?.name ?? "Bilinmeyen Köy"
    }
    
    func villageLocalName(for villageId: String) -> String {
        return villageMap[villageId]?.localName ?? ""
    }
}
