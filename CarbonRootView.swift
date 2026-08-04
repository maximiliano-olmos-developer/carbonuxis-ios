//
//  CarbonRootView.swift
//  Carbonuxis
//
//  Flow: Welcome (Personal/Business) → Personal: Carbon → Water → Waste
//  questionnaires → tabbed home (Carbon + Water + Waste). Business: company
//  questionnaire → dashboard. Returning users skip straight to whatever's
//  next using what's saved locally.
//
//  Persistence here is intentionally minimal (UserDefaults + JSON) so the
//  flow works end-to-end today. Swap CarbonProfileStore for a Firestore-backed
//  store (matching the ENODEUS pattern) once accounts exist.
//

import SwiftUI

struct CarbonRootView: View {
    @State private var mode: CarbonUserMode? = CarbonProfileStore.loadMode()

    @State private var savedPersonalProfile: UserCarbonProfile? = CarbonProfileStore.loadPersonal()
    @State private var savedWaterProfile: UserWaterProfile? = CarbonProfileStore.loadWater()
    @State private var savedWasteProfile: UserWasteProfile? = CarbonProfileStore.loadWaste()
    @State private var savedCompanyProfile: CompanyCarbonProfile? = CarbonProfileStore.loadCompany()

    // Personal flow: pillars resolve in order (carbon → water → waste), then
    // all three feed the tabbed home.
    @State private var carbonResult: CarbonFootprintResult?
    @State private var waterResult: WaterFootprintResult?
    @State private var wasteResult: WasteFootprintResult?

    // Business flow result
    @State private var businessResult: CarbonFootprintResult?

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
                personalFlow
                    .transition(.opacity)

            case .business:
                businessFlow
                    .transition(.opacity)
            }
        }
        .onAppear {
            switch mode {
            case .personal:
                if let savedPersonalProfile {
                    carbonResult = CarbonFootprintCalculator.calculate(savedPersonalProfile)
                }
                if let savedWaterProfile, let savedPersonalProfile {
                    waterResult = WaterFootprintCalculator.calculate(waterProfile: savedWaterProfile, carbonProfile: savedPersonalProfile)
                }
                if let savedWasteProfile {
                    wasteResult = WasteFootprintCalculator.calculate(savedWasteProfile)
                }
            case .business:
                if let savedCompanyProfile {
                    businessResult = CarbonBusinessFootprintCalculator.calculate(savedCompanyProfile)
                }
            case .none:
                break
            }
        }
    }

    // MARK: - Personal flow

    @ViewBuilder
    private var personalFlow: some View {
        if let carbonResult, let waterResult, let wasteResult {
            CarbonHomeTabView(carbonResult: carbonResult, waterResult: waterResult, wasteResult: wasteResult)
        } else if carbonResult != nil, waterResult != nil {
            // Carbon + water done, waste not yet.
            WasteQuestionnaireView { profile in
                CarbonProfileStore.saveWaste(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    wasteResult = WasteFootprintCalculator.calculate(profile)
                }
            }
        } else if carbonResult != nil {
            // Carbon done, water not yet.
            WaterQuestionnaireView { profile in
                CarbonProfileStore.saveWater(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    if let savedPersonalProfile {
                        waterResult = WaterFootprintCalculator.calculate(waterProfile: profile, carbonProfile: savedPersonalProfile)
                    }
                }
            }
        } else {
            CarbonQuestionnaireView { profile in
                CarbonProfileStore.savePersonal(profile)
                savedPersonalProfile = profile
                withAnimation(.easeInOut(duration: 0.3)) {
                    carbonResult = CarbonFootprintCalculator.calculate(profile)
                }
            }
        }
    }

    // MARK: - Business flow

    @ViewBuilder
    private var businessFlow: some View {
        if let businessResult {
            CarbonDashboardView(result: businessResult)
        } else {
            CarbonBusinessQuestionnaireView { profile in
                CarbonProfileStore.saveCompany(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    businessResult = CarbonBusinessFootprintCalculator.calculate(profile)
                }
            }
        }
    }
}

// MARK: - Lightweight local persistence

private struct CarbonProfileStore {
    private static let personalKey = "carbonuxis.userProfile"
    private static let waterKey = "carbonuxis.waterProfile"
    private static let wasteKey = "carbonuxis.wasteProfile"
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

    static func saveWater(_ profile: UserWaterProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: waterKey)
    }

    static func loadWater() -> UserWaterProfile? {
        guard let data = UserDefaults.standard.data(forKey: waterKey),
              let profile = try? JSONDecoder().decode(UserWaterProfile.self, from: data) else {
            return nil
        }
        return profile
    }

    static func saveWaste(_ profile: UserWasteProfile) {
        guard let data = try? JSONEncoder().encode(profile) else { return }
        UserDefaults.standard.set(data, forKey: wasteKey)
    }

    static func loadWaste() -> UserWasteProfile? {
        guard let data = UserDefaults.standard.data(forKey: wasteKey),
              let profile = try? JSONDecoder().decode(UserWasteProfile.self, from: data) else {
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
        UserDefaults.standard.removeObject(forKey: waterKey)
        UserDefaults.standard.removeObject(forKey: wasteKey)
        UserDefaults.standard.removeObject(forKey: companyKey)
        UserDefaults.standard.removeObject(forKey: modeKey)
    }
}

#Preview {
    CarbonRootView()
}
