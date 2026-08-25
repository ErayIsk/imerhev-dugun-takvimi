//
//  CalendarManager.swift
//  ImerhevDugunTakvimi
//

import Foundation
import EventKit

class CalendarManager {
    static let shared = CalendarManager()
    private let eventStore = EKEventStore()
    
    private init() {}
    
    func addWeddingToCalendar(title: String, date: Date, time: Date, location: String, description: String?, completion: @escaping (Bool, String?) -> Void) {
        // Request write-only or full access to calendar
        if #available(iOS 17.0, *) {
            eventStore.requestWriteOnlyAccessToEvents { [weak self] granted, error in
                guard let self = self else { return }
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                if granted {
                    self.saveEvent(title: title, date: date, time: time, location: location, description: description, completion: completion)
                } else {
                    completion(false, "Takvim erişim izni verilmedi. Lütfen Ayarlar > İmerhev Düğün Takvimi bölümünden takvim iznini açın.")
                }
            }
        } else {
            // Fallback on earlier versions
            eventStore.requestAccess(to: .event) { [weak self] granted, error in
                guard let self = self else { return }
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                if granted {
                    self.saveEvent(title: title, date: date, time: time, location: location, description: description, completion: completion)
                } else {
                    completion(false, "Takvim erişim izni verilmedi. Lütfen Ayarlar > İmerhev Düğün Takvimi bölümünden takvim iznini açın.")
                }
            }
        }
    }
    
    private func saveEvent(title: String, date: Date, time: Date, location: String, description: String?, completion: @escaping (Bool, String?) -> Void) {
        // Combine date and time
        let calendar = Calendar.current
        
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
        
        var combinedComponents = DateComponents()
        combinedComponents.year = dateComponents.year
        combinedComponents.month = dateComponents.month
        combinedComponents.day = dateComponents.day
        combinedComponents.hour = timeComponents.hour
        combinedComponents.minute = timeComponents.minute
        
        guard let startEventDate = calendar.date(from: combinedComponents) else {
            completion(false, "Tarih ve saat birleştirilemedi.")
            return
        }
        
        // Assume wedding takes 4 hours
        let endEventDate = calendar.date(byAdding: .hour, value: 4, to: startEventDate) ?? startEventDate
        
        let event = EKEvent(eventStore: eventStore)
        event.title = "💍 \(title) Düğünü"
        event.startDate = startEventDate
        event.endDate = endEventDate
        event.location = location
        event.notes = description ?? ""
        event.calendar = eventStore.defaultCalendarForNewEvents
        
        do {
            try eventStore.save(event, span: .thisEvent)
            completion(true, nil)
        } catch {
            completion(false, "Takvime kaydedilemedi: \(error.localizedDescription)")
        }
    }
}
