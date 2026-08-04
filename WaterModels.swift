//
//  WaterModels.swift
//  Carbonuxis
//
//  Water pillar: direct water use (shower, laundry, dishwasher, garden/pool)
//  plus indirect/embedded water (diet, shopping — reused from the already-
//  completed UserCarbonProfile, so we don't re-ask questions we already have
//  the answer to), plus a personal hydration target based on body/climate.
//

import Foundation

// MARK: - Collected answers

struct UserWaterProfile: Codable {
    var bodyWeight: Int = 1       // 0: <60kg, 1: 60-80kg, 2: 80-100kg, 3: 100kg+
    var activityLevel: Int = 1    // 0: low, 1: moderate, 2: high
    var climate: Int = 1          // 0: cool, 1: temperate, 2: hot
    var showerLength: Int = 1     // 0: <5 min, 1: 5-10 min, 2: >10 min
    var laundryFrequency: Int = 1 // 0: 2-3x/week, 1: 4-6x/week, 2: daily
    var dishwashing: Int = 0      // 0: efficient dishwasher, 1: hand washing, 2: older/inefficient dishwasher
    var gardenOrPool: Int = 0     // 0: none, 1: garden only, 2: pool (or both)

    var isComplete = false
}

// MARK: - Question definition (reuses CarbonQuestion/CarbonAnswerOption shape)

struct WaterQuestion: Identifiable {
    let id: WaterQuestionID
    let title: String
    let subtitle: String?
    let icon: String
    let options: [CarbonAnswerOption]
}

enum WaterQuestionID: String, CaseIterable {
    case bodyWeight
    case activityLevel
    case climate
    case showerLength
    case laundryFrequency
    case dishwashing
    case gardenOrPool
}

enum WaterQuestionnaire {
    static let questions: [WaterQuestion] = [
        WaterQuestion(
            id: .bodyWeight,
            title: "What's your approximate body weight?",
            subtitle: "Used only to estimate your personal daily hydration target.",
            icon: "figure.stand",
            options: [
                .init(label: "Under 60 kg", detail: nil, icon: "figure"),
                .init(label: "60–80 kg", detail: nil, icon: "figure.arms.open"),
                .init(label: "80–100 kg", detail: nil, icon: "figure.strengthtraining.traditional"),
                .init(label: "Over 100 kg", detail: nil, icon: "figure.wrestling"),
            ]
        ),
        WaterQuestion(
            id: .activityLevel,
            title: "How physically active are you day to day?",
            subtitle: nil,
            icon: "figure.run",
            options: [
                .init(label: "Low — mostly sitting", detail: nil, icon: "chair.fill"),
                .init(label: "Moderate — regular movement or light exercise", detail: nil, icon: "figure.walk"),
                .init(label: "High — intense exercise or physical work", detail: nil, icon: "figure.run"),
            ]
        ),
        WaterQuestion(
            id: .climate,
            title: "What's the climate where you live?",
            subtitle: nil,
            icon: "thermometer.medium",
            options: [
                .init(label: "Cool", detail: nil, icon: "snowflake"),
                .init(label: "Temperate", detail: nil, icon: "cloud.sun.fill"),
                .init(label: "Hot", detail: nil, icon: "sun.max.fill"),
            ]
        ),
        WaterQuestion(
            id: .showerLength,
            title: "How long are your showers, on average?",
            subtitle: nil,
            icon: "shower.fill",
            options: [
                .init(label: "Under 5 minutes", detail: nil, icon: "timer"),
                .init(label: "5–10 minutes", detail: nil, icon: "clock.fill"),
                .init(label: "Over 10 minutes", detail: nil, icon: "clock.badge.exclamationmark.fill"),
            ]
        ),
        WaterQuestion(
            id: .laundryFrequency,
            title: "How often do you run laundry?",
            subtitle: nil,
            icon: "washer.fill",
            options: [
                .init(label: "2–3 times a week", detail: nil, icon: "washer"),
                .init(label: "4–6 times a week", detail: nil, icon: "washer.fill"),
                .init(label: "Daily", detail: nil, icon: "arrow.triangle.2.circlepath"),
            ]
        ),
        WaterQuestion(
            id: .dishwashing,
            title: "How do you typically wash dishes?",
            subtitle: nil,
            icon: "dishwasher.fill",
            options: [
                .init(label: "Efficient dishwasher, full loads", detail: nil, icon: "dishwasher.fill"),
                .init(label: "By hand", detail: nil, icon: "hand.raised.fill"),
                .init(label: "Older or partly-loaded dishwasher", detail: nil, icon: "exclamationmark.triangle.fill"),
            ]
        ),
        WaterQuestion(
            id: .gardenOrPool,
            title: "Do you maintain a garden or pool?",
            subtitle: nil,
            icon: "leaf.fill",
            options: [
                .init(label: "Neither", detail: nil, icon: "house.fill"),
                .init(label: "Garden only", detail: nil, icon: "leaf.fill"),
                .init(label: "Pool (or both)", detail: nil, icon: "figure.pool.swim"),
            ]
        ),
    ]
}

// MARK: - Result

struct WaterFootprintResult {
    let totalLitersPerDay: Double
    let averageLitersPerDay: Double
    let score: CarbonScore
    let hydrationTargetLiters: Double
    let sources: [CarbonSource]
    let insight: AIInsight
    let roadmap: [RoadmapYear]
}

// MARK: - Sample data (fallback / preview)

enum WaterSampleData {
    static var asResult: WaterFootprintResult {
        WaterFootprintResult(
            totalLitersPerDay: 4500,
            averageLitersPerDay: 5200,
            score: CarbonScore(value: 690, deltaYTD: 0, status: .good),
            hydrationTargetLiters: 3.2,
            sources: [
                .init(name: "Diet (indirect)", percent: 0.52, color: .production),
                .init(name: "Shopping (indirect)", percent: 0.14, color: .waste),
                .init(name: "Shower", percent: 0.14, color: .energy),
                .init(name: "Laundry", percent: 0.11, color: .transport),
                .init(name: "Dishwashing", percent: 0.06, color: .travel),
                .init(name: "Garden / Pool", percent: 0.03, color: .waste),
            ],
            insight: AIInsight(
                headline: "Diet accounts for over half of your water footprint.",
                recommendation: "Swap 2–3 meat meals a week for plant-based alternatives.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            ),
            roadmap: [
                RoadmapYear(year: 2026, items: [
                    .init(title: "Baseline water footprint measured", isComplete: true),
                    .init(title: "Shorten showers to under 5 minutes", isComplete: false),
                ]),
                RoadmapYear(year: 2027, items: [
                    .init(title: "Full loads only for laundry and dishwasher", isComplete: false),
                ]),
            ]
        )
    }
}
