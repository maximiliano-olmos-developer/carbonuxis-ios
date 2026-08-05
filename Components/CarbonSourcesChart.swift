//
//  CarbonSourcesChart.swift
//  Carbonuxis
//

import SwiftUI
import Charts

struct CarbonSourcesChart: View {
    let sources: [CarbonSource]

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                CarbonCardHeader(title: "Carbon Sources")

                HStack(spacing: 20) {
                    Chart(sources) { source in
                        SectorMark(
                            angle: .value("Share", source.percent),
                            innerRadius: .ratio(0.62),
                            angularInset: 1.5
                        )
                        .cornerRadius(3)
                        .foregroundStyle(color(for: source.color))
                    }
                    .frame(width: 130, height: 130)

                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(sources) { source in
                            HStack(spacing: 8) {
                                Circle()
                                    .fill(color(for: source.color))
                                    .frame(width: 8, height: 8)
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
    }

    private func color(for kind: CarbonSourceKind) -> Color {
        switch kind {
        case .energy:     return CarbonTokens.Color.sourceEnergy
        case .transport:  return CarbonTokens.Color.sourceTransport
        case .production: return CarbonTokens.Color.sourceProduction
        case .travel:     return CarbonTokens.Color.sourceTravel
        case .waste:      return CarbonTokens.Color.sourceWaste
        }
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        CarbonSourcesChart(sources: CarbonSampleData.sources)
            .padding()
    }
    .preferredColorScheme(.light)
}
