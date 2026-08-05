//
//  CarbonDesignTokens.swift
//  Carbonuxis
//
//  Design language: light aqua-green canvas, clean and airy. One signal
//  color (carbon green), sharp mono numerals for data, humanist sans for
//  narrative. No decoration - every pixel reads as a value.
//

import SwiftUI

enum CarbonTokens {

    // MARK: - Color

    enum Color {
        // Surfaces - light aqua-green canvas
        static let bg          = SwiftUI.Color(hex: "EAF7F2")
        static let surface     = SwiftUI.Color(hex: "FFFFFF")
        static let surfaceAlt  = SwiftUI.Color(hex: "E1F1EA")
        static let stroke      = SwiftUI.Color(hex: "CFE6DC")

        // Text
        static let textPrimary   = SwiftUI.Color(hex: "0E241C")
        static let textSecondary = SwiftUI.Color(hex: "4A6358")
        static let textTertiary  = SwiftUI.Color(hex: "7E9A8C")

        // Signal - the single accent that means "carbon"
        static let carbon       = SwiftUI.Color(hex: "1FAE72")
        static let carbonDim    = SwiftUI.Color(hex: "168557")
        static let carbonGlow   = SwiftUI.Color(hex: "1FAE72").opacity(0.16)

        // Status
        static let good    = SwiftUI.Color(hex: "1FAE72")
        static let warn    = SwiftUI.Color(hex: "C98A00")
        static let bad     = SwiftUI.Color(hex: "D6483F")
        static let neutral = SwiftUI.Color(hex: "2E7DB8")

        // Source-category palette (donut chart)
        static let sourceEnergy    = SwiftUI.Color(hex: "1FAE72")
        static let sourceTransport = SwiftUI.Color(hex: "2E7DB8")
        static let sourceProduction = SwiftUI.Color(hex: "C98A00")
        static let sourceTravel    = SwiftUI.Color(hex: "9B5FD1")
        static let sourceWaste     = SwiftUI.Color(hex: "6C8578")

        // Water pillar accent
        static let water     = SwiftUI.Color(hex: "1E88C2")
        static let waterDim  = SwiftUI.Color(hex: "156A9A")
        static let waterGlow = SwiftUI.Color(hex: "1E88C2").opacity(0.14)
    }

    // MARK: - Typography

    enum Font {
        static func mono(_ size: CGFloat, weight: SwiftUI.Font.Weight = .medium) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .monospaced)
        }
        static func sans(_ size: CGFloat, weight: SwiftUI.Font.Weight = .regular) -> SwiftUI.Font {
            .system(size: size, weight: weight, design: .rounded)
        }

        static let scoreValue   = mono(56, weight: .bold)
        static let metricValue  = mono(28, weight: .semibold)
        static let metricUnit   = mono(13, weight: .medium)
        static let cardTitle    = sans(13, weight: .semibold)
        static let body         = sans(14, weight: .regular)
        static let caption      = sans(11, weight: .medium)
    }

    // MARK: - Metrics

    enum Metric {
        static let cardRadius: CGFloat = 20
        static let cardPadding: CGFloat = 18
        static let gridSpacing: CGFloat = 14
        static let hairline: CGFloat = 1
    }
}

// MARK: - Hex color init

extension SwiftUI.Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb & 0xFF0000) >> 16) / 255
        let g = Double((rgb & 0x00FF00) >> 8) / 255
        let b = Double(rgb & 0x0000FF) / 255
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - Shared card container

struct CarbonCard<Content: View>: View {
    var padding: CGFloat = CarbonTokens.Metric.cardPadding
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: CarbonTokens.Metric.cardRadius, style: .continuous)
                    .fill(CarbonTokens.Color.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: CarbonTokens.Metric.cardRadius, style: .continuous)
                    .stroke(CarbonTokens.Color.stroke, lineWidth: CarbonTokens.Metric.hairline)
            )
    }
}

struct CarbonCardHeader: View {
    let title: String
    var trailing: String? = nil

    var body: some View {
        HStack {
            Text(title.uppercased())
                .font(CarbonTokens.Font.cardTitle)
                .tracking(0.8)
                .foregroundStyle(CarbonTokens.Color.textSecondary)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(CarbonTokens.Font.caption)
                    .foregroundStyle(CarbonTokens.Color.textTertiary)
            }
        }
    }
}
