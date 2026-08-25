//
//  SettingsView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthService
    @State private var showLoginSheet = false
    @State private var showDashboardSheet = false
    
    // Login form fields
    @State private var email = ""
    @State private var password = ""
    @State private var loginError: String? = nil
    @State private var isLoggingIn = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.creamOffWhite
                    .ignoresSafeArea()
                
                List {
                    // App Logo & Description Section
                    Section {
                        VStack(spacing: 12) {
                            HStack {
                                Spacer()
                                Image(systemName: "calendar.circle.fill")
                                    .font(.system(size: 70))
                                    .foregroundColor(.forestGreen)
                                Spacer()
                            }
                            
                            Text("İMERHEV DÜĞÜN TAKVİMİ")
                                .font(.headline)
                                .fontWeight(.bold)
                                .foregroundColor(.forestGreen)
                            
                            Text("Bu uygulama Artvin'in Şavşat ilçesine bağlı İmerhev bölgesindeki 20 Gürcü köyü için ortak düğün takvimi hizmeti sağlamaktadır.")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.vertical, 8)
                    }
                    
                    // About region information
                    Section(header: Text("İmerhev Hakkında").foregroundColor(.forestGreen)) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Şavşat'ın kuzeydoğusunda yer alan İmerhev havzası, doğal güzellikleri ve zengin kültürel mirası ile bilinir. Bölgedeki Gürcü köyleri arasında akrabalık ve komşuluk bağları çok güçlüdür.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                            
                            Text("Düğün dönemlerinde tarihlerin çakışmasını önlemek ve herkesin katılımını kolaylaştırmak amacıyla bu dijital takvim hayata geçirilmiştir.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .lineSpacing(3)
                        }
                        .padding(.vertical, 4)
                    }
                    
                    // Admin Actions Section
                    Section(header: Text("Yönetici İşlemleri").foregroundColor(.forestGreen)) {
                        if authService.userRole == "admin" {
                            Button(action: { showDashboardSheet = true }) {
                                HStack {
                                    Image(systemName: "slider.horizontal.3")
                                        .foregroundColor(.forestGreen)
                                    Text("Yönetici Paneli")
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            
                            Button(action: { authService.signOut() }) {
                                HStack {
                                    Image(systemName: "power")
                                        .foregroundColor(.red)
                                    Text("Oturumu Kapat")
                                        .foregroundColor(.red)
                                }
                            }
                        } else {
                            Button(action: {
                                email = ""
                                password = ""
                                loginError = nil
                                showLoginSheet = true
                            }) {
                                HStack {
                                    Image(systemName: "lock.shield.fill")
                                        .foregroundColor(.forestGreen)
                                    Text("Yönetici Girişi")
                                        .foregroundColor(.forestGreen)
                                }
                            }
                        }
                    }
                    
                    // App Metadata
                    Section {
                        HStack {
                            Text("Sürüm")
                            Spacer()
                            Text("1.0.0 (MVP)")
                                .foregroundColor(.secondary)
                        }
                        .font(.footnote)
                    }
                }
                .listStyle(.insetGrouped)
            }
            .navigationTitle("Daha Fazla")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showLoginSheet) {
                adminLoginSheetView
            }
            .sheet(isPresented: $showDashboardSheet) {
                AdminDashboardView()
            }
        }
    }
    
    // MARK: - Login Sheet View
    
    private var adminLoginSheetView: some View {
        NavigationStack {
            Form {
                Section(header: Text("Yönetici Giriş Bilgileri").foregroundColor(.forestGreen)) {
                    TextField("E-posta adresi", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    SecureField("Şifre", text: $password)
                }
                
                if let err = loginError {
                    Section {
                        Text(err)
                            .foregroundColor(.red)
                            .font(.caption)
                    }
                }
                
                Button(action: handleLogin) {
                    if isLoggingIn {
                        HStack {
                            Spacer()
                            ProgressView()
                                .tint(.white)
                            Spacer()
                        }
                    } else {
                        Text("Giriş Yap")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                    }
                }
                .disabled(isLoggingIn || email.isEmpty || password.isEmpty)
                .listRowBackground(Color.forestGreen)
            }
            .navigationTitle("Yönetici Girişi")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Vazgeç") {
                        showLoginSheet = false
                    }
                    .foregroundColor(.forestGreen)
                }
            }
        }
    }
    
    private func handleLogin() {
        isLoggingIn = true
        loginError = nil
        
        authService.signInAsAdmin(email: email, password: password) { success in
            isLoggingIn = false
            if success {
                showLoginSheet = false
                // Auto trigger dashboard screen
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    showDashboardSheet = true
                }
            } else {
                loginError = authService.errorMessage ?? "Giriş yapılamadı. Bilgilerinizi kontrol edin."
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(AuthService.shared)
}
