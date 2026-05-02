//  2-AuthFlowView.swift
//  Awzenha
//
//  Created by Layan Alsharif on 10/3/25.
//
import SwiftUI

// MARK: - Login
struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var agreed = false
    @State private var goRegister = false

    @AppStorage("auth.isLoggedIn") private var isLoggedIn = false
    @AppStorage("user.onboardingDone") private var onboardingDone = false

    var body: some View {
        ZStack {
            AppBG()
            VStack(spacing: 24) {

                // مساحة من فوق عشان الكلام ما يطيح في التوب
                Spacer().frame(height: 60)

                Text("Welcome Back!")
                    .font(.appFont(.title(24)))
                    .foregroundColor(.themePurple)
                    .frame(maxWidth: .infinity, alignment: .leading)

                VStack(spacing: 16) {
                    AuthField(text: $email, placeholder: "Email", systemIcon: "envelope")
                    AuthSecureField(text: $password, placeholder: "Password", systemIcon: "lock")
                }

                HStack(spacing: 10) {
                    CheckBox(isOn: $agreed)
                    Text("Remember me")
                        .font(.appFont(.regular(14)))
                        .foregroundColor(.themePurple.opacity(0.85))
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                PrimaryButton(title: "Next",
                              enabled: !email.isEmpty && !password.isEmpty) {
                    isLoggedIn = true
                    onboardingDone = false
                }

                // التنقل للسجل من السطر اللي تحت
                Button {
                    goRegister = true
                } label: {
                    Text("Don't have an account? Sign up")
                        .font(.appFont(.regular(14)))
                        .foregroundColor(.themePurple)
                }
                .padding(.bottom, 12)

                NavigationLink("", destination: RegisterView(), isActive: $goRegister)
                    .hidden()
            }
            .screenPadding()
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Register
struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var fullName = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var agreed = false
    @State private var goVerify = false

    var body: some View {
        ZStack {
            AppBG()
            VStack(spacing: 20) {

                // بدال السهم: فقط مساحة من فوق
                Spacer().frame(height: 60)

                Text("Create your free account.")
                    .font(.appFont(.regular(16)))
                    .foregroundColor(.themePurple.opacity(0.9))

                VStack(spacing: 14) {
                    AuthField(text: $fullName,  placeholder: "Full name", systemIcon: "person")
                    AuthField(text: $email,     placeholder: "Valid email", systemIcon: "envelope")
                    AuthField(text: $phone,     placeholder: "Phone number", systemIcon: "phone")
                    AuthSecureField(text: $password, placeholder: "Strong password", systemIcon: "lock")
                }

                HStack(spacing: 10) {
                    CheckBox(isOn: $agreed)
                    Text("By creating an account you agree to our Terms & Conditions.")
                        .font(.appFont(.regular(12)))
                        .foregroundColor(.themePurple.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                PrimaryButton(title: "Next",
                              enabled: formValid) {
                    goVerify = true
                }
                .padding(.bottom, 18)

                // التنقل للّوغ إن من السطر اللي تحت
                Button {
                    dismiss()
                } label: {
                    Text("Already have an account? Log in")
                        .font(.appFont(.regular(14)))
                        .foregroundColor(.themePurple)
                }
                .padding(.bottom, 12)

                NavigationLink("", destination: VerificationView(emailForHint: email), isActive: $goVerify)
                    .hidden()
            }
            .screenPadding()
        }
        .navigationBarBackButtonHidden(true)
    }

    private var formValid: Bool {
        !fullName.isEmpty && !email.isEmpty && !phone.isEmpty && !password.isEmpty && agreed
    }
}

// MARK: - Verification
struct VerificationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var code = ""
    @State private var goNext = false

    @AppStorage("auth.isLoggedIn") private var isLoggedIn = false
    @AppStorage("user.onboardingDone") private var onboardingDone = false

    var emailForHint: String

    var body: some View {
        ZStack {
            AppBG()
            VStack(spacing: 22) {

                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.backward")
                            .foregroundColor(.themePurple)
                            .font(.title3)
                    }
                    Spacer()
                }

                Text("Enter the code sent to")
                    .font(.appFont(.regular(16)))
                    .foregroundColor(.themePurple)

                Text(emailForHint)
                    .font(.appFont(.regular(16)))
                    .foregroundColor(.themePurple.opacity(0.7))

                OTPBoxes(code: $code)

                Spacer()

                PrimaryButton(title: "Verify", enabled: code.count == 6) {
                    isLoggedIn = true
                    onboardingDone = false
                }
                .padding(.bottom, 12)
            }
            .screenPadding()
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - OTP Boxes
struct OTPBoxes: View {
    @Binding var code: String

    var body: some View {
        HStack(spacing: 12) {
            ForEach(0..<6, id: \.self) { index in
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.themePurple.opacity(0.35))
                    .frame(width: 44, height: 54)
                    .overlay(
                        Text(character(at: index))
                            .font(.appFont(.title(22)))
                            .foregroundColor(.themePurple)
                    )
            }
        }
        .onTapGesture {
            showKeyboard()
        }
    }

    private func character(at index: Int) -> String {
        if index < code.count {
            return String(code[code.index(code.startIndex, offsetBy: index)])
        }
        return ""
    }

    private func showKeyboard() {
        let keyWindow = UIApplication.shared.windows.first { $0.isKeyWindow }
        keyWindow?.endEditing(false)
    }
}

// MARK: - Fields
struct AuthField: View {
    @Binding var text: String
    var placeholder: String
    var systemIcon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemIcon)
                .foregroundColor(.themePurple.opacity(0.7))

            TextField(placeholder, text: $text)
                .font(.appFont(.regular(16)))
                .foregroundColor(.themePurple)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.themePurple.opacity(0.35))
        )
    }
}

struct AuthSecureField: View {
    @Binding var text: String
    var placeholder: String
    var systemIcon: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemIcon)
                .foregroundColor(.themePurple.opacity(0.7))

            SecureField(placeholder, text: $text)
                .font(.appFont(.regular(16)))
                .foregroundColor(.themePurple)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.themePurple.opacity(0.35))
        )
    }
}

// MARK: - CheckBox
struct CheckBox: View {
    @Binding var isOn: Bool

    var body: some View {
        Image(systemName: isOn ? "checkmark.square.fill" : "square")
            .font(.system(size: 18))
            .foregroundColor(.themePurple)
            .onTapGesture { isOn.toggle() }
    }
}
