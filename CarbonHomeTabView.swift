//
//  CarbonHomeTabView.swift
//  Carbonuxis
//
//  Home for the Personal flow once both pillars are onboarded. Waste will
//  join as a third tab when that module is built.
//

import SwiftUI

struct CarbonHomeTabView: View {
    let carbonResult: CarbonFootprintResult
    let waterResult: WaterFootprintResult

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
        }
        .tint(CarbonTokens.Color.carbon)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    CarbonHomeTabView(carbonResult: CarbonSampleData.asResult, waterResult: WaterSampleData.asResult)
}
