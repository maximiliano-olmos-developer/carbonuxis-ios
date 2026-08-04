//
//  CarbonDesignTokens.swift
//  Carbonuxis
//
//  Design language: Tesla Energy Dashboard × Apple Health × Bloomberg Terminal.
//  Dark canvas, one signal color (carbon green), sharp mono numerals for data,
//  humanist sans for narrative. No decoration — every pixel reads as a value.
//

import SwiftUI

enum CarbonTokens {

    // MARK: - Color

    enum Color {
        // Surfaces
        static let bg          = SwiftUI.Color(hex: "0B0F0E")   // near-black, faint green cast
        static let surface     = SwiftUI.Color(hex: "121816")   // card background
        static let surfaceAlt  = SwiftUI.Color(hex: "1A2220")   // nested card / row
        static let stroke      = SwiftUI.Color(hex: "26302D")   // hairline borders

        // Text
        static let textPrimary   = SwiftUI.Color(hex: "EAF2EE")
        static let textSecondary = SwiftUI.Color(hex: "8FA39C")
        static let textTertiary  = SwiftUI.Color(hex: "5A6B65")

        // Signal — the single accent that means "carbon"
        static let carbon       = SwiftUI.Color(hex: "3DDC97")  // primary green
        static let carbonDim    = SwiftUI.Color(hex: "2A9E6E")
        static let carbonGlow   = SwiftUI.Color(hex: "3DDC97").opacity(0.18)

        // Status
        static let good    = SwiftUI.Color(hex: "3DDC97")
        static let warn    = SwiftUI.Color(hex: "F5C400")
        static let bad     = SwiftUI.Color(hex: "FF5C5C")
        static let neutral = SwiftUI.Color(hex: "5A9CD6")

        // Source-category palette (donut chart) — ordered by typical share
        static let sourceEnergy    = SwiftUI.Color(hex: "3DDC97")
        static let sourceTransport = SwiftUI.Color(hex: "5A9CD6")
        static let sourceProduction = SwiftUI.Color(hex: "F5C400")
        static let sourceTravel    = SwiftUI.Color(hex: "C77DFF")
        static let sourceWaste     = SwiftUI.Color(hex: "8FA39C")

        // Water pillar accent — distinct from carbon green, same dark canvas
        static let water     = SwiftUI.Color(hex: "4FB6E8")
        static let waterDim  = SwiftUI.Color(hex: "3689B0")
        static let waterGlow = SwiftUI.Color(hex: "4FB6E8").opacity(0.18)
    }

    // MARK: - Typography
    // Mono for numerals/data (evokes instrumentation), rounded sans for labels/narrative.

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
