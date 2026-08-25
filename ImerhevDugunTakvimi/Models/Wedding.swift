//
//  Wedding.swift
//  ImerhevDugunTakvimi
//

import Foundation
import FirebaseFirestore

enum WeddingStatus: String, Codable, CaseIterable {
    case pending
    case approved
    case rejected
    case cancelled
    
    var localizedString: String {
        switch self {
        case .pending: return "Onay Bekliyor"
        case .approved: return "Yayınlandı"
        case .rejected: return "Reddedildi"
        case .cancelled: return "İptal Edildi"
        }
    }
}

struct Wedding: Identifiable, Codable {
    @DocumentID var id: String?
    var title: String
    var relation: String // "Kendim", "Oğlum", "Kızım", "Kardeşim", "Yakınım", "Tanıdığım", "Diğer"
    var villageId: String
    var date: Date
    var time: Date
    var location: String
    var description: String?
    var createdBy: String
    var status: WeddingStatus
    var createdAt: Date
    var updatedAt: Date
    
    init(id: String? = nil,
         title: String,
         relation: String,
         villageId: String,
         date: Date,
         time: Date,
         location: String,
         description: String? = nil,
         createdBy: String,
         status: WeddingStatus = .pending,
         createdAt: Date = Date(),
         updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.relation = relation
        self.villageId = villageId
        self.date = date
        self.time = time
        self.location = location
        self.description = description
        self.createdBy = createdBy
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
