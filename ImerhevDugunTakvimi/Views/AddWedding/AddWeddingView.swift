//
//  AddWeddingView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct AddWeddingView: View {
    var editingWedding: Wedding? = nil
    var onSuccess: () -> Void
    
    @StateObject private var viewModel = AddWeddingViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var showDuplicateAlert = false
    @State private var showSuccessAlert = false
    
    var isEditMode: Bool {
        editingWedding != nil
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Düğün Detayları").foregroundColor(.forestGreen)) {
                    // Title Field
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Düğün Sahibi / Gelin & Damat")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Örn: Ahmet & Ayşe Düğünü", text: $viewModel.title)
                            .font(.body)
                    }
                    
                    // Relation Picker
                    Picker("Bu Düğün Sizin Neyiniz?", selection: $viewModel.relation) {
                        ForEach(viewModel.relations, id: \.self) { rel in
                            Text(rel).tag(rel)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    // Village Picker
                    Picker("Köy Seçin", selection: $viewModel.selectedVillage) {
                        Text("Köy Seçiniz").tag(nil as Village?)
                        ForEach(viewModel.villages) { village in
                            Text("\(village.name) (\(village.localName))")
                                .tag(village as Village?)
                        }
                    }
                    .pickerStyle(.navigationLink)
                }
                
                Section(header: Text("Tarih ve Saat").foregroundColor(.forestGreen)) {
                    DatePicker("Tarih", selection: $viewModel.date, displayedComponents: [.date])
                        .environment(\.locale, Locale(identifier: "tr_TR"))
                    
                    DatePicker("Saat", selection: $viewModel.time, displayedComponents: [.hourAndMinute])
                        .environment(\.locale, Locale(identifier: "tr_TR"))
                }
                
                Section(header: Text("Yer ve Açıklama").foregroundColor(.forestGreen)) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Düğün Yeri / Mekan")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Örn: Balıklı Köyü Düğün Salonu", text: $viewModel.location)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Açıklama (İsteğe Bağlı)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextEditor(text: $viewModel.description)
                            .frame(minHeight: 80)
                    }
                }
                
                if let error = viewModel.errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.subheadline)
                    }
                }
                
                // Submit Button
                Section {
                    Button(action: handleSubmit) {
                        if viewModel.isLoading {
                            HStack {
                                Spacer()
                                ProgressView()
                                    .tint(.white)
                                Spacer()
                            }
                        } else {
                            Text(isEditMode ? "Değişiklikleri Kaydet" : "Düğün Ekle (Onaya Gönder)")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .listRowBackground(Color.forestGreen)
                    .disabled(viewModel.isLoading)
                }
                
                if !isEditMode {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Bilgilendirme", systemImage: "info.circle.fill")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.earthyClay)
                            
                            Text("Eklediğiniz düğün kaydı, kötüye kullanımı engellemek amacıyla yönetici onayından geçtikten sonra takvimde yayınlanacaktır.")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                                .lineSpacing(2)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .navigationTitle(isEditMode ? "Düğünü Düzenle" : "Düğün Ekle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isEditMode {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Vazgeç") {
                            dismiss()
                        }
                        .foregroundColor(.forestGreen)
                    }
                }
            }
            .onAppear(perform: initializeForm)
            .onChange(of: viewModel.isDuplicateWarning) { oldValue, newValue in
                if newValue {
                    showDuplicateAlert = true
                }
            }
            .alert("Kopya Düğün Uyarısı", isPresented: $showDuplicateAlert) {
                Button("İptal Et", role: .cancel) {
                    viewModel.isDuplicateWarning = false
                }
                Button("Yine de Kaydet", role: .destructive) {
                    viewModel.isDuplicateWarning = false
                    if isEditMode {
                        saveEditedWedding()
                    } else {
                        viewModel.checkDuplicateAndSubmit(force: true, completion: handleSuccess)
                    }
                }
            } message: {
                Text("Bu köyde ve aynı tarihte benzer isimde başka bir düğün kaydı bulundu. Yine de bu düğünü eklemek istiyor musunuz?")
            }
            .alert("Başarılı", isPresented: $showSuccessAlert) {
                Button("Tamam") {
                    onSuccess()
                    if isEditMode { dismiss() }
                }
            } message: {
                Text(isEditMode ? "Düğün başarıyla güncellendi." : "Düğün kaydınız başarıyla gönderildi. Yönetici onayının ardından yayınlanacaktır.")
            }
        }
    }
    
    private func initializeForm() {
        if let wedding = editingWedding {
            viewModel.title = wedding.title
            viewModel.relation = wedding.relation
            viewModel.date = wedding.date
            viewModel.time = wedding.time
            viewModel.location = wedding.location
            viewModel.description = wedding.description ?? ""
            
            // Look up matching village
            FirestoreService.shared.fetchVillages { result in
                if case .success(let list) = result {
                    viewModel.villages = list
                    viewModel.selectedVillage = list.first(where: { $0.id == wedding.villageId })
                }
            }
        }
    }
    
    private func handleSubmit() {
        if isEditMode {
            // Edit wedding mode: Validate then save
            if viewModel.validateForm() {
                saveEditedWedding()
            }
        } else {
            // Add wedding mode: Duplicate check then submit
            viewModel.checkDuplicateAndSubmit(completion: handleSuccess)
        }
    }
    
    private func saveEditedWedding() {
        guard let original = editingWedding, let village = viewModel.selectedVillage else { return }
        
        let updated = Wedding(
            id: original.id,
            title: viewModel.title,
            relation: viewModel.relation,
            villageId: village.id ?? "",
            date: viewModel.date,
            time: viewModel.time,
            location: viewModel.location,
            description: viewModel.description,
            createdBy: original.createdBy,
            status: original.status, // preserve original status, or reset to pending depending on business requirements
            createdAt: original.createdAt,
            updatedAt: Date()
        )
        
        viewModel.isLoading = true
        FirestoreService.shared.updateWedding(wedding: updated) { result in
            viewModel.isLoading = false
            switch result {
            case .success:
                showSuccessAlert = true
            case .failure(let error):
                viewModel.errorMessage = "Güncellenemedi: \(error.localizedDescription)"
            }
        }
    }
    
    private func handleSuccess() {
        showSuccessAlert = true
    }
}

#Preview {
    AddWeddingView {}
}
