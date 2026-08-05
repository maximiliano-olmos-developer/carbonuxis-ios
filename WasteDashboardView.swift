//
//  WasteDashboardView.swift
//  Carbonuxis
//

import SwiftUI

struct WasteDashboardView: View {
    var result: WasteFootprintResult = WasteSampleData.asResult
    var personName: String? = nil
    var photoData: Data? = nil
    var onOpenSettings: (() -> Void)? = nil

    @State private var pdfURL: IdentifiableURL?
    @State private var isShowingEmailVerify = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CarbonTokens.Metric.gridSpacing) {
                    scoreCard
                    landfillCard
                    diversionCard
                    sourcesCard
                    AIInsightCard(insight: result.insight)
                    RoadmapTimelineCard(years: result.roadmap)

                    generateReportButton
                        .padding(.top, 4)
                }
                .padding(16)
                .padding(.bottom, 24)
            }
            .background(CarbonTokens.Color.bg.ignoresSafeArea())
            .navigationTitle("Waste Footprint")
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
                    .fill(CarbonTokens.Color.warn)
            )
        }
        .buttonStyle(.plain)
    }

    private func generateAndShare() {
        let (data, verification) = CarbonReportGenerator.generateWasteReport(result: result, personName: personName, photoData: photoData)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(verification.code).pdf")
        do {
            try data.write(to: url)
            pdfURL = IdentifiableURL(url: url)
            Task {
                await ENODEUSReportVerificationService().register(verification, summary: [
                    "score": result.score.value,
                    "landfillKgPerMonth": result.landfillKgPerMonth,
                ])
            }
        } catch {
            #if DEBUG
            print("Failed to write Waste report PDF: \(error)")
            #endif
        }
    }

    // MARK: - Score ring (amber variant, matches the "warn" status color as the waste accent)

    private var scoreCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 18) {
                CarbonCardHeader(title: "Waste Score")

                HStack(spacing: 24) {
                    ZStack {
                        Circle().stroke(CarbonTokens.Color.surfaceAlt, lineWidth: 14)
                        Circle()
                            .trim(from: 0, to: CGFloat(result.score.value) / 1000)
                            .stroke(
                                AngularGradient(
                                    colors: [CarbonTokens.Color.warn.opacity(0.4), CarbonTokens.Color.warn],
                                    center: .center, startAngle: .degrees(-90), endAngle: .degrees(270)
                                ),
                                style: StrokeStyle(lineWidth: 14, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .shadow(color: CarbonTokens.Color.warn.opacity(0.5), radius: 8)

                        VStack(spacing: 2) {
                            Text("\(result.score.value)")
                                .font(CarbonTokens.Font.scoreValue)
                                .foregroundStyle(CarbonTokens.Color.textPrimary)
                            Text("/ 1000")
                                .font(CarbonTokens.Font.metricUnit)
                                .foregroundStyle(CarbonTokens.Color.textTertiary)
                        }
                    }
                    .frame(width: 140, height: 140)

                    VStack(alignment: .leading, spacing: 10) {
                        Text(result.score.status.rawValue)
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(CarbonTokens.Color.warn)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(CarbonTokens.Color.warn.opacity(0.15)))
                            .overlay(Capsule().stroke(CarbonTokens.Color.warn.opacity(0.4), lineWidth: 1))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    // MARK: - Landfill-bound waste

    private var landfillCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "Landfill-Bound Waste")

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(String(format: "%.1f", result.landfillKgPerMonth))
                        .font(CarbonTokens.Font.metricValue)
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    Text("kg / month")
                        .font(CarbonTokens.Font.metricUnit)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                }
            }
        }
    }

    // MARK: - Diversion rate

    private var diversionCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Diversion Rate")
                        .font(CarbonTokens.Font.caption)
                        .tracking(0.5)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                    Spacer()
                    Text("\(Int(result.diversionRatePercent))%")
                        .font(CarbonTokens.Font.mono(16, weight: .semibold))
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(CarbonTokens.Color.surfaceAlt).frame(height: 10)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [CarbonTokens.Color.carbonDim, CarbonTokens.Color.carbon],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(result.diversionRatePercent / 100), height: 10)
                    }
                }
                .frame(height: 10)

                Text("Share of your waste that's recycled, composted, or donated instead of landfilled.")
                    .font(CarbonTokens.Font.caption)
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
        }
    }

    // MARK: - Sources list

    private var sourcesCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "Waste Sources")
                VStack(spacing: 10) {
                    ForEach(result.sources) { source in
                        HStack(spacing: 8) {
                            Circle().fill(wasteBarColor(for: source)).frame(width: 8, height: 8)
                            Text(source.name)
                                .font(CarbonTokens.Font.body)
                                .foregroundStyle(CarbonTokens.Color.textSecondary)
                            Spacer()
                            Text("\(Int(source.percent * 100))%")
                                .font(CarbonTokens.Font.mono(13, weight: .semibold))
                                .foregroundStyle(CarbonTokens.Color.textPrimary)
                        }
                    }
                }
            }
        }
    }

    private func wasteBarColor(for source: CarbonSource) -> Color {
        switch source.color {
        case .energy: return CarbonTokens.Color.sourceEnergy
        case .transport: return CarbonTokens.Color.sourceTransport
        case .production: return CarbonTokens.Color.sourceProduction
        case .travel: return CarbonTokens.Color.sourceTravel
        case .waste: return CarbonTokens.Color.sourceWaste
        }
    }
}

#Preview {
    WasteDashboardView()
}
