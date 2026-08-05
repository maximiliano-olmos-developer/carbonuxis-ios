//
//  ReductionGoalCard.swift
//  Carbonuxis
//

import SwiftUI

struct ReductionGoalCard: View {
    let goal: ReductionGoal
    @State private var animatedProgress: CGFloat = 0

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 16) {
                CarbonCardHeader(title: "\(goal.targetYear) Carbon Reduction Target")

                HStack(alignment: .top, spacing: 32) {
                    metric(label: "Current", value: goal.currentTons, highlight: false)
                    metric(label: "Target", value: goal.targetTons, highlight: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Reduction")
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(CarbonTokens.Color.textTertiary)
                        Text("\(Int(goal.reductionPercent))%")
                            .font(CarbonTokens.Font.metricValue)
                            .foregroundStyle(CarbonTokens.Color.carbon)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Progress")
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(CarbonTokens.Color.textTertiary)
                        Spacer()
                        Text("\(Int(goal.progress * 100))%")
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(CarbonTokens.Color.textSecondary)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(CarbonTokens.Color.surfaceAlt)
                                .frame(height: 10)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [CarbonTokens.Color.carbonDim, CarbonTokens.Color.carbon],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * animatedProgress, height: 10)
                        }
                    }
                    .frame(height: 10)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9).delay(0.15)) {
                animatedProgress = CGFloat(goal.progress)
            }
        }
    }

    private func metric(label: String, value: Double, highlight: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(CarbonTokens.Font.caption)
                .foregroundStyle(CarbonTokens.Color.textTertiary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(String(format: "%.1f", value))
                    .font(CarbonTokens.Font.metricValue)
                    .foregroundStyle(highlight ? CarbonTokens.Color.carbon : CarbonTokens.Color.textPrimary)
                Text("t CO₂")
                    .font(CarbonTokens.Font.metricUnit)
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
        }
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        ReductionGoalCard(goal: CarbonSampleData.goal)
            .padding()
    }
    .preferredColorScheme(.light)
}
