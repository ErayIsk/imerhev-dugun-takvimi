//
//  WeddingCard.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct WeddingCard: View {
    let wedding: Wedding
    let villageName: String
    let villageLocalName: String
    let dateString: String
    let timeString: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Wedding Header / Names
            HStack {
                Text(wedding.title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.forestGreen)
                    .lineLimit(2)
                
                Spacer()
                
                // Ring Icon or decorative badge
                Image(systemName: "heart.circle.fill")
                    .font(.title)
                    .foregroundColor(.earthyClay)
            }
            
            Divider()
            
            // Grid of Details
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 10) {
                // Village Row
                GridRow {
                    HStack(spacing: 8) {
                        Image(systemName: "mappin.circle.fill")
                            .foregroundColor(.sageGreen)
                        Text("Köy:")
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    
                    HStack(spacing: 4) {
                        Text(villageName)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        if !villageLocalName.isEmpty {
                            Text("—")
                                .foregroundColor(.gray)
                            Text(villageLocalName)
                                .font(.subheadline)
                                .italic()
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                // Date Row
                GridRow {
                    HStack(spacing: 8) {
                        Image(systemName: "calendar")
                            .foregroundColor(.sageGreen)
                        Text("Tarih:")
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    
                    Text(dateString)
                        .foregroundColor(.primary)
                }
                
                // Time Row
                GridRow {
                    HStack(spacing: 8) {
                        Image(systemName: "clock")
                            .foregroundColor(.sageGreen)
                        Text("Saat:")
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    
                    Text(timeString)
                        .foregroundColor(.primary)
                }
                
                // Location Row
                GridRow {
                    HStack(spacing: 8) {
                        Image(systemName: "pin.fill")
                            .foregroundColor(.sageGreen)
                        Text("Mekan:")
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    
                    Text(wedding.location)
                        .foregroundColor(.primary)
                        .lineLimit(1)
                }
            }
            .font(.subheadline)
            
            // Description if exists
            if let desc = wedding.description, !desc.isEmpty {
                Text(desc)
                    .font(.caption)
                    .italic()
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
                    .lineLimit(2)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.softGreenBG, lineWidth: 1)
        )
    }
}
