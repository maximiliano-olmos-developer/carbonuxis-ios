//
//  CarbonRootView.swift
//  Carbonuxis
//
//  Flow: Welcome (choose Personal/Business) → mode-specific questionnaire → dashboard.
//  Returning users skip straight past whatever they already completed, using
//  what's saved locally.
//
//  Persistence here is intentionally minimal (UserDefaults + JSON) so the
//  flow works end-to-end today. Swap CarbonProfileStore for a Firestore-backed
//  store (matching the ENODEUS pattern) once accounts exist.
//

import SwiftUI

struct CarbonRootView: View {
    @State private var mode: CarbonUserMode? = CarbonProfileStore.loadMode()
    @State private var savedPersonalProfile: UserCarbonProfile? = CarbonProfileStore.loadPersonal()
    @State private var savedCompanyProfile: CompanyCarbonProfile? = CarbonProfileStore.loadCompany()
    @State private var result: CarbonFootprintResult?

    var body: some View {
        Group {
            switch mode {
            case .none:
                CarbonWelcomeView { chosen in
                    CarbonProfileStore.saveMode(chosen)
                    withAnimation(.easeInOut(duration: 0.3)) {
                        mode = chosen
                    }
                }
                .transition(.opacity)

            case .personal:
                if let result {
                    CarbonDashboardView(result: result)
                        .transition(.opacity)
                } else {
                    CarbonQuestionnaireView { profile in
                        CarbonProfileStore.savePersonal(profile)
                        withAnimation(.easeInOut(duration: 0.3)) {
                            result = CarbonFootprintCalculator.calculate(profile)
                        }
                    }
                    .transition(.opacity)
                }

            case .business:
                if let result {
                    CarbonDashboardView(result: result)
                        .transition(.opacity)
                } else {
                    CarbonBusinessQuestionnaireView { profile in
                        CarbonProfileStore.saveCompany(profile)
                        withAnimation(.easeInOut(duration: 0.3)) {
                            result = CarbonBusinessFootprintCalculator.calculate(profile)
                        }
                    }
                    .transition(.opacity)
                }
            }
        }
        .onAppear {
            switch mode {
            case .personal:
                if let savedPersonalProfile {
                    result = CarbonFootprintCalculator.calculate(savedPersonalProfile)
                }
            case .business:
                if let savedCompanyProfile {
                    result = CarbonBusinessFootprintCalculator.calculate(savedCompanyProfile)
                }
            case .none:
                break
            }
        }
    }
}

// MARK: - Lightweight local persistence

private struct CarbonProfileStore {
    private static let personalKey = "carbonuxis.userProfile"
    private static let companyKey = "carbonuxis.companyProfile"
    private static let modeKey = "carbonuxis.userMode"

    static func savePersonal(_ profile: UserCarbonProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: personalKey)
    }

    static func loadPersonal() -> UserCarbonProfile? {
        guard let data = UserDefaults.standard.data(forKey: personalKey),
              let profile = try? JSONDecoder().decode(UserCarbonProfile.self, from: data) else {
            return nil
        }
        return profile
    }

    static func saveCompany(_ profile: CompanyCarbonProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: companyKey)
    }

    static func loadCompany() -> CompanyCarbonProfile? {
        guard let data = UserDefaults.standard.data(forKey: companyKey),
              let profile = try? JSONDecoder().decode(CompanyCarbonProfile.self, from: data) else {
            return nil
        }
        return profile
    }

    static func saveMode(_ mode: CarbonUserMode) {
        UserDefaults.standard.set(mode.rawValue, forKey: modeKey)
    }

    static func loadMode() -> CarbonUserMode? {
        guard let raw = UserDefaults.standard.string(forKey: modeKey) else { return nil }
        return CarbonUserMode(rawValue: raw)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: personalKey)
        UserDefaults.standard.removeObject(forKey: companyKey)
        UserDefaults.standard.removeObject(forKey: modeKey)
    }
}

#Preview {
    CarbonRootView()
}
