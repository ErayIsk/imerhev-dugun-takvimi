//
//  HomeView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background color
                Color.creamOffWhite
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("İMERHEV DÜĞÜN TAKVİMİ")
                            .font(.headline)
                            .fontWeight(.black)
                            .tracking(1.5)
                            .foregroundColor(.forestGreen)
                        
                        Text("İmerhev köylerindeki düğünlerden haberdar ol.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    
                    // Village Selector ScrollView (Pill Filters)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            // "Tüm Köyler" Button
                            Button(action: {
                                viewModel.selectedVillageId = nil
                            }) {
                                Text("Tüm Köyler")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(viewModel.selectedVillageId == nil ? Color.forestGreen : Color.white)
                                    .foregroundColor(viewModel.selectedVillageId == nil ? Color.white : Color.forestGreen)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.softGreenBG, lineWidth: 1)
                                    )
                            }
                            
                            // Village Buttons
                            ForEach(viewModel.villages) { village in
                                Button(action: {
                                    viewModel.selectedVillageId = village.id
                                }) {
                                    VStack(alignment: .center, spacing: 1) {
                                        Text(village.name)
                                            .font(.subheadline)
                                            .fontWeight(.medium)
                                        Text(village.localName)
                                            .font(.system(size: 9))
                                            .italic()
                                            .opacity(0.8)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(viewModel.selectedVillageId == village.id ? Color.forestGreen : Color.white)
                                    .foregroundColor(viewModel.selectedVillageId == village.id ? Color.white : Color.forestGreen)
                                    .cornerRadius(20)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(Color.softGreenBG, lineWidth: 1)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 8)
                    }
                    
                    if viewModel.isLoading && viewModel.allWeddings.isEmpty {
                        Spacer()
                        ProgressView("Düğünler Yükleniyor...")
                            .tint(.forestGreen)
                        Spacer()
                    } else {
                        // Weddings List
                        ScrollView {
                            LazyVStack(spacing: 16) {
                                let weddings = viewModel.filteredWeddings
                                
                                if weddings.isEmpty {
                                    // Empty State
                                    VStack(spacing: 16) {
                                        Image(systemName: "calendar.badge.exclamationmark")
                                            .font(.system(size: 60))
                                            .foregroundColor(.sageGreen)
                                            .padding(.top, 60)
                                        
                                        Text(viewModel.searchText.isEmpty ? "Yaklaşan düğün bulunamadı." : "Aramanızla eşleşen düğün bulunamadı.")
                                            .font(.headline)
                                            .foregroundColor(.secondary)
                                        
                                        Text("Düğününüzü eklemek için '+' sekmesini kullanabilirsiniz.")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                            .multilineTextAlignment(.center)
                                            .padding(.horizontal, 32)
                                    }
                                    .padding()
                                } else {
                                    // Group Weddings: This week vs Later
                                    let upcoming = groupWeddings(weddings)
                                    
                                    if !upcoming.thisWeek.isEmpty {
                                        weddingSection(title: "BU HAFTA İMERHEV'DE", weddings: upcoming.thisWeek)
                                    }
                                    
                                    if !upcoming.later.isEmpty {
                                        weddingSection(title: "YAKLAŞAN DÜĞÜNLER", weddings: upcoming.later)
                                    }
                                }
                            }
                            .padding()
                        }
                        .refreshable {
                            viewModel.fetchVillages()
                            viewModel.startListeningWeddings()
                        }
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Gelin/damat adı veya köy ara...")
        }
    }
    
    // Group helper
    private func groupWeddings(_ weddings: [Wedding]) -> (thisWeek: [Wedding], later: [Wedding]) {
        let calendar = Calendar.current
        let today = Date()
        
        // Find start and end of this week (from today to +7 days)
        guard let oneWeekLater = calendar.date(byAdding: .day, value: 7, to: today) else {
            return (weddings, [])
        }
        
        var thisWeek: [Wedding] = []
        var later: [Wedding] = []
        
        for wedding in weddings {
            if wedding.date >= today && wedding.date <= oneWeekLater {
                thisWeek.append(wedding)
            } else {
                later.append(wedding)
            }
        }
        
        return (thisWeek, later)
    }
    
    // UI Section Helper
    @ViewBuilder
    private func weddingSection(title: String, weddings: [Wedding]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.earthyClay)
                .tracking(1.2)
                .padding(.leading, 4)
            
            ForEach(weddings) { wedding in
                NavigationLink(destination: WeddingDetailView(wedding: wedding)) {
                    WeddingCard(
                        wedding: wedding,
                        villageName: viewModel.villageName(for: wedding.villageId),
                        villageLocalName: viewModel.villageLocalName(for: wedding.villageId),
                        dateString: viewModel.formattedDate(for: wedding.date),
                        timeString: viewModel.formattedTime(for: wedding.time)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.bottom, 10)
    }
}

#Preview {
    HomeView()
}
