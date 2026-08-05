//
//  WaterDashboardView.swift
//  Carbonuxis
//

import SwiftUI

struct WaterDashboardView: View {
    var result: WaterFootprintResult = WaterSampleData.asResult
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
                    consumptionCard
                    hydrationCard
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
            .navigationTitle("Water Footprint")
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
                    .fill(CarbonTokens.Color.water)
            )
        }
        .buttonStyle(.plain)
    }

    private func generateAndShare() {
        let (data, verification) = CarbonReportGenerator.generateWaterReport(result: result, personName: personName, photoData: photoData)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(verification.code).pdf")
        do {
            try data.write(to: url)
            pdfURL = IdentifiableURL(url: url)
            Task {
                await ENODEUSReportVerificationService().register(verification, summary: [
                    "score": result.score.value,
                    "litersPerDay": result.totalLitersPerDay,
                ])
            }
        } catch {
            #if DEBUG
            print("Failed to write Water report PDF: \(error)")
            #endif
        }
    }

    // MARK: - Score ring (water-blue variant of CarbonScoreCard)

    private var scoreCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 18) {
                CarbonCardHeader(title: "Water Score")

                HStack(spacing: 24) {
                    ZStack {
                        Circle().stroke(CarbonTokens.Color.surfaceAlt, lineWidth: 14)
                        Circle()
                            .trim(from: 0, to: CGFloat(result.score.value) / 1000)
                            .stroke(
                                AngularGradient(
                                    colors: [CarbonTokens.Color.water.opacity(0.4), CarbonTokens.Color.water],
                                    center: .center, startAngle: .degrees(-90), endAngle: .degrees(270)
                                ),
                                style: StrokeStyle(lineWidth: 14, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .shadow(color: CarbonTokens.Color.water.opacity(0.5), radius: 8)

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
                            .foregroundStyle(CarbonTokens.Color.water)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(CarbonTokens.Color.water.opacity(0.15)))
                            .overlay(Capsule().stroke(CarbonTokens.Color.water.opacity(0.4), lineWidth: 1))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    // MARK: - Daily consumption vs average

    private var consumptionCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "Daily Consumption")

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(Int(result.totalLitersPerDay))")
                        .font(CarbonTokens.Font.metricValue)
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    Text("liters / day")
                        .font(CarbonTokens.Font.metricUnit)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                }

                Text("Average: \(Int(result.averageLitersPerDay)) liters")
                    .font(CarbonTokens.Font.caption)
                    .foregroundStyle(CarbonTokens.Color.textTertiary)

                GeometryReader { geo in
                    let ratio = min(result.totalLitersPerDay / (result.averageLitersPerDay * 1.4), 1.0)
                    ZStack(alignment: .leading) {
                        Capsule().fill(CarbonTokens.Color.surfaceAlt).frame(height: 10)
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [CarbonTokens.Color.waterDim, CarbonTokens.Color.water],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(ratio), height: 10)

                        let markerRatio = min(result.averageLitersPerDay / (result.averageLitersPerDay * 1.4), 1.0)
                        Rectangle()
                            .fill(CarbonTokens.Color.textTertiary)
                            .frame(width: 2, height: 16)
                            .offset(x: geo.size.width * CGFloat(markerRatio) - 1, y: -3)
                    }
                }
                .frame(height: 16)
            }
        }
    }

    // MARK: - Hydration target

    private var hydrationCard: some View {
        CarbonCard {
            HStack(spacing: 14) {
                Image(systemName: "drop.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(CarbonTokens.Color.water)
                VStack(alignment: .leading, spacing: 3) {
                    Text("YOUR RECOMMENDED HYDRATION")
                        .font(CarbonTokens.Font.caption)
                        .tracking(0.5)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.1f", result.hydrationTargetLiters))
                            .font(CarbonTokens.Font.mono(20, weight: .bold))
                            .foregroundStyle(CarbonTokens.Color.textPrimary)
                        Text("liters / day")
                            .font(CarbonTokens.Font.metricUnit)
                            .foregroundStyle(CarbonTokens.Color.textTertiary)
                    }
                }
                Spacer()
            }
        }
    }

    // MARK: - Sources donut

    private var sourcesCard: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "Water Sources")
                VStack(spacing: 10) {
                    ForEach(result.sources) { source in
                        HStack(spacing: 8) {
                            Circle().fill(waterBarColor(for: source)).frame(width: 8, height: 8)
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

    private func waterBarColor(for source: CarbonSource) -> Color {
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
    WaterDashboardView()
}
