//
//  ContentView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        AppView()
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService.shared)
}
