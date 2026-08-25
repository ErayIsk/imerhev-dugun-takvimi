//
//  AppView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct AppView: View {
    @EnvironmentObject var authService: AuthService
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Ana Sayfa", systemImage: "house.fill")
                }
                .tag(0)
            
            CalendarView()
                .tabItem {
                    Label("Takvim", systemImage: "calendar")
                }
                .tag(1)
            
            VillagesView()
                .tabItem {
                    Label("Köyler", systemImage: "map.fill")
                }
                .tag(2)
            
            AddWeddingView {
                // When wedding is successfully added, we redirect to calendar or home
                selectedTab = 0
            }
            .tabItem {
                Label("Düğün Ekle", systemImage: "plus.circle.fill")
            }
            .tag(3)
            
            SettingsView()
                .tabItem {
                    Label("Daha Fazla", systemImage: "ellipsis.circle.fill")
                }
                .tag(4)
        }
        .tint(.forestGreen)
        .onAppear {
            // Setup TabBar appearance to be readable
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    AppView()
        .environmentObject(AuthService.shared)
}
