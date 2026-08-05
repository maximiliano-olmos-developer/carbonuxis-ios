//
//  CarbonRootView.swift
//  Carbonuxis
//
//  Flow: Welcome (Personal/Business) -> Personal: Carbon -> Water -> Waste
//  questionnaires -> tabbed home. Business: company questionnaire -> tabbed
//  home (Carbon + Water + Waste, computed from the same questionnaire).
//  Returning users skip straight to whatever's next using what's saved
//  locally. A gear icon on every dashboard opens Settings, which can retake
//  any questionnaire, edit the profile name/photo, or switch account type.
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

    @State private var savedName: String = CarbonProfileStore.loadName() ?? ""
    @State private var savedPhotoData: Data? = CarbonProfileStore.loadPhoto()

    @State private var carbonResult: CarbonFootprintResult?
    @State private var waterResult: WaterFootprintResult?
    @State private var wasteResult: WasteFootprintResult?

    @State private var businessCarbonResult: CarbonFootprintResult?
    @State private var businessWaterResult: WaterFootprintResult?
    @State private var businessWasteResult: WasteFootprintResult?

    @State private var isShowingSettings = false
    @State private var isEditingProfile = false

    var body: some View {
        Group {
            switch mode {
            case .none:
                CarbonWelcomeView { chosen in
                    mode = chosen
                    CarbonProfileStore.saveMode(chosen)
                    syncResults()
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
        .onAppear { syncResults() }
        .sheet(isPresented: $isShowingSettings) {
            if let mode {
                CarbonSettingsView(
                    mode: mode,
                    onRetakeCarbon: retakeCarbon,
                    onRetakeWater: mode == .personal ? { retakeWater() } : nil,
                    onRetakeWaste: mode == .personal ? { retakeWaste() } : nil,
                    onRetakeCompany: mode == .business ? { retakeCompany() } : nil,
                    onSwitchMode: { switchMode(to: mode == .personal ? .business : .personal) },
                    onEditProfile: {
                        isShowingSettings = false
                        isEditingProfile = true
                    }
                )
            }
        }
        .sheet(isPresented: $isEditingProfile) {
            if let mode {
                CarbonProfileSetupView(mode: mode, initialName: savedName, initialPhotoData: savedPhotoData) { name, photoData in
                    savedName = name
                    savedPhotoData = photoData
                    CarbonProfileStore.saveName(name)
                    CarbonProfileStore.savePhoto(photoData)
                }
            }
        }
    }

    // MARK: - Personal flow

    @ViewBuilder
    private var personalFlow: some View {
        if let carbonResult, let waterResult, let wasteResult {
            CarbonHomeTabView(
                carbonResult: carbonResult,
                waterResult: waterResult,
                wasteResult: wasteResult,
                personName: savedName.isEmpty ? nil : savedName,
                photoData: savedPhotoData,
                onOpenSettings: { isShowingSettings = true }
            )
        } else if carbonResult != nil, waterResult != nil {
            WasteQuestionnaireView { profile in
                savedWasteProfile = profile
                CarbonProfileStore.saveWaste(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    wasteResult = WasteFootprintCalculator.calculate(profile)
                }
            }
        } else if carbonResult != nil {
            WaterQuestionnaireView { profile in
                savedWaterProfile = profile
                CarbonProfileStore.saveWater(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    if let savedPersonalProfile {
                        waterResult = WaterFootprintCalculator.calculate(waterProfile: profile, carbonProfile: savedPersonalProfile)
                    }
                }
            }
        } else {
            CarbonQuestionnaireView { profile in
                savedPersonalProfile = profile
                CarbonProfileStore.savePersonal(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    carbonResult = CarbonFootprintCalculator.calculate(profile)
                }
            }
        }
    }

    // MARK: - Business flow

    @ViewBuilder
    private var businessFlow: some View {
        if let businessCarbonResult, let businessWaterResult, let businessWasteResult {
            CarbonBusinessHomeTabView(
                carbonResult: businessCarbonResult,
                waterResult: businessWaterResult,
                wasteResult: businessWasteResult,
                companyName: savedName.isEmpty ? nil : savedName,
                photoData: savedPhotoData,
                onOpenSettings: { isShowingSettings = true }
            )
        } else {
            CarbonBusinessQuestionnaireView { profile in
                savedCompanyProfile = profile
                CarbonProfileStore.saveCompany(profile)
                withAnimation(.easeInOut(duration: 0.3)) {
                    computeBusinessResults(from: profile)
                }
            }
        }
    }

    private func computeBusinessResults(from profile: CompanyCarbonProfile) {
        businessCarbonResult = CarbonBusinessFootprintCalculator.calculate(profile)
        businessWaterResult = CarbonBusinessWaterWasteCalculator.calculateWater(profile)
        businessWasteResult = CarbonBusinessWaterWasteCalculator.calculateWaste(profile)
    }

    // MARK: - Settings actions

    private func retakeCarbon() {
        carbonResult = nil
        waterResult = nil
        savedPersonalProfile = nil
        savedWaterProfile = nil
        CarbonProfileStore.clearPersonal()
        CarbonProfileStore.clearWater()
    }

    private func retakeWater() {
        waterResult = nil
        savedWaterProfile = nil
        CarbonProfileStore.clearWater()
    }

    private func retakeWaste() {
        wasteResult = nil
        savedWasteProfile = nil
        CarbonProfileStore.clearWaste()
    }

    private func retakeCompany() {
        businessCarbonResult = nil
        businessWaterResult = nil
        businessWasteResult = nil
        savedCompanyProfile = nil
        CarbonProfileStore.clearCompany()
    }

    private func switchMode(to newMode: CarbonUserMode) {
        mode = newMode
        CarbonProfileStore.saveMode(newMode)
        syncResults()
    }

    private func syncResults() {
        switch mode {
        case .personal:
            carbonResult = savedPersonalProfile.map { CarbonFootprintCalculator.calculate($0) }
            if let savedWaterProfile, let savedPersonalProfile {
                waterResult = WaterFootprintCalculator.calculate(waterProfile: savedWaterProfile, carbonProfile: savedPersonalProfile)
            } else {
                waterResult = nil
            }
            wasteResult = savedWasteProfile.map { WasteFootprintCalculator.calculate($0) }
        case .business:
            if let savedCompanyProfile {
                computeBusinessResults(from: savedCompanyProfile)
            } else {
                businessCarbonResult = nil
                businessWaterResult = nil
                businessWasteResult = nil
            }
        case .none:
            break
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
    private static let nameKey = "carbonuxis.profileName"
    private static let photoKey = "carbonuxis.profilePhoto"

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

    static func clearPersonal() {
        UserDefaults.standard.removeObject(forKey: personalKey)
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

    static func clearWater() {
        UserDefaults.standard.removeObject(forKey: waterKey)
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

    static func clearWaste() {
        UserDefaults.standard.removeObject(forKey: wasteKey)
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

    static func clearCompany() {
        UserDefaults.standard.removeObject(forKey: companyKey)
    }

    static func saveMode(_ mode: CarbonUserMode) {
        UserDefaults.standard.set(mode.rawValue, forKey: modeKey)
    }

    static func loadMode() -> CarbonUserMode? {
        guard let raw = UserDefaults.standard.string(forKey: modeKey) else { return nil }
        return CarbonUserMode(rawValue: raw)
    }

    static func saveName(_ name: String) {
        UserDefaults.standard.set(name, forKey: nameKey)
    }

    static func loadName() -> String? {
        UserDefaults.standard.string(forKey: nameKey)
    }

    static func savePhoto(_ data: Data?) {
        let url = photoFileURL()
        if let data {
            try? data.write(to: url, options: .atomic)
            UserDefaults.standard.set(true, forKey: photoKey)
        } else {
            try? FileManager.default.removeItem(at: url)
            UserDefaults.standard.removeObject(forKey: photoKey)
        }
    }

    static func loadPhoto() -> Data? {
        guard UserDefaults.standard.bool(forKey: photoKey) else { return nil }
        return try? Data(contentsOf: photoFileURL())
    }

    /// Photos live in Documents (a real file), not UserDefaults - Apple
    /// explicitly discourages storing blobs of more than a few KB in the
    /// plist-backed UserDefaults store. Only a "photo exists" flag lives
    /// there now.
    private static func photoFileURL() -> URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("carbonuxis_profile_photo.jpg")
    }
}

#Preview {
    CarbonRootView()
}
