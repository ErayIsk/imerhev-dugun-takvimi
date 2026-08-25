//
//  WeddingDetailView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct WeddingDetailView: View {
    let wedding: Wedding
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authService: AuthService
    
    @State private var village: Village? = nil
    @State private var calendarAlertMessage = ""
    @State private var showCalendarAlert = false
    @State private var isSavingToCalendar = false
    @State private var showAdminActionSheet = false
    @State private var showEditSheet = false
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy, EEEE"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: wedding.date)
    }
    
    private var formattedTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: wedding.time)
    }
    
    private var shareText: String {
        let villageStr = village != nil ? "\(village!.name) (\(village!.localName))" : "İmerhev Köyü"
        return """
        💍 \(wedding.title) Düğünü Daveti
        🏘 Köy: \(villageStr)
        📅 Tarih: \(formattedDate)
        🕐 Saat: \(formattedTime)
        📍 Mekan: \(wedding.location)
        
        \(wedding.description ?? "")
        
        İmerhev Düğün Takvimi uygulamasından gönderilmiştir.
        """
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header Image Placeholder / Natural Graphic
                ZStack(alignment: .bottomLeading) {
                    LinearGradient(gradient: Gradient(colors: [.forestGreen, .sageGreen]), startPoint: .topLeading, endPoint: .bottomTrailing)
                        .frame(height: 180)
                        .cornerRadius(20)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        // Badge representing relation
                        Text(wedding.relation)
                            .font(.caption)
                            .fontWeight(.bold)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        
                        Text(wedding.title)
                            .font(.title)
                            .fontWeight(.black)
                            .foregroundColor(.white)
                            .lineLimit(2)
                    }
                    .padding()
                }
                
                // Wedding Info Card
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.title2)
                            .foregroundColor(.sageGreen)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Köy")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            if let village = village {
                                HStack(spacing: 4) {
                                    Text(village.name)
                                        .font(.body)
                                        .fontWeight(.semibold)
                                    Text("—")
                                        .foregroundColor(.gray)
                                    Text(village.localName)
                                        .font(.body)
                                        .italic()
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                Text("Yükleniyor...")
                                    .font(.body)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    
                    Divider()
                    
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "calendar")
                            .font(.title2)
                            .foregroundColor(.sageGreen)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tarih")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formattedDate)
                                .font(.body)
                                .fontWeight(.semibold)
                        }
                    }
                    
                    Divider()
                    
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "clock")
                            .font(.title2)
                            .foregroundColor(.sageGreen)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Saat")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formattedTime)
                                .font(.body)
                                .fontWeight(.semibold)
                        }
                    }
                    
                    Divider()
                    
                    HStack(alignment: .top, spacing: 14) {
                        Image(systemName: "pin.fill")
                            .font(.title2)
                            .foregroundColor(.sageGreen)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Mekan / Konum")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(wedding.location)
                                .font(.body)
                                .fontWeight(.semibold)
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 3)
                
                // Description Section
                if let desc = wedding.description, !desc.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Açıklama")
                            .font(.headline)
                            .foregroundColor(.forestGreen)
                        
                        Text(desc)
                            .font(.body)
                            .foregroundColor(.primary)
                            .lineSpacing(4)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.softGreenBG)
                            .cornerRadius(12)
                    }
                }
                
                Spacer(minLength: 20)
                
                // Actions Buttons
                VStack(spacing: 12) {
                    // Save to calendar button
                    Button(action: addEventToCalendar) {
                        HStack {
                            if isSavingToCalendar {
                                ProgressView()
                                    .tint(.white)
                                    .padding(.trailing, 8)
                            } else {
                                Image(systemName: "calendar.badge.plus")
                            }
                            Text("Takvime Ekle")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.forestGreen)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .disabled(isSavingToCalendar)
                    
                    // Share Button
                    ShareLink(item: shareText) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Düğünü Paylaş")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .foregroundColor(.forestGreen)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.forestGreen, lineWidth: 1.5)
                        )
                    }
                }
            }
            .padding()
        }
        .background(Color.creamOffWhite)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if authService.userRole == "admin" {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAdminActionSheet = true }) {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.forestGreen)
                    }
                }
            }
        }
        .onAppear(perform: fetchVillageDetails)
        .alert(isPresented: $showCalendarAlert) {
            Alert(title: Text("Takvim"), message: Text(calendarAlertMessage), dismissButton: .default(Text("Tamam")))
        }
        .sheet(isPresented: $showEditSheet) {
            AddWeddingView(editingWedding: wedding) {
                dismiss() // close detail after editing
            }
        }
        .actionSheet(isPresented: $showAdminActionSheet) {
            ActionSheet(
                title: Text("Yönetici İşlemleri"),
                message: Text("Bu düğün kaydını yönetin."),
                buttons: [
                    .default(Text("Düzenle")) {
                        showEditSheet = true
                    },
                    .destructive(Text("Sil")) {
                        deleteWedding()
                    },
                    .cancel(Text("Vazgeç"))
                ]
            )
        }
    }
    
    private func fetchVillageDetails() {
        FirestoreService.shared.fetchVillages { result in
            if case .success(let villages) = result {
                self.village = villages.first(where: { $0.id == wedding.villageId })
            }
        }
    }
    
    private func addEventToCalendar() {
        isSavingToCalendar = true
        CalendarManager.shared.addWeddingToCalendar(
            title: wedding.title,
            date: wedding.date,
            time: wedding.time,
            location: wedding.location,
            description: wedding.description
        ) { success, error in
            DispatchQueue.main.async {
                self.isSavingToCalendar = false
                if success {
                    self.calendarAlertMessage = "Düğün başarıyla telefon takviminize eklendi."
                } else {
                    self.calendarAlertMessage = error ?? "Takvime eklenirken bir hata oluştu."
                }
                self.showCalendarAlert = true
            }
        }
    }
    
    private func deleteWedding() {
        guard let id = wedding.id else { return }
        FirestoreService.shared.deleteWedding(weddingId: id) { result in
            if case .success = result {
                dismiss()
            }
        }
    }
}

#Preview {
    WeddingDetailView(wedding: Wedding(
        title: "Ahmet & Ayşe",
        relation: "Kendim",
        villageId: "1",
        date: Date(),
        time: Date(),
        location: "Köy Meydanı",
        createdBy: "anonymous"
    ))
    .environmentObject(AuthService.shared)
}
