//
//  EmissionsEvolutionChart.swift
//  Carbonuxis
//

import SwiftUI
import Charts

struct EmissionsEvolutionChart: View {
    let points: [EmissionPoint]

    private var latest: EmissionPoint? { points.last(where: { !$0.isForecast }) }
    private var first: EmissionPoint? { points.first }
    private var trendDelta: Double {
        guard let a = first?.tonsCO2, let b = latest?.tonsCO2 else { return 0 }
        return ((b - a) / a) * 100
    }

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "CO₂ Emissions · 12 months")

                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(String(format: "%.1f", latest?.tonsCO2 ?? 0))
                        .font(CarbonTokens.Font.metricValue)
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    Text("t CO₂ / mo")
                        .font(CarbonTokens.Font.metricUnit)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)

                    Spacer()

                    Label(
                        String(format: "%.0f%%", abs(trendDelta)),
                        systemImage: trendDelta <= 0 ? "arrow.down.right" : "arrow.up.right"
                    )
                    .font(CarbonTokens.Font.caption)
                    .foregroundStyle(trendDelta <= 0 ? CarbonTokens.Color.good : CarbonTokens.Color.bad)
                }

                Chart(points) { point in
                    LineMark(
                        x: .value("Month", point.month),
                        y: .value("CO₂", point.tonsCO2)
                    )
                    .foregroundStyle(point.isForecast ? CarbonTokens.Color.textTertiary : CarbonTokens.Color.carbon)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, dash: point.isForecast ? [5, 4] : []))
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Month", point.month),
                        y: .value("CO₂", point.tonsCO2)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CarbonTokens.Color.carbonGlow, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                    .opacity(point.isForecast ? 0 : 1)

                    PointMark(
                        x: .value("Month", point.month),
                        y: .value("CO₂", point.tonsCO2)
                    )
                    .foregroundStyle(point.isForecast ? CarbonTokens.Color.textTertiary : CarbonTokens.Color.carbon)
                    .symbolSize(point.isForecast ? 18 : 28)
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { _ in
                        AxisGridLine().foregroundStyle(CarbonTokens.Color.stroke)
                        AxisValueLabel().font(CarbonTokens.Font.caption).foregroundStyle(CarbonTokens.Color.textTertiary)
                    }
                }
                .chartXAxis {
                    AxisMarks { _ in
                        AxisValueLabel().font(CarbonTokens.Font.caption).foregroundStyle(CarbonTokens.Color.textTertiary)
                    }
                }
                .frame(height: 160)

                HStack(spacing: 16) {
                    legendDot(color: CarbonTokens.Color.carbon, label: "Actual")
                    legendDot(color: CarbonTokens.Color.textTertiary, label: "Forecast", dashed: true)
                }
            }
        }
    }

    private func legendDot(color: Color, label: String, dashed: Bool = false) -> some View {
        HStack(spacing: 6) {
            Rectangle()
                .fill(color)
                .frame(width: 12, height: 2)
            Text(label)
                .font(CarbonTokens.Font.caption)
                .foregroundStyle(CarbonTokens.Color.textTertiary)
        }
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        EmissionsEvolutionChart(points: CarbonSampleData.emissions)
            .padding()
    }
    .preferredColorScheme(.light)
}
