//
//  CarbonDashboardView.swift
//  Carbonuxis
//
//  Home dashboard: Carbon Score -> Emissions Evolution -> Reduction Goal ->
//  Carbon Sources -> AI Insight -> Roadmap -> Generate Report.
//

import SwiftUI

struct CarbonDashboardView: View {
    var result: CarbonFootprintResult = CarbonSampleData.asResult
    var personName: String? = nil
    var photoData: Data? = nil
    var onOpenSettings: (() -> Void)? = nil

    @State private var pdfURL: IdentifiableURL?
    @State private var isShowingEmailVerify = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CarbonTokens.Metric.gridSpacing) {
                    CarbonScoreCard(score: result.score)
                    EmissionsEvolutionChart(points: result.emissions)
                    ReductionGoalCard(goal: result.goal)
                    CarbonSourcesChart(sources: result.sources)
                    AIInsightCard(insight: result.insight)
                    RoadmapTimelineCard(years: result.roadmap)

                    generateReportButton
                        .padding(.top, 4)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .background(CarbonTokens.Color.bg.ignoresSafeArea())
            .navigationTitle("Carbon Footprint")
            .toolbarBackground(CarbonTokens.Color.bg, for: .navigationBar)
            .toolbarColorScheme(.light, for: .navigationBar)
            .toolbar {
                if let onOpenSettings {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { onOpenSettings() } label: {
                            Image(systemName: "gearshape.fill")
                                .foregroundStyle(CarbonTokens.Color.textSecondary)
                        }
                    }
                }
            }
        }
        .preferredColorScheme(.light)
        .sheet(item: $pdfURL) { identifiable in
            ShareSheet(items: [identifiable.url])
        }
        .sheet(isPresented: $isShowingEmailVerify, onDismiss: {
            if !CarbonAuthService.isAnonymous {
                generateAndShare()
            }
        }) {
            CarbonEmailVerifyView()
        }
    }

    private var generateReportButton: some View {
        Button {
            if CarbonAuthService.isAnonymous {
                isShowingEmailVerify = true
            } else {
                generateAndShare()
            }
        } label: {
            HStack {
                Image(systemName: "doc.badge.arrow.up")
                Text("GENERATE REPORT")
                    .tracking(0.6)
            }
            .font(CarbonTokens.Font.sans(15, weight: .semibold))
            .foregroundStyle(CarbonTokens.Color.bg)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CarbonTokens.Color.carbon)
            )
        }
        .buttonStyle(.plain)
    }

    private func generateAndShare() {
        let (data, verification) = CarbonReportGenerator.generateCarbonReport(result: result, personName: personName, photoData: photoData)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(verification.code).pdf")
        do {
            try data.write(to: url)
            pdfURL = IdentifiableURL(url: url)
            Task {
                await ENODEUSReportVerificationService().register(verification, summary: [
                    "score": result.score.value,
                    "totalTons": result.totalTons,
                ])
            }
        } catch {
            #if DEBUG
            print("Failed to write Carbon report PDF: \(error)")
            #endif
        }
    }
}

#Preview {
    CarbonDashboardView()
}
