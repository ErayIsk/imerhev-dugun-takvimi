//
//  Village.swift
//  ImerhevDugunTakvimi
//

import Foundation
import FirebaseFirestore

struct Village: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var name: String
    var localName: String
    var isActive: Bool
    var createdAt: Date
    
    init(id: String? = nil, name: String, localName: String, isActive: Bool = true, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.localName = localName
        self.isActive = isActive
        self.createdAt = createdAt
    }
}
