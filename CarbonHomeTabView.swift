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

    var body: some View {
        TabView {
            CarbonDashboardView(result: carbonResult)
                .tabItem {
                    Label("Carbon", systemImage: "leaf.fill")
                }

            WaterDashboardView(result: waterResult)
                .tabItem {
                    Label("Water", systemImage: "drop.fill")
                }

            WasteDashboardView(result: wasteResult)
                .tabItem {
                    Label("Waste", systemImage: "arrow.3.trianglepath")
                }
        }
        .tint(CarbonTokens.Color.carbon)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    CarbonHomeTabView(
        carbonResult: CarbonSampleData.asResult,
        waterResult: WaterSampleData.asResult,
        wasteResult: WasteSampleData.asResult
    )
}
