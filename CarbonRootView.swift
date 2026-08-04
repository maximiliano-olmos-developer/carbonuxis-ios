//
//  CarbonRootView.swift
//  Carbonuxis
//
//  Entry point: first launch → questionnaire → dashboard with real data.
//  Returning users skip straight to the dashboard using the saved profile.
//
//  Persistence here is intentionally minimal (UserDefaults + JSON) so the
//  flow works end-to-end today. Swap CarbonProfileStore for a Firestore-backed
//  store (matching the ENODEUS pattern) once accounts exist.
//

import SwiftUI

struct CarbonRootView: View {
    @State private var savedProfile: UserCarbonProfile? = CarbonProfileStore.load()
    @State private var result: CarbonFootprintResult?

    var body: some View {
        Group {
            if let result {
                CarbonDashboardView(result: result)
                    .transition(.opacity)
            } else {
                CarbonQuestionnaireView { profile in
                    CarbonProfileStore.save(profile)
                    withAnimation(.easeInOut(duration: 0.3)) {
                        result = CarbonFootprintCalculator.calculate(profile)
                    }
                }
                .transition(.opacity)
            }
        }
        .onAppear {
            if let savedProfile {
                result = CarbonFootprintCalculator.calculate(savedProfile)
            }
        }
    }
}

// MARK: - Lightweight local persistence

private struct CarbonProfileStore {
    private static let key = "carbonuxis.userProfile"

    static func save(_ profile: UserCarbonProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    static func load() -> UserCarbonProfile? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let profile = try? JSONDecoder().decode(UserCarbonProfile.self, from: data) else {
            return nil
        }
        return profile
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

#Preview {
    CarbonRootView()
}
