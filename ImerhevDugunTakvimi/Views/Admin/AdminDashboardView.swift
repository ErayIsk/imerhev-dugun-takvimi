//
//  AdminDashboardView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct AdminDashboardView: View {
    @StateObject private var viewModel = AdminViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedSegment = 0 // 0: Onay Bekleyenler, 1: Tüm Düğünler, 2: Köy Yönetimi
    @State private var showAddVillageSheet = false
    @State private var newVillageName = ""
    @State private var newVillageLocalName = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.creamOffWhite
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Segmented Controller
                    Picker("Sekme Seçin", selection: $selectedSegment) {
                        Text("Bekleyenler (\(viewModel.pendingWeddingsCount))").tag(0)
                        Text("Tüm Düğünler").tag(1)
                        Text("Köyler").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .padding()
                    
                    if selectedSegment == 0 {
                        // Stat Summary & Pending list
                        pendingTab
                    } else if selectedSegment == 1 {
                        // General weddings list
                        allWeddingsTab
                    } else {
                        // Village management list
                        villagesTab
                    }
                }
            }
            .navigationTitle("Yönetici Paneli")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") {
                        dismiss()
                    }
                    .foregroundColor(.forestGreen)
                }
            }
            .sheet(isPresented: $showAddVillageSheet) {
                addVillageSheetView
            }
        }
    }
    
    // MARK: - Tabs UI
    
    private var pendingTab: some View {
        ScrollView {
            VStack(spacing: 16) {
                // Dashboard stats grid
                statsGrid
                
                Text("ONAY BEKLEYEN KAYITLAR")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.earthyClay)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 4)
                    .padding(.top, 8)
                
                let pending = viewModel.pendingWeddings
                if pending.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.sageGreen)
                            .padding(.top, 40)
                        Text("Onay bekleyen düğün kaydı bulunmuyor.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                } else {
                    ForEach(pending) { wedding in
                        pendingWeddingCard(for: wedding)
                    }
                }
            }
            .padding()
        }
    }
    
    private var allWeddingsTab: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.allWeddings) { wedding in
                    NavigationLink(destination: WeddingDetailView(wedding: wedding)) {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(wedding.title)
                                    .font(.headline)
                                    .foregroundColor(.forestGreen)
                                
                                Text("\(viewModel.villageName(for: wedding.villageId)) — \(formattedDate(wedding.date))")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            // Status Badge
                            Text(wedding.status.localizedString)
                                .font(.caption)
                                .fontWeight(.bold)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(statusColor(wedding.status).opacity(0.12))
                                .foregroundColor(statusColor(wedding.status))
                                .cornerRadius(8)
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(color: Color.black.opacity(0.01), radius: 4, x: 0, y: 2)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding()
        }
    }
    
    private var villagesTab: some View {
        VStack {
            HStack {
                Text("KÖY LİSTESİ (\(viewModel.totalVillagesCount))")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.earthyClay)
                Spacer()
                Button(action: { showAddVillageSheet = true }) {
                    Label("Köy Ekle", systemImage: "plus")
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.forestGreen)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding(.horizontal)
            .padding(.top, 10)
            
            List {
                ForEach(viewModel.villages) { village in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(village.name)
                                .fontWeight(.semibold)
                            Text(village.localName)
                                .font(.caption)
                                .italic()
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                        
                        // Active/Passive toggle check
                        Toggle(isOn: Binding(
                            get: { village.isActive },
                            set: { newValue in
                                var updated = village
                                updated.isActive = newValue
                                viewModel.isLoading = true
                                FirestoreService.shared.updateVillage(village: updated) { _ in
                                    viewModel.fetchVillages()
                                }
                            }
                        )) {
                            Text("")
                        }
                        .tint(.forestGreen)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }
    
    // MARK: - Subviews & Helpers
    
    private var statsGrid: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                statCard(title: "Toplam Düğün", value: "\(viewModel.totalWeddingsCount)", icon: "heart.fill", color: .forestGreen)
                statCard(title: "Bekleyenler", value: "\(viewModel.pendingWeddingsCount)", icon: "hourglass.badge.plus", color: .earthyClay)
            }
            GridRow {
                statCard(title: "Yaklaşanlar", value: "\(viewModel.upcomingWeddingsCount)", icon: "calendar", color: .sageGreen)
                statCard(title: "Bu Ay", value: "\(viewModel.currentMonthWeddingsCount)", icon: "clock.fill", color: .blue)
            }
        }
    }
    
    @ViewBuilder
    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.subheadline)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.01), radius: 4, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.softGreenBG, lineWidth: 1)
        )
    }
    
    @ViewBuilder
    private func pendingWeddingCard(for wedding: Wedding) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(wedding.title)
                    .font(.headline)
                    .foregroundColor(.forestGreen)
                Spacer()
                Text(wedding.relation)
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.softGreenBG)
                    .cornerRadius(6)
            }
            
            Divider()
            
            VStack(alignment: .leading, spacing: 6) {
                Label("\(viewModel.villageName(for: wedding.villageId)) (\(viewModel.villageLocalName(for: wedding.villageId)))", systemImage: "mappin.circle.fill")
                Label(formattedDate(wedding.date) + " - " + formattedTime(wedding.time), systemImage: "calendar")
                Label(wedding.location, systemImage: "pin.fill")
                if let desc = wedding.description, !desc.isEmpty {
                    Text("Açıklama: \(desc)")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding(.top, 4)
                }
            }
            .font(.subheadline)
            .foregroundColor(.secondary)
            
            Divider()
            
            // Actions Row
            HStack(spacing: 12) {
                Button(action: { viewModel.rejectWedding(id: wedding.id ?? "") }) {
                    Text("Reddet")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.08))
                        .cornerRadius(8)
                }
                
                NavigationLink(destination: AddWeddingView(editingWedding: wedding) {}) {
                    Text("Düzenle")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.blue.opacity(0.08))
                        .cornerRadius(8)
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: { viewModel.approveWedding(id: wedding.id ?? "") }) {
                    Text("Onayla")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.forestGreen)
                        .cornerRadius(8)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 3)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.softGreenBG, lineWidth: 1)
        )
    }
    
    private var addVillageSheetView: some View {
        NavigationStack {
            Form {
                Section(header: Text("Köy Detayları")) {
                    TextField("Türkçe Köy Adı", text: $newVillageName)
                    TextField("Gürcüce / Yerel Köy Adı", text: $newVillageLocalName)
                }
                
                Button("Köyü Ekle") {
                    if !newVillageName.isEmpty && !newVillageLocalName.isEmpty {
                        FirestoreService.shared.addVillage(name: newVillageName, localName: newVillageLocalName) { result in
                            if case .success = result {
                                viewModel.fetchVillages()
                                showAddVillageSheet = false
                                newVillageName = ""
                                newVillageLocalName = ""
                            }
                        }
                    }
                }
                .disabled(newVillageName.isEmpty || newVillageLocalName.isEmpty)
                .foregroundColor(.white)
                .listRowBackground(Color.forestGreen)
            }
            .navigationTitle("Yeni Köy Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Vazgeç") {
                        showAddVillageSheet = false
                    }
                    .foregroundColor(.forestGreen)
                }
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date)
    }
    
    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private func statusColor(_ status: WeddingStatus) -> Color {
        switch status {
        case .approved: return .forestGreen
        case .pending: return .earthyClay
        case .rejected: return .red
        case .cancelled: return .gray
        }
    }
}

#Preview {
    AdminDashboardView()
}
