//
//  CarbonScoreCard.swift
//  Carbonuxis
//

import SwiftUI

struct CarbonScoreCard: View {
    let score: CarbonScore
    @State private var animatedProgress: CGFloat = 0

    private var progress: CGFloat { CGFloat(score.value) / 1000 }
    private var statusColor: Color {
        switch score.status {
        case .excellent, .good: return CarbonTokens.Color.good
        case .fair:              return CarbonTokens.Color.warn
        case .poor:               return CarbonTokens.Color.bad
        }
    }

    var body: some View {
        CarbonCard {
            VStack(alignment: .leading, spacing: 18) {
                CarbonCardHeader(title: "Carbon Score")

                HStack(spacing: 24) {
                    ZStack {
                        Circle()
                            .stroke(CarbonTokens.Color.surfaceAlt, lineWidth: 14)

                        Circle()
                            .trim(from: 0, to: animatedProgress)
                            .stroke(
                                AngularGradient(
                                    colors: [statusColor.opacity(0.4), statusColor],
                                    center: .center,
                                    startAngle: .degrees(-90),
                                    endAngle: .degrees(270)
                                ),
                                style: StrokeStyle(lineWidth: 14, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .shadow(color: statusColor.opacity(0.5), radius: 8)

                        VStack(spacing: 2) {
                            Text("\(score.value)")
                                .font(CarbonTokens.Font.scoreValue)
                                .foregroundStyle(CarbonTokens.Color.textPrimary)
                            Text("/ 1000")
                                .font(CarbonTokens.Font.metricUnit)
                                .foregroundStyle(CarbonTokens.Color.textTertiary)
                        }
                    }
                    .frame(width: 140, height: 140)

                    VStack(alignment: .leading, spacing: 10) {
                        Label {
                            Text("+\(score.deltaYTD) points this year")
                                .font(CarbonTokens.Font.body)
                                .foregroundStyle(CarbonTokens.Color.textSecondary)
                        } icon: {
                            Image(systemName: "arrow.up.right")
                                .foregroundStyle(CarbonTokens.Color.good)
                        }

                        Text(score.status.rawValue)
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(statusColor)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule().fill(statusColor.opacity(0.15))
                            )
                            .overlay(
                                Capsule().stroke(statusColor.opacity(0.4), lineWidth: 1)
                            )
                    }
                    Spacer(minLength: 0)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.1, dampingFraction: 0.85)) {
                animatedProgress = progress
            }
        }
    }
}

#Preview {
    ZStack {
        CarbonTokens.Color.bg.ignoresSafeArea()
        CarbonScoreCard(score: CarbonSampleData.score)
            .padding()
    }
    .preferredColorScheme(.light)
}
