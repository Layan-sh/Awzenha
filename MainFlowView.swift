//5-MainFlowView
//
//  ContentView.swift
//  Awzenha
//
//  Created by Layan Alsharif on 10/4/25.
//
import SwiftUI
import Foundation

// MARK: - Main Tabs + Home

// MARK: - Tabs Loading
struct TabsLoadingView: View {
    @State private var showTabs = false
    private let loadingDelay: Double = 0.3

    var body: some View {
        ZStack { AppBG()
            VStack {
                Spacer()
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Color.themePurple.opacity(0.35))
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.4))
                    )
                    .frame(width: 320, height: 120)
                    .overlay(
                        HStack(spacing: 16) {
                            ProgressView()
                                .scaleEffect(1.4)
                                .tint(.themePurple)
                            VStack(alignment: .leading) {
                                Text("Give us a")
                                Text("second,")
                                Text("champ!!")
                            }
                            .font(.donegal(18))
                            .foregroundColor(.themePurple)
                        }
                        .padding(.horizontal, 18)
                    )
                Spacer()
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + loadingDelay) {
                showTabs = true
            }
        }
        .fullScreenCover(isPresented: $showTabs) {
            MainTabView()
                .ignoresSafeArea()
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Main TabView
struct MainTabView: View {
    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.white
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    @State private var selected = 0

    var body: some View {
        TabView(selection: $selected) {
            NavigationView {
                HomeScreen1()
                    .navigationBarHidden(true)
            }
            .tabItem {
                Image(systemName: selected == 0 ? "house.fill" : "house")
                Text("Home")
            }
            .tag(0)

            NavigationView {
                StatisticsScreen2()
                    .navigationBarHidden(true)
            }
            .tabItem {
                Image(systemName: selected == 1 ? "chart.pie.fill" : "chart.pie")
                Text("Statistics")
            }
            .tag(1)

            // 👇 هنا التعديل
            NavigationView {
                ProfileView()
                    .navigationBarHidden(true)
            }
            .tabItem {
                Image(systemName: selected == 2 ? "person.fill" : "person")
                Text("Profile")
            }
            .tag(2)
        }
        .tint(.themePurple)
        .applyTabBarStyle()
    }
}

// MARK: - Home Screen
struct HomeScreen1: View {
    @AppStorage("user.heightCm") private var heightCm: Double = 0
    @AppStorage("user.weightKg") private var weightKg: Double = 0

    @State private var bmiValue: Double = 0.0
    
    // جديد: عشان التنقل من الكرت
    @State private var showCaloriesReview = false
    @State private var showBodyTracking  = false

    var body: some View {
        ZStack {
            AppBG()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    HStack {
                        CircleButton(icon: "square.grid.2x2")
                        Spacer()
                        CircleButton(icon: "ellipsis.bubble")
                        CircleButton(icon: "bell.badge")
                    }

                    Text("Home")
                        .font(.donegal(30))
                        .foregroundColor(.themePurple)

                    Text("Schedule")
                        .font(.donegal(20))
                        .foregroundColor(.themePurple)

                    WorkoutCard()

                    Text("Keep Track")
                        .foregroundColor(.themePurple)
                        .font(.donegal(20))

                    VStack(spacing: 12) {
                        BMICard(bmi: bmiValue)

                        // 🔥 كرت الكالوري الجديد
                        CalorieTrackerCard(
                            onReviewTapped: { showCaloriesReview = true },
                            onTrackingTapped: { showBodyTracking = true }
                        )

                        // Meals تبقى زي ما هي
                        KeepTrackCard(
                            title: "Meals",
                            lines: ["View"],
                            symbols: ["eye"],
                            lineSize: 14
                        )

                        // NavigationLinks مخفية
                        NavigationLink(
                            "",
                            destination: PersonalizedCaloriesView()
                                .navigationBarBackButtonHidden(true),
                            isActive: $showCaloriesReview
                        )
                        .hidden()

                        NavigationLink(
                            "",
                            destination: BodyMetricsEditView()
                                .navigationBarBackButtonHidden(true),
                            isActive: $showBodyTracking
                        )
                        .hidden()
                    }

                    Spacer().frame(height: 24)
                }
                .screenPadding()
            }
        }
        .navigationBarHidden(true)
        .onAppear { recalculateBMI() }
        .onChange(of: heightCm) { _ in recalculateBMI() }
        .onChange(of: weightKg) { _ in recalculateBMI() }
    }

    private func recalculateBMI() {
        guard heightCm > 0, weightKg > 0 else {
            bmiValue = 0
            return
        }
        let heightM = heightCm / 100
        let value = weightKg / (heightM * heightM)
        bmiValue = value
    }
}

// MARK: - Circle Button
struct CircleButton: View {
    var icon: String
    var body: some View {
        Image(systemName: icon)
            .foregroundColor(.gray)
            .frame(width: 42, height: 42)
            .background(Circle().fill(Color.white))
            .overlay(Circle().stroke(Color.black.opacity(0.08)))
    }
}

// MARK: - Workout Card
struct WorkoutCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color.themePurple.opacity(0.25), lineWidth: 1.4)
            )
            .frame(height: 150)
            .overlay(
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Workout")
                            .font(.donegal(24))
                            .foregroundColor(.themePurple)

                        Text("Today")
                            .font(.donegal(14))
                            .foregroundColor(.themePurple.opacity(0.85))

                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                Circle().fill(Color.themePurple).frame(width: 6, height: 6)
                                Text("Stretches").font(.donegal(14)).foregroundColor(.themePurple)
                            }
                            HStack(spacing: 8) {
                                Circle().fill(Color.themePurple).frame(width: 6, height: 6)
                                Text("Lower body").font(.donegal(14)).foregroundColor(.themePurple)
                            }
                        }
                    }

                    Spacer(minLength: 12)

                    Image("workoutIllustrationPic")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 92, height: 92)
                        .padding(.top, 6)
                }
                .padding(18)
            )
    }
}

// MARK: - KeepTrack Card
struct KeepTrackCard: View {
    var title: String
    var lines: [String]
    var symbols: [String]
    var lineSize: CGFloat = 14
    var titleSize: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(title)
                .foregroundColor(.themePurple)
                .font(.donegal(titleSize))
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(lines.indices, id: \.self) { i in
                HStack(spacing: 10) {
                    Image(systemName: symbols.indices.contains(i) ? symbols[i] : "eye")
                        .frame(width: 18)
                    Text(lines[i])
                        .font(.donegal(lineSize))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .foregroundColor(.themePurple.opacity(0.85))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color.white))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.themePurple.opacity(0.25), lineWidth: 1.4)
        )
    }
}

// MARK: - Calorie Tracker Card (Review + Tracking)
struct CalorieTrackerCard: View {
    var onReviewTapped: () -> Void
    var onTrackingTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Calorie Tracker")
                .foregroundColor(.themePurple)
                .font(.donegal(24))
                .frame(maxWidth: .infinity, alignment: .leading)

            // Review row
            Button(action: onReviewTapped) {
                HStack(spacing: 10) {
                    Image(systemName: "eye")
                        .frame(width: 18)
                    Text("Review")
                        .font(.donegal(14))
                    Spacer()
                }
                .foregroundColor(.themePurple.opacity(0.85))
            }
            .buttonStyle(.plain)

            // Tracking row
            Button(action: onTrackingTapped) {
                HStack(spacing: 10) {
                    Image(systemName: "target")
                        .frame(width: 18)
                    Text("Tracking")
                        .font(.donegal(14))
                    Spacer()
                }
                .foregroundColor(.themePurple.opacity(0.85))
            }
            .buttonStyle(.plain)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 24).fill(Color.white))
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.themePurple.opacity(0.25), lineWidth: 1.4)
        )
    }
}

// MARK: - BMI Card
struct BMICard: View {
    var bmi: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            // نفس عنوان الكرت الثاني
            Text("BMI")
                .foregroundColor(.themePurple)
                .font(.donegal(24))

            HStack(spacing: 10) {
                Image(systemName: "person.fill")   // بس أيقونة بسيطة، بدون خلفية
                    .foregroundColor(.themePurple.opacity(0.85))
                Text(bmiText)
                    .font(.donegal(18))            // نفس حجم "Review / Tracking"
                    .foregroundColor(.themePurple)
            }

            // Category
            HStack(spacing: 10) {
                Image(systemName: "tag")
                    .foregroundColor(.themePurple.opacity(0.85))
                Text("Category: \(categoryText)")
                    .font(.donegal(14))
                    .foregroundColor(.themePurple)
            }

            // Calculate
            HStack(spacing: 10) {
                Image(systemName: "percent")
                    .foregroundColor(.themePurple.opacity(0.85))
                Text("Calculate")
                    .font(.donegal(18))
                    .foregroundColor(.themePurple)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.themePurple.opacity(0.25), lineWidth: 1.4)
        )
    }

    private var bmiText: String {
        String(format: "%.2f", bmi)
    }

    private var categoryText: String {
        guard bmi > 0 else { return "Invalid response" }
        return BMICategory.from(bmi).title
    }
}


// MARK: - BMI Category
enum BMICategory {
    case underweight, normal, overweight, obese, unknown

    static func from(_ bmi: Double) -> BMICategory {
        switch bmi {
        case ..<18.5:    return .underweight
        case 18.5..<25:  return .normal
        case 25..<30:    return .overweight
        case 30...:      return .obese
        default:         return .unknown
        }
    }

    var title: String {
        switch self {
        case .underweight: return "Underweight"
        case .normal:      return "Normal"
        case .overweight:  return "Overweight"
        case .obese:       return "Obese"
        case .unknown:     return "Unknown"
        }
    }
}
