//1-AppRootAndTheme
//  ActivityView.swift
//  Awzenha
//
//  Created by Layan Alsharif on 10/3/25.
//

import SwiftUI
import Firebase   // ✅ تفعيل فايربيس

struct PrimaryButton: View {
    var title: String
    var enabled: Bool = true
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.donegal(16))
                .foregroundColor(.white.opacity(enabled ? 1.0 : 0.85))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(enabled ? Color.themePurple : Color.themePurple.opacity(0.35))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.themePurple.opacity(0.35))
                )
        }
        .disabled(!enabled)
    }
}

// MARK: - Shared Models (Gender / Goal / Activity / Period)

enum Gender: String {
    case female
    case male
}

enum Goal: String {
    case weightLoss      = "Weight Loss"
    case weightGain      = "Weight Gain"
    case muscleBuilding  = "Muscle Building"
    case cutting         = "Cutting"
}

enum Activity: String, CaseIterable {
    case inactive          = "Inactive"
    case lightlyActive     = "Lightly Active"
    case moderatelyActive  = "Moderately Active"
    case veryActive        = "Very Active"
}

enum Period: String, CaseIterable {
    case weekly  = "Weekly"
    case monthly = "Monthly"
    case yearly  = "Yearly"
}

// MARK: - App start state
enum AppStartState {
    case auth        // (Login / Register / Verify)
    case onboarding  // Gender -> Goal -> Measures -> TargetWeight -> Activity
    case main        // Loading & MainTabView
}

// MARK: - Root
@main
struct AwzenhaApp: App {

    // ✅ تفعيل Firebase أول ما يشتغل التطبيق
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            AppStartRouter()
        }
    }
}

// MARK: - Router
struct AppStartRouter: View {
    @AppStorage("auth.isLoggedIn") private var isLoggedIn = false
    @AppStorage("user.onboardingDone") private var onboardingDone = false

    private var state: AppStartState {
        if !isLoggedIn { return .auth }
        if !onboardingDone { return .onboarding }
        return .main
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .auth:
            LoginView()          // من ملف التسجيل
        case .onboarding:
            GenderView()         // بداية شاشات المعلومات
        case .main:
            TabsLoadingView()    // بعده يفتح MainTabView
        }
    }

    var body: some View {
        Group {
            if #available(iOS 16.0, *) {
                NavigationStack {
                    content
                        .background(AppBG())
                }
            } else {
                NavigationView {
                    content
                        .background(AppBG())
                }
                .navigationViewStyle(StackNavigationViewStyle())
            }
        }
        .font(.appFont(.regular(16)))
//        .onAppear {
//            isLoggedIn = false
//            onboardingDone = false
//        }

    }
}

// MARK: - Colors
extension Color {
    static let themePurple = Color(red: 146/255, green: 95/255,  blue: 164/255)
    static let themeLight  = Color(red: 236/255, green: 224/255, blue: 244/255)

    static let ringBlue    = Color(red: 173/255, green: 219/255, blue: 255/255)
    static let ringPurple  = Color(red: 203/255, green: 168/255, blue: 233/255)
    static let ringGreen   = Color(red: 148/255, green: 227/255, blue: 200/255)
    static let ringInner   = Color(red: 213/255, green: 241/255, blue: 237/255)
}

// MARK: - Fonts
extension Font {
    static func donegal(_ size: CGFloat) -> Font {
        .custom("DonegalOne-Regular", size: size)
    }

    enum AppFontStyle {
        case title(CGFloat)
        case regular(CGFloat)
    }

    static func appFont(_ style: AppFontStyle) -> Font {
        switch style {
        case .


title(let size):
            return .custom("DonegalOne-Regular", size: size)
        case .regular(let size):
            return .custom("DonegalOne-Regular", size: size)
        }
    }
}

// MARK: - Background
struct AppBG: View {
    var body: some View {
        LinearGradient(colors: [.white, .themeLight],
                       startPoint: .top,
                       endPoint: .bottom)
            .ignoresSafeArea()
    }
}

// MARK: - Screen padding
extension View {
    func screenPadding() -> some View {
        self
            .padding(.top, 28)
            .padding(.horizontal, 22)
    }
}

// MARK: - TabBar style (يستخدم في MainTabView)
extension View {
    @ViewBuilder
    func applyTabBarStyle() -> some View {
        if #available(iOS 16.0, *) {
            self
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarBackground(Color.white, for: .tabBar)
                .toolbarColorScheme(.light, for: .tabBar)
        } else {
            self
        }
    }
}
