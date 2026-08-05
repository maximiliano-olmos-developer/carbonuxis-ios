//
//  AIInsightCard.swift
//  Carbonuxis
//

import SwiftUI

struct AIInsightCard: View {
    let insight: AIInsight

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                        .foregroundStyle(CarbonTokens.Color.carbon)
                    Text("AI INSIGHT")
                        .font(CarbonTokens.Font.cardTitle)
                        .tracking(0.8)
                        .foregroundStyle(CarbonTokens.Color.carbon)
                }

                Text(insight.headline)
                    .font(CarbonTokens.Font.sans(16, weight: .medium))
                    .foregroundStyle(CarbonTokens.Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 4) {
                    Text("RECOMMENDED ACTION")
                        .font(CarbonTokens.Font.caption)
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                    Text(insight.recommendation)
                        .font(CarbonTokens.Font.body)
                        .foregroundStyle(CarbonTokens.Color.textSecondary)
                }

                Divider().background(CarbonTokens.Color.stroke)

                HStack(spacing: 0) {
                    statBlock(label: "Impact", value: "-\(insight.impactKgCO2) kg", unit: "CO₂/yr")
                    statBlock(label: "Saving", value: "€\(insight.savingEUR)", unit: "/yr")
                    statBlock(label: "ROI", value: "\(insight.roiMonths)", unit: "months")
                }
            }
        }
    }

    private func statBlock(label: String, value: String, unit: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label.uppercased())
                .font(CarbonTokens.Font.caption)
                .foregroundStyle(CarbonTokens.Color.textTertiary)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(CarbonTokens.Font.mono(16, weight: .semibold))
                    .foregroundStyle(CarbonTokens.Color.textPrimary)
                Text(unit)
                    .font(CarbonTokens.Font.mono(10))
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        AIInsightCard(insight: CarbonSampleData.insight)
            .padding()
    }
    .preferredColorScheme(.light)
}
