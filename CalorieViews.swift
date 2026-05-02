//
//  CalorieViews.swift
//  Awzenha
//
//  Created by Layan Alsharif on 11/26/25.
//
//

import SwiftUI

// MARK: - Personalized Calories Screen (Review)

struct PersonalizedCaloriesView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("user.gender") private var genderRaw: String = ""
    @AppStorage("user.age") private var age: Int = 0
    @AppStorage("user.heightCm") private var heightCm: Double = 0
    @AppStorage("user.weightKg") private var weightKg: Double = 0
    @AppStorage("user.activityLevel") private var activityRaw: String = Activity.inactive.rawValue
    @AppStorage("user.goal") private var goalRaw: String = ""

    private var genderText: String {
        genderRaw.isEmpty ? "—" : genderRaw.lowercased()
    }

    private var ageText: String {
        age > 0 ? "\(age)" : "—"
    }

    private var weightText: String {
        weightKg > 0 ? String(format: "%.1f kg", weightKg) : "—"
    }

    private var activityText: String {
        activityRaw.isEmpty ? "—" : activityRaw
    }

    private var dailyCalories: Int {
        calculateDailyCalories()
    }

    private var proteinGrams: Int {
        Int((0.20 * Double(dailyCalories) / 4.0).rounded())
    }
    private var carbsGrams: Int {
        Int((0.50 * Double(dailyCalories) / 4.0).rounded())
    }
    private var fatGrams: Int {
        Int((0.30 * Double(dailyCalories) / 9.0).rounded())
    }

    var body: some View {
        ZStack {
            AppBG()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Back
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.backward")
                                .foregroundColor(.themePurple)
                                .font(.title3)
                        }
                        Spacer()
                    }

                    // Title
                    VStack(spacing: 4) {
                        Text("Personalized Calories")
                            .font(.donegal(22))
                            .foregroundColor(.themePurple)
                        Text("Based on your profile & goal")
                            .font(.donegal(14))
                            .foregroundColor(.themePurple.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity, alignment: .center)

                    Spacer().frame(height: 20)

                    // Inputs
                    Text("Your Inputs")
                        .font(.donegal(18))
                        .foregroundColor(.themePurple)

                    VStack(spacing: 12) {
                        HStack(spacing: 12) {
                            InputInfoCard(title: "Gender", value: genderText)
                            InputInfoCard(title: "Age", value: ageText)
                        }
                        HStack(spacing: 12) {
                            InputInfoCard(title: "Weight", value: weightText)
                            InputInfoCard(title: "Activity", value: activityText)
                        }
                    }

                    // Calories + Macros in one card
                    VStack(alignment: .leading, spacing: 12) {

                        Text("Daily Breakdown")
                            .font(.donegal(18))
                            .foregroundColor(.themePurple)

                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 24)
                                    .stroke(Color.themePurple.opacity(0.25), lineWidth: 1.4)
                            )
                            .frame(height: 240)
                            .overlay(
                                VStack(spacing: 24) {

                                    // Calories
                                    VStack(spacing: 6) {
                                        Text("\(dailyCalories)")
                                            .font(.donegal(32))
                                            .foregroundColor(.themePurple)
                                        Text("kcal / day")
                                            .font(.donegal(16))
                                            .foregroundColor(.themePurple.opacity(0.85))
                                    }

                                    // Macros inside
                                    HStack(spacing: 14) {
                                        MacroCardInside(title: "Protein", value: "\(proteinGrams) g")
                                        MacroCardInside(title: "Carbs", value: "\(carbsGrams) g")
                                        MacroCardInside(title: "Fat", value: "\(fatGrams) g")
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.bottom, 8)
                                }
                                .padding(.top, 20)
                            )
                    }

                    Spacer().frame(height: 24)
                }
                .screenPadding()
            }
        }
        .navigationBarBackButtonHidden(true)
    }

    // BMR + Activity
    private func calculateDailyCalories() -> Int {
        guard heightCm > 0, weightKg > 0, age > 0 else {
            return 0
        }

        let gender = Gender(rawValue: genderRaw) ?? .female
        let activity = Activity(rawValue: activityRaw) ?? .inactive

        let ageDouble = Double(age)
        let bmr: Double

        if gender == .female {
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * ageDouble - 161
        } else {
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * ageDouble + 5
        }

        let multiplier: Double
        switch activity {
        case .inactive:          multiplier = 1.2
        case .lightlyActive:     multiplier = 1.375
        case .moderatelyActive:  multiplier = 1.55
        case .veryActive:        multiplier = 1.725
        }

        let tdee = bmr * multiplier
        return Int(tdee.rounded())
    }
}

// MARK: - Small cards in "Your Inputs"

struct InputInfoCard: View {
    let title: String
    let value: String

    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.themePurple.opacity(0.18), lineWidth: 1)
            )
            .frame(height: 80)
            .overlay(
                VStack(spacing: 6) {
                    Text(title)
                        .font(.donegal(13))
                        .foregroundColor(.gray)
                    Text(value)
                        .font(.donegal(16))
                        .foregroundColor(.themePurple)
                }
            )
    }
}

// MARK: - Macro cards inside big calories card

struct MacroCardInside: View {
    let title: String
    let value: String

    var body: some View {
        RoundedRectangle(cornerRadius: 16)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.themePurple.opacity(0.20), lineWidth: 1)
            )
            .frame(height: 70)
            .overlay(
                VStack(spacing: 4) {
                    Text(title)
                        .font(.donegal(13))
                        .foregroundColor(.gray)
                    Text(value)
                        .font(.donegal(16))
                        .foregroundColor(.themePurple)
                }
            )
    }
}

// MARK: - Weight Entry Model

struct WeightEntry: Identifiable, Codable {
    let id: String
    let date: Date
    let weight: Double

    init(id: String = UUID().uuidString, date: Date, weight: Double) {
        self.id = id
        self.date = date
        self.weight = weight
    }
}

// MARK: - Body Metrics Tracking (Edit weight & height)

struct BodyMetricsEditView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("user.heightCm") private var heightCm: Double = 0
    @AppStorage("user.weightKg") private var weightKg: Double = 0

    // history stored as JSON in UserDefaults
    @AppStorage("user.weightHistory") private var weightHistoryData: Data = Data()

    @State private var weightText: String = ""
    @State private var heightText: String = ""

    @State private var hasEditedWeight = false
    @State private var hasEditedHeight = false

    private let historyLimit = 5   // عدد العناصر المعروضة في الكرت

    // MARK: - Helpers for history

    private func loadHistory() -> [WeightEntry] {
        guard !weightHistoryData.isEmpty else { return [] }
        return (try? JSONDecoder().decode([WeightEntry].self, from: weightHistoryData)) ?? []
    }

    private func saveHistory(_ list: [WeightEntry]) {
        weightHistoryData = (try? JSONEncoder().encode(list)) ?? Data()
    }

    private var sortedHistory: [WeightEntry] {
        loadHistory().sorted { $0.date < $1.date }
    }

    private var displayedHistory: [WeightEntry] {
        let reversed = sortedHistory.reversed()
        return Array(reversed.prefix(historyLimit))
    }

    private var hasMoreHistory: Bool {
        loadHistory().count > historyLimit
    }

    private let historyDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM dd"
        return f
    }()

    private func formatDate(_ date: Date) -> String {
        historyDateFormatter.string(from: date)
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            AppBG()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // زر الرجوع
                    HStack {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.backward")
                                .foregroundColor(.themePurple)
                                .font(.title3)
                        }
                        Spacer()
                    }

                    Text("Edit Measurements")
                        .font(.donegal(22))
                        .foregroundColor(.themePurple)

                    // Edit Weight
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Edit weight")
                            .font(.donegal(16))
                            .foregroundColor(.themePurple)

                        HStack(spacing: 10) {
                            TextField("e.g. 60.5 kg", text: $weightText)
                                .keyboardType(.decimalPad)
                                .font(.donegal(14))
                                .foregroundColor(hasEditedWeight ? .themePurple : .gray.opacity(0.7))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.themePurple.opacity(0.35))
                                )
                                .onTapGesture {
                                    if !hasEditedWeight {
                                        weightText = ""
                                        hasEditedWeight = true
                                    }
                                }

                            Button("Add") {
                                saveWeight()
                            }
                            .font(.donegal(14))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.themePurple)
                            )
                        }
                    }

                    // Edit Height
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Edit height")
                            .font(.donegal(16))
                            .foregroundColor(.themePurple)

                        HStack(spacing: 10) {
                            TextField("e.g. 160 cm", text: $heightText)
                                .keyboardType(.decimalPad)
                                .font(.donegal(14))
                                .foregroundColor(hasEditedHeight ? .themePurple : .gray.opacity(0.7))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 14)
                                        .stroke(Color.themePurple.opacity(0.35))
                                )
                                .onTapGesture {
                                    if !hasEditedHeight {
                                        heightText = ""
                                        hasEditedHeight = true
                                    }
                                }

                            Button("Add") {
                                saveHeight()
                            }
                            .font(.donegal(14))
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 14)
                                    .fill(Color.themePurple)
                            )
                        }
                    }

                    // Trend
                    Text("Trend")
                        .font(.donegal(18))
                        .foregroundColor(.themePurple)

                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.themePurple.opacity(0.15))
                        )
                        .frame(height: 180)
                        .overlay(
                            WeightTrendChart(entries: sortedHistory)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 14)
                        )

                    // History
                    Text("History")
                        .font(.donegal(18))
                        .foregroundColor(.themePurple)

                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.themePurple.opacity(0.15))
                        )
                        .frame(height: 150)
                        .overlay(
                            ScrollView {
                                VStack(spacing: 8) {
                                    if sortedHistory.isEmpty {
                                        Text("No entries yet")
                                            .font(.donegal(14))
                                            .foregroundColor(.gray)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(.top, 4)
                                    } else {
                                        // نعرض الأحدث فوق
                                        ForEach(sortedHistory.reversed()) { entry in
                                            HistoryRow(
                                                date: formatDate(entry.date),
                                                value: String(format: "%.1f kg", entry.weight)
                                            )
                                        }
                                    }
                                }
                                .padding(.vertical, 10)   // يهتم بالهامش من فوق وتحت
                                .padding(.horizontal, 16) // يهتم بالهامش يمين ويسار
                            }
                        )



                    Spacer().frame(height: 24)
                }
                .screenPadding()
            }
        }
        .onAppear(perform: fillCurrentValues)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Logic

    private func fillCurrentValues() {
        if weightKg > 0 {
            weightText = String(format: "%.1f kg", weightKg)
        } else {
            hasEditedWeight = true
        }

        if heightCm > 0 {
            heightText = String(format: "%.1f cm", heightCm)
        } else {
            hasEditedHeight = true
        }
    }

    private func saveWeight() {
        let clean = weightText
            .replacingOccurrences(of: "kg", with: "")
            .trimmingCharacters(in: .whitespaces)

        if let value = Double(clean) {
            // نحدّث الوزن الحالي
            weightKg = value

            // نضيفه للهستوري
            var history = loadHistory()
            history.append(WeightEntry(date: Date(), weight: value))
            saveHistory(history)
        }
    }

    private func saveHeight() {
        let clean = heightText
            .replacingOccurrences(of: "cm", with: "")
            .trimmingCharacters(in: .whitespaces)

        if let value = Double(clean) {
            heightCm = value
        }
    }
}

// MARK: - Weight Trend Chart (tap anywhere to select nearest point)

struct WeightTrendChart: View {
    let entries: [WeightEntry]

    @State private var selectedIndex: Int? = nil

    private let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM dd"
        return f
    }()

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let sorted = entries.sorted { $0.date < $1.date }

            ZStack {
                if sorted.count < 2 {
                    Text("Add more weight entries to see your progress.")
                        .font(.donegal(13))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
                } else {

                    let minW = sorted.map { $0.weight }.min() ?? 0
                    let maxW = sorted.map { $0.weight }.max() ?? 1
                    let range = max(maxW - minW, 1)

                    let stepX = size.width / CGFloat(max(sorted.count - 1, 1))
                    let chartHeight = size.height - 32 // شوية مساحة فوق وتحت

                    // الخط + النقاط
                    ZStack {
                        // الخط
                        Path { path in
                            for (i, entry) in sorted.enumerated() {
                                let x = CGFloat(i) * stepX
                                let yRatio = (entry.weight - minW) / range
                                let y = chartHeight * (1 - CGFloat(yRatio)) + 16

                                if i == 0 {
                                    path.move(to: CGPoint(x: x, y: y))
                                } else {
                                    path.addLine(to: CGPoint(x: x, y: y))
                                }
                            }
                        }
                        .stroke(Color.themePurple, lineWidth: 2)

                        // النقاط
                        ForEach(sorted.indices, id: \.self) { i in
                            let entry = sorted[i]
                            let x = CGFloat(i) * stepX
                            let yRatio = (entry.weight - minW) / range
                            let y = chartHeight * (1 - CGFloat(yRatio)) + 16

                            Circle()
                                .fill(Color.themePurple)
                                .frame(width: 10, height: 10)
                                .position(x: x, y: y)
                        }
                    }
                    .clipped()

                    // Tooltip للنقطة المختارة
                    if let idx = selectedIndex, sorted.indices.contains(idx) {
                        let entry = sorted[idx]
                        let xBase = CGFloat(idx) * stepX
                        let yRatio = (entry.weight - minW) / range
                        let yBase = chartHeight * (1 - CGFloat(yRatio)) + 16

                        let x = min(max(xBase, 50), size.width - 50)
                        let y = max(yBase - 26, 20)

                        VStack(spacing: 4) {
                            Text(String(format: "%.1f kg", entry.weight))
                                .font(.donegal(12))
                            Text(dateFormatter.string(from: entry.date))
                                .font(.donegal(11))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white)
                                .shadow(radius: 2)
                        )
                        .position(x: x, y: y)
                    }

                    // عناوين المحاور (ثابتة)
                    Text("Weight (kg)")
                        .font(.donegal(10))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, maxHeight: .infinity,
                               alignment: .topLeading)
                        .padding(4)
                        .allowsHitTesting(false)

                    Text("Date")
                        .font(.donegal(10))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, maxHeight: .infinity,
                               alignment: .bottomTrailing)
                        .padding(4)
                        .allowsHitTesting(false)

                    // طبقة لمس على كل المساحة البيضاء:
                    // نحسب أقرب نقطة أفقياً
                    Rectangle()
                        .fill(Color.clear)
                        .contentShape(Rectangle())
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onEnded { value in
                                    let xTap = min(max(value.location.x, 0), size.width)
                                    let indexFloat = xTap / max(stepX, 1)
                                    let idx = Int(round(indexFloat))
                                    if sorted.indices.contains(idx) {
                                        selectedIndex = idx
                                    }
                                }
                        )
                }
            }
        }
    }
}

// MARK: - History Row

struct HistoryRow: View {
    let date: String
    let value: String

    var body: some View {
        HStack {
            Text(date)
                .font(.donegal(14))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.donegal(14))
                .foregroundColor(.themePurple)
        }
    }
}
