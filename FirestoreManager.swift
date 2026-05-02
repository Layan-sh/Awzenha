//
//  4-FirestoreManager.swift
//  Awzenha
//
//  Created by Layan Alsharif on 11/16/25.
//

import Foundation
import FirebaseFirestore

class FirestoreManager {
    
    static let shared = FirestoreManager()
    private let db = Firestore.firestore()

    // إنشاء User ID ثابت للجهاز
    func getUserId() -> String {
        if let storedId = UserDefaults.standard.string(forKey: "user.id") {
            return storedId
        } else {
            let newId = UUID().uuidString
            UserDefaults.standard.set(newId, forKey: "user.id")
            return newId
        }
    }

    // حفظ بيانات المستخدم كاملة بعد الـ onboarding
    func saveUserData(
        gender: String,
        age: Int,
        heightCm: Int,
        weightKg: Int,
        targetWeightKg: Int,
        goal: String,
        activityLevel: String
    ) {
        let userId = getUserId()

        let data: [String: Any] = [
            "gender": gender,
            "age": age,
            "heightCm": heightCm,
            "weightKg": weightKg,
            "targetWeightKg": targetWeightKg,
            "goal": goal,
            "activityLevel": activityLevel,
            "onboardingDone": true,
            "updatedAt": Timestamp(date: Date())
        ]

        db.collection("users")
            .document(userId)
            .setData(data, merge: true) { error in
                if let error = error {
                    print(" Firestore ERROR: \(error)")
                } else {
                    print(" User data saved successfully in Firestore!")
                }
            }
    }
}
