//
//  AddWeddingViewModel.swift
//  ImerhevDugunTakvimi
//

import Foundation
import Combine
import FirebaseAuth

class AddWeddingViewModel: ObservableObject {
    @Published var title = ""
    @Published var relation = "Kendim"
    @Published var selectedVillage: Village? = nil
    @Published var date = Date()
    @Published var time = Date()
    @Published var location = ""
    @Published var description = ""
    
    @Published var villages: [Village] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isDuplicateWarning = false
    @Published var isSaved = false
    
    let relations = ["Kendim", "Oğlum", "Kızım", "Kardeşim", "Yakınım", "Tanıdığım", "Diğer"]
    
    init() {
        loadVillages()
    }
    
    func loadVillages() {
        isLoading = true
        FirestoreService.shared.fetchVillages { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success(let fetched):
                    self?.villages = fetched
                case .failure(let error):
                    self?.errorMessage = "Köyler yüklenemedi: \(error.localizedDescription)"
                }
            }
        }
    }
    
    func validateForm() -> Bool {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = "Lütfen düğün adını (gelin, damat veya aile) giriniz."
            return false
        }
        
        if selectedVillage == nil {
            errorMessage = "Lütfen köy seçimi yapınız."
            return false
        }
        
        if location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errorMessage = "Lütfen düğün yerini/mekanını giriniz."
            return false
        }
        
        errorMessage = nil
        return true
    }
    
    func checkDuplicateAndSubmit(force: Bool = false, completion: @escaping () -> Void) {
        guard validateForm(), let village = selectedVillage else { return }
        
        if force {
            saveWedding(completion: completion)
            return
        }
        
        isLoading = true
        FirestoreService.shared.checkDuplicateWedding(
            villageId: village.id ?? "",
            date: date,
            title: title
        ) { [weak self] isDuplicate in
            DispatchQueue.main.async {
                self?.isLoading = false
                if isDuplicate {
                    self?.isDuplicateWarning = true
                } else {
                    self?.saveWedding(completion: completion)
                }
            }
        }
    }
    
    private func saveWedding(completion: @escaping () -> Void) {
        guard let village = selectedVillage else { return }
        isLoading = true
        
        let creatorId = AuthService.shared.currentUser?.uid ?? "anonymous"
        
        let wedding = Wedding(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            relation: relation,
            villageId: village.id ?? "",
            date: date,
            time: time,
            location: location.trimmingCharacters(in: .whitespacesAndNewlines),
            description: description.trimmingCharacters(in: .whitespacesAndNewlines),
            createdBy: creatorId,
            status: .pending
        )
        
        FirestoreService.shared.addWedding(wedding: wedding) { [weak self] result in
            DispatchQueue.main.async {
                self?.isLoading = false
                switch result {
                case .success:
                    self?.isSaved = true
                    completion()
                case .failure(let error):
                    self?.errorMessage = "Düğün kaydedilemedi: \(error.localizedDescription)"
                }
            }
        }
    }
}
