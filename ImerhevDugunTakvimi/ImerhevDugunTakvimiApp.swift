//
//  ImerhevDugunTakvimiApp.swift
//  ImerhevDugunTakvimi
//
//  Created by ERAY on 19.08.2026.
//

import SwiftUI
import FirebaseCore

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct ImerhevDugunTakvimiApp: App {
    // Register App Delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    @StateObject private var authService = AuthService.shared
    
    var body: some Scene {
        WindowGroup {
            AppView()
                .environmentObject(authService)
                .onAppear {
                    // Triggers anonymous authentication on launch if user is not logged in
                    authService.signInAnonymously()
                    // Seed initial villages if they don't exist
                    FirestoreService.shared.seedVillagesIfNotExist()
                }
        }
    }
}
