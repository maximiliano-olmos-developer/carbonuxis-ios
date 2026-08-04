//
//  CarbonDashboardView.swift
//  Carbonuxis
//
//  Home dashboard: Carbon Score → Emissions Evolution → Reduction Goal →
//  Carbon Sources → AI Insight → Roadmap → Generate Report.
//

import SwiftUI

struct CarbonDashboardView: View {
    /// Falls back to sample data only when no result is provided (e.g. previews).
    /// In the real flow this comes from CarbonFootprintCalculator.calculate(profile:).
    var result: CarbonFootprintResult = CarbonSampleData.asResult

    @State private var isGeneratingReport = false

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
            .navigationTitle("Carbonuxis")
            .toolbarBackground(CarbonTokens.Color.bg, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    private var generateReportButton: some View {
        Button {
            isGeneratingReport = true
            // TODO: hook into report generation pipeline (PDF exec / technical / audit / ESG)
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
        .sheet(isPresented: $isGeneratingReport) {
            ReportTypePickerSheet()
                .presentationDetents([.height(320)])
        }
    }
}

// MARK: - Report type picker (bottom sheet)

private struct ReportTypePickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let options: [(icon: String, title: String, subtitle: String)] = [
        ("chart.bar.doc.horizontal", "Executive PDF", "One-page summary for leadership"),
        ("doc.text.magnifyingglass",  "Technical Report", "Full methodology & calculations"),
        ("checkmark.seal",            "Audit Report", "ISO 14001 / GHG Protocol evidence"),
        ("leaf",                      "ESG Report", "CSRD-ready sustainability disclosure"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(CarbonTokens.Color.stroke)
                .frame(width: 36, height: 4)
                .padding(.top, 10)
                .padding(.bottom, 16)

            Text("GENERATE REPORT")
                .font(CarbonTokens.Font.cardTitle)
                .tracking(0.8)
                .foregroundStyle(CarbonTokens.Color.textSecondary)
                .padding(.bottom, 12)

            ForEach(options, id: \.title) { option in
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: option.icon)
                            .font(.system(size: 18))
                            .foregroundStyle(CarbonTokens.Color.carbon)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.title)
                                .font(CarbonTokens.Font.sans(15, weight: .medium))
                                .foregroundStyle(CarbonTokens.Color.textPrimary)
                            Text(option.subtitle)
                                .font(CarbonTokens.Font.caption)
                                .foregroundStyle(CarbonTokens.Color.textTertiary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(CarbonTokens.Color.textTertiary)
                    }
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)

                if option.title != options.last?.title {
                    Divider().background(CarbonTokens.Color.stroke)
                }
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .background(CarbonTokens.Color.surface.ignoresSafeArea())
        .presentationBackground(CarbonTokens.Color.surface)
    }
}

#Preview {
    CarbonDashboardView()
}
