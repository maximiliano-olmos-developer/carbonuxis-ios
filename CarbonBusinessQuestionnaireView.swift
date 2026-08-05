//
//  CarbonBusinessQuestionnaireView.swift
//  Carbonuxis
//

import SwiftUI

struct CarbonBusinessQuestionnaireView: View {
    var onComplete: (CompanyCarbonProfile) -> Void

    @State private var currentIndex = 0
    @State private var profile = CompanyCarbonProfile()

    private let questions = CarbonBusinessQuestionnaire.questions

    private var progress: Double {
        Double(currentIndex) / Double(questions.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if currentIndex < questions.count {
                questionCard(for: questions[currentIndex])
                    .id(questions[currentIndex].id)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            }

            Spacer()
        }
        .background(CarbonTokens.Color.bg.ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    // MARK: - Header / progress

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                if currentIndex > 0 {
                    Button {
                        goBack()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundStyle(CarbonTokens.Color.textSecondary)
                    }
                } else {
                    Spacer().frame(width: 20)
                }
                Spacer()
                Text("COMPANY PROFILE")
                    .font(CarbonTokens.Font.caption)
                    .tracking(0.8)
                    .foregroundStyle(CarbonTokens.Color.carbon)
                Spacer()
                Text("\(min(currentIndex + 1, questions.count)) / \(questions.count)")
                    .font(CarbonTokens.Font.mono(12, weight: .medium))
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(CarbonTokens.Color.surfaceAlt).frame(height: 6)
                    Capsule()
                        .fill(CarbonTokens.Color.carbon)
                        .frame(width: geo.size.width * progress, height: 6)
                        .animation(.easeOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 6)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 24)
    }

    // MARK: - Question card

    private func questionCard(for question: CarbonBusinessQuestion) -> some View {
        VStack(alignment: .leading, spacing: 22) {
            Image(systemName: question.icon)
                .font(.system(size: 32))
                .foregroundStyle(CarbonTokens.Color.carbon)
                .padding(.top, 12)

            VStack(alignment: .leading, spacing: 6) {
                Text(question.title)
                    .font(CarbonTokens.Font.sans(24, weight: .semibold))
                    .foregroundStyle(CarbonTokens.Color.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                if let subtitle = question.subtitle {
                    Text(subtitle)
                        .font(CarbonTokens.Font.body)
                        .foregroundStyle(CarbonTokens.Color.textSecondary)
                }
            }

            VStack(spacing: 10) {
                ForEach(Array(question.options.enumerated()), id: \.element.id) { index, option in
                    optionRow(option, index: index, questionID: question.id)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func optionRow(_ option: CarbonAnswerOption, index: Int, questionID: CarbonBusinessQuestionID) -> some View {
        Button {
            select(index: index, for: questionID)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: option.icon)
                    .font(.system(size: 18))
                    .foregroundStyle(CarbonTokens.Color.carbon)
                    .frame(width: 26)

                VStack(alignment: .leading, spacing: 2) {
                    Text(option.label)
                        .font(CarbonTokens.Font.sans(15, weight: .medium))
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    if let detail = option.detail {
                        Text(detail)
                            .font(CarbonTokens.Font.caption)
                            .foregroundStyle(CarbonTokens.Color.textTertiary)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(CarbonTokens.Color.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(CarbonTokens.Color.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Answer handling

    private func select(index: Int, for questionID: CarbonBusinessQuestionID) {
        apply(index: index, to: questionID)

        if currentIndex == questions.count - 1 {
            profile.isComplete = true
            onComplete(profile)
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentIndex += 1
            }
        }
    }

    private func goBack() {
        withAnimation(.easeInOut(duration: 0.25)) {
            currentIndex = max(0, currentIndex - 1)
        }
    }

    private func apply(index: Int, to questionID: CarbonBusinessQuestionID) {
        switch questionID {
        case .industry:
            profile.industry = index
        case .employees:
            profile.employeeCount = index
        case .facilities:
            profile.facilityCount = index
        case .energySource:
            profile.energySource = index
        case .productionIntensity:
            profile.productionIntensity = index
        case .fleet:
            profile.fleetSize = index
        case .businessTravel:
            profile.businessTravel = index
        case .wasteManagement:
            profile.wasteManagement = index
        case .certifications:
            profile.certifications = index
        case .waterConsumption:
            profile.waterConsumption = index
        case .waterCost:
            profile.waterCost = index
        case .waterSource:
            profile.waterSource = index
        case .wasteGenerated:
            profile.wasteGenerated = index
        case .wasteCost:
            profile.wasteCost = index
        case .wasteSorting:
            profile.wasteSorting = index
        case .primaryGoal:
            profile.primaryGoal = index
        }
    }
}

#Preview {
    CarbonBusinessQuestionnaireView(onComplete: { _ in })
}
