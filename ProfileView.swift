//
//  7-ProfileView.swift
//  Awzenha
//
//  Created by Layan Alsharif on 11/27/25.
//
//
//  7-ProfileView.swift
//  Awzenha
//
//  Created by Layan Alsharif on 11/27/25.
//

import SwiftUI
import Firebase   // لو احتجنا لاحقاً Auth.signOut()

struct ProfileView: View {

    // MARK: - Stored user data (نفس الأونبوردنج / Edit Measurements)

    @AppStorage("user.gender") private var genderRaw: String = ""
    @AppStorage("user.age") private var age: Int = 0
    @AppStorage("user.heightCm") private var heightCm: Double = 0
    @AppStorage("user.weightKg") private var weightKg: Double = 0
    @AppStorage("user.goal") private var goalRaw: String = ""
    @AppStorage("user.activityLevel") private var activityRaw: String = Activity.inactive.rawValue

    // نفس التاريخ اللي يستخدمه BodyMetricsEditView
    @AppStorage("user.weightHistory") private var weightHistoryData: Data = Data()

    // لحالة الدخول
    @AppStorage("auth.isLoggedIn") private var isLoggedIn = false
    @AppStorage("user.onboardingDone") private var onboardingDone = false

    // MARK: - مشتقات من الداتا

    private var gender: Gender {
        Gender(rawValue: genderRaw) ?? .female
    }

    private var goal: Goal {
        Goal(rawValue: goalRaw) ?? .weightLoss
    }

    private var activityLevel: Activity {
        Activity(rawValue: activityRaw) ?? .inactive
    }

    // BMI
    private var bmiValue: Double {
        guard heightCm > 0, weightKg > 0 else { return 0 }
        let h = heightCm / 100.0
        return weightKg / (h * h)
    }

    private var bmiCategory: String {
        let v = bmiValue
        if v == 0 { return "--" }
        switch v {
        case ..<18.5: return "Underweight"
        case 18.5..<25: return "Normal"
        case 25..<30: return "Overweight"
        default: return "Obese"
        }
    }

    private var bmiDisplay: String {
        bmiValue == 0 ? "--" : String(format: "%.1f", bmiValue)
    }

    // Calories + Macros (حساب بسيط مبني على الوزن)
    private var dailyCalories: Int {
        calculateDailyCalories()
    }

    private var proteinGrams: Int {
        guard weightKg > 0 else { return 0 }
        return Int((1.6 * weightKg).rounded())
    }

    private var fatGrams: Int {
        guard weightKg > 0 else { return 0 }
        return Int((0.8 * weightKg).rounded())
    }

    private var carbsGrams: Int {
        let fromProtein = Double(proteinGrams) * 4
        let fromFat = Double(fatGrams) * 9
        let remaining = max(Double(dailyCalories) - fromProtein - fromFat, 0)
        return Int((remaining / 4).rounded())
    }

    // MARK: - Weight history (نفس اللي في Edit Measurements)

    private func loadHistory() -> [WeightEntry] {
        guard !weightHistoryData.isEmpty else { return [] }
        return (try? JSONDecoder().decode([WeightEntry].self, from: weightHistoryData)) ?? []
    }

    private var sortedHistory: [WeightEntry] {
        loadHistory().sorted { $0.date < $1.date }
    }

    private let historyDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MMM dd"
        return f
    }()

    private var lastWeightText: String {
        guard let last = sortedHistory.last else { return "—" }
        return String(format: "%.1f kg", last.weight)
    }

    private var lastUpdateDate: String {
        guard let last = sortedHistory.last else { return "—" }
        return historyDateFormatter.string(from: last.date)
    }

    private var weightChangeText: String {
        let list = sortedHistory
        guard let last = list.last else { return "—" }
        guard let prev = list.dropLast().last else { return "—" }

        let diff = last.weight - prev.weight
        if diff == 0 { return "No change since last entry" }

        let arrow = diff > 0 ? "↑" : "↓"
        return String(
            format: "%@ %.1f kg since last entry",
            arrow,
            abs(diff)
        )
    }

    // MARK: - Body

    var body: some View {
        ZStack {
            // خلفية التطبيق الموحدة
            AppBG()

            ScrollView {
                VStack(spacing: 18) {

                    // MARK: - Personal Info
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Personal Information")
                                .font(.appFont(.title(18)))
                            Spacer()
                            Button("Edit") {
                                // TODO: افتحي شاشة تعديل البيانات (لو حبّيتِ لاحقاً)
                            }
                            .font(.appFont(.regular(14)))
                            .foregroundColor(.themePurple)
                        }

                        ProfileRow(
                            title: "Age",
                            value: age > 0 ? "\(age) years" : "—"
                        )

                        ProfileRow(
                            title: "Gender",
                            value: genderRaw.isEmpty
                                ? "—"
                                : (gender == .female ? "Female" : "Male")
                        )

                        ProfileRow(
                            title: "Height",
                            value: heightCm > 0
                                ? String(format: "%.0f cm", heightCm)
                                : "—"
                        )

                        ProfileRow(
                            title: "Weight",
                            value: weightKg > 0
                                ? String(format: "%.1f kg", weightKg)
                                : "—"
                        )

                        ProfileRow(
                            title: "Activity level",
                            value: activityLevel.rawValue
                        )
                    }
                    .profileCard()

                    // MARK: - Health Summary
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Health Summary")
                                .font(.appFont(.title(18)))
                            Spacer()
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text("BMI")
                                .font(.appFont(.regular(13)))
                                .foregroundColor(.secondary)
                            Text("\(bmiDisplay) • \(bmiCategory)")
                                .font(.appFont(.title(18)))
                        }

                        Divider().padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Daily Calories")
                                .font(.appFont(.regular(13)))
                                .foregroundColor(.secondary)
                            Text("\(dailyCalories) kcal / day")
                                .font(.appFont(.title(18)))
                        }

                        HStack(spacing: 12) {
                            MacroChip(label: "Protein", value: "\(proteinGrams) g")
                            MacroChip(label: "Carbs", value: "\(carbsGrams) g")
                            MacroChip(label: "Fat", value: "\(fatGrams) g")
                        }
                        .padding(.top, 4)

                        Divider().padding(.vertical, 4)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Goal")
                                .font(.appFont(.regular(13)))
                                .foregroundColor(.secondary)
                            Text(goal.rawValue)
                                .font(.appFont(.regular(15)))
                        }

                        HStack(spacing: 10) {
                            // زر أوت لاين (ثانوي)
                            Button {
                                // TODO: تعيدي حساب السعرات لو حبيتي
                            } label: {
                                Text("Recalculate")
                                    .font(.appFont(.regular(14)))
                                    .foregroundColor(.themePurple)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(Color.themePurple.opacity(0.35), lineWidth: 1)
                                    )
                            }

                            // زر أساسي بنفس ستايل التطبيق
                            PrimaryButton(title: "Update goal") {
                                // TODO: التوجيه لشاشة تغيير الهدف
                            }
                        }
                        .padding(.top, 4)
                    }
                    .profileCard()

                    // MARK: - Progress Overview
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Progress Overview")
                                .font(.appFont(.title(18)))
                            Spacer()
                        }

                        ProfileRow(
                            title: "Last recorded weight",
                            value: lastWeightText
                        )

                        ProfileRow(
                            title: "Change",
                            value: weightChangeText
                        )

                        ProfileRow(
                            title: "Last update",
                            value: lastUpdateDate
                        )

                        Button {
                            // TODO: التنقل لشاشة الإحصائيات الحقيقية
                        } label: {
                            Text("View full statistics")
                                .font(.appFont(.regular(14)))
                                .foregroundColor(.themePurple)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                    }
                    .profileCard()

                    // MARK: - App Settings
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("App Settings")
                                .font(.appFont(.title(18)))
                            Spacer()
                        }

                        ButtonRow(title: "Notifications")
                        ButtonRow(title: "Reset data")
                        ButtonRow(title: "About Awzenha")
                        ButtonRow(title: "Version 1.0.0")
                    }
                    .profileCard()

                    // MARK: - Logout
                    Button {
                        handleLogout()
                    } label: {
                        Text("Log out")
                            .font(.appFont(.regular(15)))
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.red.opacity(0.35), lineWidth: 1)
                            )
                            .foregroundColor(.red)
                    }
                    .padding(.top, 4)

                }
                .screenPadding()
            }
        }
    }

    // MARK: - Logic

    private func calculateDailyCalories() -> Int {
        guard age > 0, heightCm > 0, weightKg > 0 else { return 0 }

        let ageDouble = Double(age)
        var bmr: Double

        if gender == .female {
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * ageDouble - 161
        } else {
            bmr = 10 * weightKg + 6.25 * heightCm - 5 * ageDouble + 5
        }

        let multiplier: Double
        switch activityLevel {
        case .inactive:         multiplier = 1.2
        case .lightlyActive:    multiplier = 1.375
        case .moderatelyActive: multiplier = 1.55
        case .veryActive:       multiplier = 1.725
        }

        let tdee = bmr * multiplier
        return Int(tdee.rounded())
    }

    private func handleLogout() {
        // ترجيع حالة التطبيق لأول ما يفتح
        isLoggedIn = false
        onboardingDone = false

        // تنظيف الداتا القديمة عشان المستخدم الجديد ما يشوف تاريخ اللي قبله
        let keys = [
            "user.gender",
            "user.age",
            "user.heightCm",
            "user.weightKg",
            "user.targetWeightKg",
            "user.goal",
            "user.activityLevel",
            "user.weightHistory",
            "user.id"
        ]
        let defaults = UserDefaults.standard
        keys.forEach { defaults.removeObject(forKey: $0) }
    }
}

// MARK: - Small helper views (نفس اللي عندك من قبل)

struct ProfileRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
                .font(.appFont(.regular(14)))
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.appFont(.regular(14)))
        }
    }
}

struct ButtonRow: View {
    let title: String

    var body: some View {
        HStack {
            Text(title)
                .font(.appFont(.regular(14)))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct MacroChip: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.appFont(.regular(11)))
                .foregroundColor(.secondary)
            Text(value)
                .font(.appFont(.regular(13)))
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.themePurple.opacity(0.08))
        )
    }
}

extension View {
    func profileCard() -> some View {
        self
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05),
                            radius: 8, x: 0, y: 4)
            )
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView()
            .background(AppBG())
    }
}
