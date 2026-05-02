//6-OnboardingFlowView
//  AwzenhaApp.swift
//  Awzenha
//
//  Created by Layan Alsharif on 10/2/25.
//
import SwiftUI
import Firebase   // ✅ لاستخدام Firestore و Timestamp

// MARK: - Gender
struct GenderView: View {
    @State private var selected: Gender? = nil
    @State private var goNext = false

    var body: some View {
        ZStack { AppBG()
            VStack(spacing: 24) {
                Text("What's your gender?")
                    .font(.donegal(18))
                    .foregroundColor(.themePurple)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 18) {
                    Button {
                        selected = .female
                        UserDefaults.standard.set("female", forKey: "user.gender")
                    } label: {
                        GenderCard(title: "female", image: "femalePic", selected: selected == .female)
                    }

                    Button {
                        selected = .male
                        UserDefaults.standard.set("male", forKey: "user.gender")
                    } label: {
                        GenderCard(title: "male", image: "malePic", selected: selected == .male)
                    }
                }

                Spacer()

                NavigationLink(destination: GoalView(),
                               isActive: $goNext) { EmptyView() }.hidden()

                PrimaryButton(title: "Next", enabled: selected != nil) {
                    goNext = true
                }
                .opacity(selected == nil ? 0.4 : 1)
                .disabled(selected == nil)

                Spacer().frame(height: 12)
            }
            .screenPadding()
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 6) }
        .navigationBarHidden(true)
    }
}

struct GenderCard: View {
    var title: String
    var image: String
    var selected: Bool

    var body: some View {
        VStack(spacing: 10) {
            Image(image)
                .resizable()
                .scaledToFit()
                .frame(height: 90)
                .colorMultiply(selected ? .white : .themePurple)
            Text(title)
                .font(.donegal(18))
                .foregroundColor(selected ? .white : .themePurple)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(selected ? Color.themePurple : Color.clear)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.themePurple.opacity(0.35))
                )
        )
    }
}

// MARK: - Goal
struct GoalView: View {
    @Environment(\.presentationMode) private var presentation
    @State private var selected: Goal? = nil
    @State private var goNext = false

    var body: some View {
        ZStack { AppBG()
            VStack(spacing: 18) {
                HStack {
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.themePurple)
                    }
                    Spacer()
                }

                Text("What's your goal?")
                    .font(.donegal(18))
                    .foregroundColor(.themePurple)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 12) {
                    OptionButton(
                        title: "Weight Loss",
                        iconName: "weightLossPic",
                        isSelected: selected == .weightLoss
                    ) { selected = .weightLoss }

                    OptionButton(
                        title: "Weight Gain",
                        iconName: "weightGainPic",
                        isSelected: selected == .weightGain
                    ) { selected = .weightGain }

                    OptionButton(
                        title: "Muscle Building",
                        iconName: "muscleBuildingPic",
                        isSelected: selected == .muscleBuilding
                    ) { selected = .muscleBuilding }

                    OptionButton(
                        title: "Cutting",
                        iconName: "cuttingPic",
                        isSelected: selected == .cutting
                    ) { selected = .cutting }
                }

                Spacer()

                NavigationLink(destination: MeasuresView(),
                               isActive: $goNext) { EmptyView() }.hidden()

                PrimaryButton(title: "Next", enabled: selected != nil) {
                    if let selected {
                        UserDefaults.standard.set(selected.rawValue, forKey: "user.goal")
                    }
                    goNext = true
                }
            }
            .screenPadding()
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 6) }
        .navigationBarHidden(true)
    }
}

// MARK: - Measures (Age / Height / Weight)
struct MeasuresView: View {
    @Environment(\.presentationMode) private var presentation

    @State private var age: Int = 18
    @State private var height: Int = 165
    @State private var weight: Int = 60
    @State private var goNext: Bool = false

    @AppStorage("user.heightCm") private var storedHeightCm: Double = 0
    @AppStorage("user.weightKg") private var storedWeightKg: Double = 0

    var body: some View {
        ZStack { AppBG()
            VStack(spacing: 18) {
                HStack {
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.themePurple)
                    }
                    Spacer()
                }

                PlusMinusField(title: "Age",    value: $age,    unit: "year", range: 10...100)
                PlusMinusField(title: "Height", value: $height, unit: "cm",   range: 100...220)
                PlusMinusField(title: "Weight", value: $weight, unit: "kg",   range: 20...300)

                Spacer()

                NavigationLink(destination: TargetWeightView(),
                               isActive: $goNext) { EmptyView() }.hidden()

                PrimaryButton(title: "Next") {
                    // نحفظ البيانات
                    UserDefaults.standard.set(age, forKey: "user.age")
                    UserDefaults.standard.set(Double(height), forKey: "user.heightCm")
                    UserDefaults.standard.set(Double(weight), forKey: "user.weightKg")

                    storedHeightCm = Double(height)
                    storedWeightKg = Double(weight)

                    goNext = true
                }

                Spacer().frame(height: 4)
            }
            .screenPadding()
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 6) }
        .navigationBarHidden(true)
        .onAppear {
            if storedHeightCm > 0 { height = Int(storedHeightCm.rounded()) }
            if storedWeightKg > 0 { weight = Int(storedWeightKg.rounded()) }
        }
    }
}

// MARK: - Target Weight
struct TargetWeightView: View {
    @Environment(\.presentationMode) private var presentation
    @State private var target = 60
    @State private var goNext = false

    var body: some View {
        ZStack { AppBG()
            VStack(spacing: 18) {
                HStack {
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.themePurple)
                    }
                    Spacer()
                }

                Text("Your goal Weight")
                    .font(.donegal(18))
                    .foregroundColor(.themePurple)
                    .frame(maxWidth: .infinity, alignment: .leading)

                PlusMinusField(title: "", value: $target, unit: "kg", range: 30...250)

                Spacer()

                NavigationLink(destination: ActivityView(),
                               isActive: $goNext) { EmptyView() }.hidden()

                PrimaryButton(title: "Next") {
                    UserDefaults.standard.set(target, forKey: "user.targetWeightKg")
                    goNext = true
                }
            }
            .screenPadding()
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 6) }
        .navigationBarHidden(true)
    }
}

// MARK: - Activity
struct ActivityView: View {
    @Environment(\.presentationMode) private var presentation
    @State private var selected: Activity? = nil
    @State private var goNext = false
    @AppStorage("user.onboardingDone") private var onboardingDone = false

    var body: some View {
        ZStack { AppBG()
            VStack(spacing: 18) {
                HStack {
                    Button(action: { presentation.wrappedValue.dismiss() }) {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.themePurple)
                    }
                    Spacer()
                }

                Text("Activity level")
                    .font(.donegal(18))
                    .foregroundColor(.themePurple)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 12) {
                    ForEach(Activity.allCases, id: \.self) { act in
                        OptionButton(
                            title: act.rawValue,
                            iconName: nil,
                            isSelected: selected == act
                        ) {
                            selected = act
                        }
                    }
                }

                Spacer()

                NavigationLink(destination: TabsLoadingView(),
                               isActive: $goNext) { EmptyView() }.hidden()

                PrimaryButton(title: "Next", enabled: selected != nil) {
                    guard let selected = selected else { return }

                    UserDefaults.standard.set(selected.rawValue, forKey: "user.activityLevel")
                    onboardingDone = true   // خلصنا خطوات الـ onboarding

                    // ✅ جمع بيانات اليوزر من UserDefaults
                    let gender = UserDefaults.standard.string(forKey: "user.gender") ?? ""
                    let goal = UserDefaults.standard.string(forKey: "user.goal") ?? ""
                    let age = UserDefaults.standard.integer(forKey: "user.age")
                    let heightCm = UserDefaults.standard.double(forKey: "user.heightCm")
                    let weightKg = UserDefaults.standard.double(forKey: "user.weightKg")
                    let targetWeight = UserDefaults.standard.double(forKey: "user.targetWeightKg")

                    let data: [String: Any] = [
                        "gender": gender,
                        "goal": goal,
                        "age": age,
                        "heightCm": heightCm,
                        "weightKg": weightKg,
                        "targetWeightKg": targetWeight,
                        "activityLevel": selected.rawValue,
                        "onboardingDone": true,
                        "updatedAt": Timestamp(date: Date())
                    ]

                    // ✅ حفظ في Firestore تحت users
                    let db = Firestore.firestore()
                    db.collection("users").addDocument(data: data)
                    FirestoreManager.shared.saveUserData(
                        gender: UserDefaults.standard.string(forKey: "user.gender") ?? "",
                        age: UserDefaults.standard.integer(forKey: "user.age"),
                        heightCm: Int(UserDefaults.standard.double(forKey: "user.heightCm")),
                        weightKg: Int(UserDefaults.standard.double(forKey: "user.weightKg")),
                        targetWeightKg: Int(UserDefaults.standard.double(forKey: "user.targetWeightKg")),
                        goal: UserDefaults.standard.string(forKey: "user.goal") ?? "",
                        activityLevel: selected.rawValue
                    )

                    goNext = true
                }
            }
            .screenPadding()
        }
        .safeAreaInset(edge: .top) { Color.clear.frame(height: 6) }
        .navigationBarHidden(true)
    }
}

// MARK: - Reusable Views (OptionButton + PlusMinusField)
struct OptionButton: View {
    var title: String
    var iconName: String? = nil
    var isSelected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let iconName = iconName {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 22, height: 22)
                        .colorMultiply(isSelected ? .white : .themePurple)
                        .opacity(0.95)
                }
                Text(title)
                    .font(.donegal(16))
                    .foregroundColor(isSelected ? .white : .themePurple)
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(isSelected ? Color.themePurple : Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.themePurple.opacity(0.35))
                    )
            )
        }
    }
}

struct PlusMinusField: View {
    var title: String
    @Binding var value: Int
    var unit: String
    var range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !title.isEmpty {
                Text(title)
                    .font(.donegal(16))
                    .foregroundColor(.themePurple)
            }

            HStack {
                Button(action: { if value > range.lowerBound { value -= 1 } }) {
                    Image(systemName: "minus.circle")
                        .font(.title3)
                        .foregroundColor(.themePurple)
                }

                Spacer()

                Text("\(value)\(unit)")
                    .font(.donegal(16))
                    .foregroundColor(.themePurple)

                Spacer()

                Button(action: { if value < range.upperBound { value += 1 } }) {
                    Image(systemName: "plus.circle")
                        .font(.title3)
                        .foregroundColor(.themePurple)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.themePurple.opacity(0.35))
            )
        }
    }
}
