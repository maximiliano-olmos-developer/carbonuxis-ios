//
//  CarbonQuestionnaireView.swift
//  Carbonuxis
//

import SwiftUI

struct CarbonQuestionnaireView: View {
    var onComplete: (UserCarbonProfile) -> Void

    @State private var currentIndex = 0
    @State private var profile = UserCarbonProfile()
    @State private var selectedOptionIndex: Int? = nil

    private let questions = CarbonQuestionnaire.questions

    private var progress: Double {
        Double(currentIndex) / Double(questions.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            if currentIndex < questions.count {
                questionCard(for: questions[currentIndex])
                    .id(questions[currentIndex].id) // forces transition on question change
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

    private func questionCard(for question: CarbonQuestion) -> some View {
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

    private func optionRow(_ option: CarbonAnswerOption, index: Int, questionID: CarbonQuestionID) -> some View {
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

    private func select(index: Int, for questionID: CarbonQuestionID) {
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

    private func apply(index: Int, to questionID: CarbonQuestionID) {
        switch questionID {
        case .household:
            profile.householdSize = [1, 2, 3, 5][min(index, 3)]
        case .homeEnergy:
            // "Not sure" (index 2) folds into standard grid mix (index 1).
            profile.homeEnergySource = index == 2 ? 1 : index
        case .heating:
            profile.heatingType = index
        case .car:
            profile.carType = index
        case .carDistance:
            profile.weeklyCarKm = index
        case .flights:
            profile.flightsPerYear = index
        case .diet:
            profile.dietType = index
        case .shopping:
            profile.shoppingHabits = index
        case .waste:
            profile.recyclingHabits = index
        }
    }
}

#Preview {
    CarbonQuestionnaireView(onComplete: { _ in })
}
