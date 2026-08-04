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

    @State private var isPickingReportType = false
    @State private var pdfURL: IdentifiableURL?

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
        .sheet(item: $pdfURL) { identifiable in
            ShareSheet(items: [identifiable.url])
        }
    }

    private func generateAndShare(_ type: CarbonReportType) {
        let data = CarbonReportGenerator.generate(type: type, result: result)
        let fileName = "Carbonuxis-\(type.rawValue.replacingOccurrences(of: " ", with: "-")).pdf"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try data.write(to: url)
            pdfURL = IdentifiableURL(url: url)
        } catch {
            // TODO: surface a user-facing error state if writing to disk fails
            print("Failed to write report PDF: \(error)")
        }
    }

    private var generateReportButton: some View {
        Button {
            isPickingReportType = true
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
        .sheet(isPresented: $isPickingReportType) {
            ReportTypePickerSheet { type in
                isPickingReportType = false
                generateAndShare(type)
            }
            .presentationDetents([.height(320)])
        }
    }
}

// MARK: - Identifiable wrapper for the generated PDF's temp file URL

private struct IdentifiableURL: Identifiable {
    let url: URL
    var id: URL { url }
}

// MARK: - Report type picker (bottom sheet)

private struct ReportTypePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (CarbonReportType) -> Void

    private let options: [(type: CarbonReportType, icon: String, subtitle: String)] = [
        (.executive, "chart.bar.doc.horizontal", "One-page summary for leadership"),
        (.technical,  "doc.text.magnifyingglass",  "Full methodology & calculations"),
        (.audit,      "checkmark.seal",            "ISO 14001 / GHG Protocol evidence"),
        (.esg,        "leaf",                      "CSRD-ready sustainability disclosure"),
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

            ForEach(options, id: \.type) { option in
                Button {
                    onSelect(option.type)
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: option.icon)
                            .font(.system(size: 18))
                            .foregroundStyle(CarbonTokens.Color.carbon)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.type.rawValue)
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

                if option.type != options.last?.type {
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
