//
//  RoadmapTimelineCard.swift
//  Carbonuxis
//

import SwiftUI

struct RoadmapTimelineCard: View {
    let years: [RoadmapYear]

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 18) {
                CarbonCardHeader(title: "Carbon Reduction Roadmap")

                ForEach(years) { year in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(String(year.year))
                            .font(CarbonTokens.Font.mono(15, weight: .bold))
                            .foregroundStyle(CarbonTokens.Color.textPrimary)

                        ForEach(year.items) { item in
                            HStack(spacing: 10) {
                                Image(systemName: item.isComplete ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(item.isComplete ? CarbonTokens.Color.carbon : CarbonTokens.Color.textTertiary)
                                Text(item.title)
                                    .font(CarbonTokens.Font.body)
                                    .foregroundStyle(item.isComplete ? CarbonTokens.Color.textSecondary : CarbonTokens.Color.textPrimary)
                                    .strikethrough(item.isComplete, color: CarbonTokens.Color.textTertiary)
                                Spacer()
                            }
                        }
                    }

                    if year.id != years.last?.id {
                        Divider().background(CarbonTokens.Color.stroke)
                    }
                }
            }
        }
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        RoadmapTimelineCard(years: CarbonSampleData.roadmap)
            .padding()
    }
    .preferredColorScheme(.light)
}
