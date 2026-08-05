//
//  CarbonWelcomeView.swift
//  Carbonuxis
//

import SwiftUI

struct CarbonWelcomeView: View {
    var onSelect: (CarbonUserMode) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 40)

            VStack(spacing: 10) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(CarbonTokens.Color.carbon)

                Text("Welcome to Carbonuxis")
                    .font(CarbonTokens.Font.sans(26, weight: .bold))
                    .foregroundStyle(CarbonTokens.Color.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Measure. Understand. Reduce.")
                    .font(CarbonTokens.Font.body)
                    .foregroundStyle(CarbonTokens.Color.textSecondary)
            }
            .padding(.horizontal, 32)

            Spacer(minLength: 48)

            VStack(spacing: 14) {
                Text("HOW WILL YOU USE CARBONUXIS?")
                    .font(CarbonTokens.Font.caption)
                    .tracking(0.8)
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
                    .padding(.bottom, 4)

                modeCard(
                    mode: .personal,
                    icon: "person.fill",
                    title: "Personal",
                    subtitle: "Measure and improve my own environmental impact."
                )

                modeCard(
                    mode: .business,
                    icon: "building.2.fill",
                    title: "Business",
                    subtitle: "Manage my company's sustainability and compliance."
                )
            }
            .padding(.horizontal, 20)

            Spacer(minLength: 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(CarbonTokens.Color.bg.ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    private func modeCard(mode: CarbonUserMode, icon: String, title: String, subtitle: String) -> some View {
        Button {
            onSelect(mode)
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(CarbonTokens.Color.surfaceAlt)
                        .frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 18))
                        .foregroundStyle(CarbonTokens.Color.carbon)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(CarbonTokens.Font.sans(16, weight: .semibold))
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    Text(subtitle)
                        .font(CarbonTokens.Font.caption)
                        .foregroundStyle(CarbonTokens.Color.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(CarbonTokens.Color.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(CarbonTokens.Color.stroke, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CarbonWelcomeView(onSelect: { _ in })
}
