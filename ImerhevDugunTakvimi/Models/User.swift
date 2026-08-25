//
//  User.swift
//  ImerhevDugunTakvimi
//

import Foundation
import FirebaseFirestore

struct User: Identifiable, Codable {
    @DocumentID var id: String?
    var name: String?
    var role: String // "guest", "user", "admin"
    var createdAt: Date
    
    init(id: String? = nil, name: String? = nil, role: String = "guest", createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.role = role
        self.createdAt = createdAt
    }
}
