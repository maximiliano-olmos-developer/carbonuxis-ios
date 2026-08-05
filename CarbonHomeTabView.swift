//
//  CarbonHomeTabView.swift
//  Carbonuxis
//
//  Home for the Personal flow once all three pillars are onboarded.
//

import SwiftUI

struct CarbonHomeTabView: View {
    let carbonResult: CarbonFootprintResult
    let waterResult: WaterFootprintResult
    let wasteResult: WasteFootprintResult
    var personName: String? = nil
    var photoData: Data? = nil
    var onOpenSettings: (() -> Void)? = nil

    var body: some View {
        TabView {
            CarbonDashboardView(result: carbonResult, personName: personName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Carbon", systemImage: "leaf.fill")
                }

            WaterDashboardView(result: waterResult, personName: personName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Water", systemImage: "drop.fill")
                }

            WasteDashboardView(result: wasteResult, personName: personName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Waste", systemImage: "arrow.3.trianglepath")
                }
        }
        .tint(CarbonTokens.Color.carbon)
        .preferredColorScheme(.light)
    }
}

#Preview {
    CarbonHomeTabView(
        carbonResult: CarbonSampleData.asResult,
        waterResult: WaterSampleData.asResult,
        wasteResult: WasteSampleData.asResult
    )
}
