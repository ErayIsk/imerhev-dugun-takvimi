//
//  CalendarViewModel.swift
//  ImerhevDugunTakvimi
//

import Foundation
import Combine
import FirebaseFirestore

class CalendarViewModel: ObservableObject {
    @Published var allWeddings: [Wedding] = []
    @Published var selectedDate = Date()
    @Published var villageMap: [String: Village] = [:]
    
    private var listenerRegistration: ListenerRegistration?
    
    init() {
        fetchVillages()
        startListeningWeddings()
    }
    
    deinit {
        listenerRegistration?.remove()
    }
    
    func fetchVillages() {
        FirestoreService.shared.fetchVillages { [weak self] result in
            if case .success(let fetchedVillages) = result {
                DispatchQueue.main.async {
                    self?.villageMap = Dictionary(uniqueKeysWithValues: fetchedVillages.compactMap { village in
                        guard let id = village.id else { return nil }
                        return (id, village)
                    })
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
    
    var weddingsForSelectedDate: [Wedding] {
        let calendar = Calendar.current
        return allWeddings.filter { wedding in
            calendar.isDate(wedding.date, inSameDayAs: selectedDate)
        }
    }
    
    func weddingsCount(on date: Date) -> Int {
        let calendar = Calendar.current
        return allWeddings.filter { wedding in
            calendar.isDate(wedding.date, inSameDayAs: date)
        }.count
    }
    
    func villageName(for villageId: String) -> String {
        return villageMap[villageId]?.name ?? "Bilinmeyen Köy"
    }
    
    func villageLocalName(for villageId: String) -> String {
        return villageMap[villageId]?.localName ?? ""
    }
}
