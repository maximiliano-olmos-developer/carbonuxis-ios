//
//  CarbonBusinessHomeTabView.swift
//  Carbonuxis
//

import SwiftUI

struct CarbonBusinessHomeTabView: View {
    let carbonResult: CarbonFootprintResult
    let waterResult: WaterFootprintResult
    let wasteResult: WasteFootprintResult
    var companyName: String? = nil
    var photoData: Data? = nil
    var onOpenSettings: (() -> Void)? = nil

    var body: some View {
        TabView {
            CarbonDashboardView(result: carbonResult, personName: companyName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Carbon", systemImage: "leaf.fill")
                }

            WaterDashboardView(result: waterResult, personName: companyName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Water", systemImage: "drop.fill")
                }

            WasteDashboardView(result: wasteResult, personName: companyName, photoData: photoData, onOpenSettings: onOpenSettings)
                .tabItem {
                    Label("Waste", systemImage: "arrow.3.trianglepath")
                }
        }
        .tint(CarbonTokens.Color.carbon)
        .preferredColorScheme(.light)
    }
}

#Preview {
    CarbonBusinessHomeTabView(
        carbonResult: CarbonSampleData.asResult,
        waterResult: WaterSampleData.asResult,
        wasteResult: WasteSampleData.asResult
    )
}
