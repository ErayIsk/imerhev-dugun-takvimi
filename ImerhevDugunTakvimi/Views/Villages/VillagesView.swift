//
//  VillagesView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct VillagesView: View {
    @StateObject private var viewModel = VillagesViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.creamOffWhite
                    .ignoresSafeArea()
                
                if viewModel.isLoading && viewModel.villages.isEmpty {
                    ProgressView("Köyler Yükleniyor...")
                        .tint(.forestGreen)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(viewModel.villages) { village in
                                NavigationLink(destination: VillageDetailView(village: village, viewModel: viewModel)) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 6) {
                                            Text(village.name)
                                                .font(.headline)
                                                .fontWeight(.bold)
                                                .foregroundColor(.forestGreen)
                                            
                                            Text(village.localName)
                                                .font(.subheadline)
                                                .italic()
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        // Badge count of weddings
                                        let count = viewModel.upcomingWeddingsCount(for: village.id ?? "")
                                        HStack(spacing: 4) {
                                            Image(systemName: "calendar")
                                                .foregroundColor(count > 0 ? .earthyClay : .gray)
                                            Text(count > 0 ? "Yaklaşan: \(count)" : "Düğün yok")
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundColor(count > 0 ? .earthyClay : .gray)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(count > 0 ? Color.softGreenBG : Color.gray.opacity(0.08))
                                        .cornerRadius(12)
                                        
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.gray)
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
                                .buttonStyle(PlainButtonStyle())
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
            .navigationTitle("Köyler")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// Detailed view for weddings in a selected village
struct VillageDetailView: View {
    let village: Village
    @ObservedObject var viewModel: VillagesViewModel
    
    var body: some View {
        ZStack {
            Color.creamOffWhite
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header Banner
                VStack(alignment: .center, spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.system(size: 40))
                        .foregroundColor(.white)
                    
                    Text(village.name)
                        .font(.largeTitle)
                        .fontWeight(.black)
                        .foregroundColor(.white)
                    
                    Text(village.localName)
                        .font(.title3)
                        .italic()
                        .foregroundColor(.white.opacity(0.9))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
                .background(
                    LinearGradient(gradient: Gradient(colors: [.forestGreen, .sageGreen]), startPoint: .top, endPoint: .bottom)
                )
                
                // Weddings List
                ScrollView {
                    VStack(spacing: 16) {
                        let villageWeddings = viewModel.weddingsForVillage(villageId: village.id ?? "")
                        
                        if villageWeddings.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "calendar.badge.clock")
                                    .font(.system(size: 50))
                                    .foregroundColor(.sageGreen.opacity(0.6))
                                    .padding(.top, 40)
                                Text("Bu köyde planlanmış yaklaşan düğün bulunmuyor.")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal)
                            }
                        } else {
                            Text("YAKLAŞAN DÜĞÜNLER")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.earthyClay)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.leading, 4)
                                .padding(.top, 16)
                            
                            ForEach(villageWeddings) { wedding in
                                NavigationLink(destination: WeddingDetailView(wedding: wedding)) {
                                    WeddingCard(
                                        wedding: wedding,
                                        villageName: village.name,
                                        villageLocalName: village.localName,
                                        dateString: viewModel.formattedDate(for: wedding.date),
                                        timeString: viewModel.formattedTime(for: wedding.time)
                                    )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    VillagesView()
}
