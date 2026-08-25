//
//  CalendarView.swift
//  ImerhevDugunTakvimi
//

import SwiftUI

struct CalendarView: View {
    @StateObject private var viewModel = CalendarViewModel()
    @State private var currentMonthDate = Date() // Used to track which month is displayed
    
    private let calendar = Calendar.current
    private let weekdays = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
    
    // Grid columns
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.creamOffWhite
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // Month Selector Header
                    HStack {
                        Button(action: previousMonth) {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.title2)
                                .foregroundColor(.forestGreen)
                        }
                        
                        Spacer()
                        
                        Text(monthYearString(from: currentMonthDate))
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.forestGreen)
                        
                        Spacer()
                        
                        Button(action: nextMonth) {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.title2)
                                .foregroundColor(.forestGreen)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // Calendar Grid Card
                    VStack(spacing: 12) {
                        // Weekdays
                        HStack {
                            ForEach(weekdays, id: \.self) { day in
                                Text(day)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.secondary)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        
                        Divider()
                        
                        // Days Grid
                        let days = generateDaysInMonth(for: currentMonthDate)
                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(days, id: \.self) { dateOpt in
                                if let date = dateOpt {
                                    dayCell(for: date)
                                } else {
                                    Text("")
                                        .frame(height: 40)
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 3)
                    .padding(.horizontal)
                    
                    // Selected Date Header
                    Text(selectedDateFormattedString)
                        .font(.headline)
                        .foregroundColor(.earthyClay)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                        .padding(.top, 4)
                    
                    // Weddings List for selected date
                    ScrollView {
                        VStack(spacing: 12) {
                            let dayWeddings = viewModel.weddingsForSelectedDate
                            
                            if dayWeddings.isEmpty {
                                VStack(spacing: 12) {
                                    Image(systemName: "calendar.badge.clock")
                                        .font(.system(size: 40))
                                        .foregroundColor(.sageGreen.opacity(0.6))
                                        .padding(.top, 20)
                                    Text("Bugün planlanmış düğün bulunmuyor.")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            } else {
                                ForEach(dayWeddings) { wedding in
                                    NavigationLink(destination: WeddingDetailView(wedding: wedding)) {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 6) {
                                                Text(wedding.title)
                                                    .font(.headline)
                                                    .foregroundColor(.forestGreen)
                                                
                                                HStack(spacing: 4) {
                                                    Image(systemName: "mappin.circle")
                                                        .font(.caption)
                                                        .foregroundColor(.sageGreen)
                                                    Text(viewModel.villageName(for: wedding.villageId))
                                                        .font(.subheadline)
                                                        .fontWeight(.medium)
                                                        .foregroundColor(.primary)
                                                    
                                                    let localName = viewModel.villageLocalName(for: wedding.villageId)
                                                    if !localName.isEmpty {
                                                        Text("—")
                                                            .font(.subheadline)
                                                            .foregroundColor(.gray)
                                                        Text(localName)
                                                            .font(.subheadline)
                                                            .italic()
                                                            .foregroundColor(.secondary)
                                                    }
                                                }
                                                
                                                HStack(spacing: 8) {
                                                    Label(formattedTime(for: wedding.time), systemImage: "clock")
                                                        .font(.caption)
                                                        .foregroundColor(.secondary)
                                                    Label(wedding.location, systemImage: "pin")
                                                        .font(.caption)
                                                        .foregroundColor(.secondary)
                                                }
                                            }
                                            Spacer()
                                            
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
                        }
                        .padding(.horizontal)
                    }
                }
            }
            .navigationTitle("Düğün Takvimi")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // Day Cell Builder
    @ViewBuilder
    private func dayCell(for date: Date) -> some View {
        let isSelected = calendar.isDate(date, inSameDayAs: viewModel.selectedDate)
        let isToday = calendar.isDateInToday(date)
        let weddingsCount = viewModel.weddingsCount(on: date)
        
        Button(action: {
            viewModel.selectedDate = date
        }) {
            VStack(spacing: 4) {
                Text("\(calendar.component(.day, from: date))")
                    .font(.body)
                    .fontWeight(isSelected ? .bold : (isToday ? .bold : .regular))
                    .foregroundColor(isSelected ? .white : (isToday ? .forestGreen : .primary))
                    .frame(width: 32, height: 32)
                    .background(
                        ZStack {
                            if isSelected {
                                Circle()
                                    .fill(Color.forestGreen)
                            } else if isToday {
                                Circle()
                                    .stroke(Color.forestGreen, lineWidth: 1.5)
                            }
                        }
                    )
                
                // Wedding indicator dots
                HStack(spacing: 2) {
                    if weddingsCount > 0 {
                        Circle()
                            .fill(isSelected ? Color.earthyClay : Color.forestGreen)
                            .frame(width: 5, height: 5)
                        
                        if weddingsCount > 1 {
                            Text("\(weddingsCount)")
                                .font(.system(size: 7))
                                .fontWeight(.bold)
                                .foregroundColor(isSelected ? .white : .forestGreen)
                        }
                    } else {
                        Spacer()
                            .frame(height: 5)
                    }
                }
            }
            .frame(height: 44)
        }
    }
    
    // MARK: - Calendar Calculation Helpers
    
    private func monthYearString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: date).capitalized
    }
    
    private var selectedDateFormattedString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy, EEEE"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: viewModel.selectedDate)
    }
    
    private func formattedTime(for time: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: time)
    }
    
    private func previousMonth() {
        if let newDate = calendar.date(byAdding: .month, value: -1, to: currentMonthDate) {
            currentMonthDate = newDate
        }
    }
    
    private func nextMonth() {
        if let newDate = calendar.date(byAdding: .month, value: 1, to: currentMonthDate) {
            currentMonthDate = newDate
        }
    }
    
    private func generateDaysInMonth(for date: Date) -> [Date?] {
        guard let monthRange = calendar.range(of: .day, in: .month, for: date),
              let firstOfMonth = calendar.date(from: calendar.dateComponents([.year, .month], from: date))
        else {
            return []
        }
        
        // Find weekday of first day of month (1 = Sunday, 2 = Monday, etc.)
        let weekdayOfFirst = calendar.component(.weekday, from: firstOfMonth)
        
        // Convert to 0-based offset starting from Monday (Monday = 0, ..., Sunday = 6)
        // E.g., if Sunday (1), offset is 6. If Monday (2), offset is 0.
        let mondayBasedOffset = (weekdayOfFirst + 5) % 7
        
        var days: [Date?] = Array(repeating: nil, count: mondayBasedOffset)
        
        for day in 1...monthRange.count {
            if let dateOfDay = calendar.date(byAdding: .day, value: day - 1, to: firstOfMonth) {
                days.append(dateOfDay)
            }
        }
        
        return days
    }
}

#Preview {
    CalendarView()
}
