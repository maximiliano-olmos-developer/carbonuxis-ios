//
//  WasteModels.swift
//  Carbonuxis
//
//  Waste pillar: how much of what a person generates actually ends up in
//  landfill vs. diverted (recycled, composted, donated). The AI insight
//  singles out the biggest single lever — often something as concrete as
//  "you're buying disposable water bottles."
//

import Foundation

// MARK: - Collected answers

struct UserWasteProfile: Codable {
    var plasticUsage: Int = 1      // 0: low (<5 single-use items/wk), 1: moderate (5-15), 2: high (15+)
    var paperRecycling: Int = 1    // 0: consistently, 1: sometimes, 2: rarely
    var glassRecycling: Int = 1    // 0: consistently, 1: sometimes, 2: rarely
    var organicHandling: Int = 1   // 0: compost, 1: regular trash, 2: no separation at all
    var electronicsTurnover: Int = 0 // 0: rarely (4+ yrs), 1: every 2-3 years, 2: frequently (<2 yrs)
    var textileDisposal: Int = 1   // 0: donate/recycle, 1: mixed, 2: trash
    var reusableHabits: Int = 1    // 0: mostly reusable bottles/bags, 1: mixed, 2: mostly single-use

    var isComplete = false
}

// MARK: - Question definition (reuses CarbonQuestion/CarbonAnswerOption shape)

struct WasteQuestion: Identifiable {
    let id: WasteQuestionID
    let title: String
    let subtitle: String?
    let icon: String
    let options: [CarbonAnswerOption]
}

enum WasteQuestionID: String, CaseIterable {
    case plasticUsage
    case paperRecycling
    case glassRecycling
    case organicHandling
    case electronicsTurnover
    case textileDisposal
    case reusableHabits
}

enum WasteQuestionnaire {
    static let questions: [WasteQuestion] = [
        WasteQuestion(
            id: .plasticUsage,
            title: "How much single-use plastic do you go through weekly?",
            subtitle: "Bottles, bags, packaging, disposable cutlery.",
            icon: "trash.fill",
            options: [
                .init(label: "Very little — under 5 items", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Moderate — 5 to 15 items", detail: nil, icon: "bag.fill"),
                .init(label: "A lot — 15+ items", detail: nil, icon: "exclamationmark.triangle.fill"),
            ]
        ),
        WasteQuestion(
            id: .paperRecycling,
            title: "Do you recycle paper and cardboard?",
            subtitle: nil,
            icon: "doc.fill",
            options: [
                .init(label: "Consistently", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Sometimes", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Rarely", detail: nil, icon: "xmark.circle"),
            ]
        ),
        WasteQuestion(
            id: .glassRecycling,
            title: "Do you recycle glass?",
            subtitle: nil,
            icon: "wineglass.fill",
            options: [
                .init(label: "Consistently", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Sometimes", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Rarely", detail: nil, icon: "xmark.circle"),
            ]
        ),
        WasteQuestion(
            id: .organicHandling,
            title: "What do you do with food and organic waste?",
            subtitle: nil,
            icon: "leaf.fill",
            options: [
                .init(label: "Compost it", detail: nil, icon: "leaf.circle.fill"),
                .init(label: "Regular trash", detail: nil, icon: "trash.fill"),
                .init(label: "No separation at all", detail: nil, icon: "xmark.circle"),
            ]
        ),
        WasteQuestion(
            id: .electronicsTurnover,
            title: "How often do you replace electronics?",
            subtitle: "Phones, laptops, appliances.",
            icon: "iphone",
            options: [
                .init(label: "Rarely — 4+ years", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Every 2-3 years", detail: nil, icon: "arrow.triangle.2.circlepath"),
                .init(label: "Frequently — under 2 years", detail: nil, icon: "exclamationmark.triangle.fill"),
            ]
        ),
        WasteQuestion(
            id: .textileDisposal,
            title: "What happens to clothes you no longer wear?",
            subtitle: nil,
            icon: "tshirt.fill",
            options: [
                .init(label: "Donate or recycle them", detail: nil, icon: "heart.fill"),
                .init(label: "Mixed — sometimes donate, sometimes trash", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Usually trash", detail: nil, icon: "trash.fill"),
            ]
        ),
        WasteQuestion(
            id: .reusableHabits,
            title: "Do you use reusable bottles and bags?",
            subtitle: nil,
            icon: "arrow.3.trianglepath",
            options: [
                .init(label: "Mostly reusable", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "A mix of both", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Mostly single-use", detail: nil, icon: "trash.fill"),
            ]
        ),
    ]
}

// MARK: - Result

struct WasteFootprintResult {
    let landfillKgPerMonth: Double
    let diversionRatePercent: Double
    let score: CarbonScore
    let sources: [CarbonSource]
    let insight: AIInsight
    let roadmap: [RoadmapYear]
}

// MARK: - Sample data (fallback / preview)

enum WasteSampleData {
    static var asResult: WasteFootprintResult {
        WasteFootprintResult(
            landfillKgPerMonth: 14,
            diversionRatePercent: 58,
            score: CarbonScore(value: 620, deltaYTD: 0, status: .good),
            sources: [
                .init(name: "Plastic", percent: 0.34, color: .waste),
                .init(name: "Electronics", percent: 0.24, color: .energy),
                .init(name: "Textile", percent: 0.18, color: .travel),
                .init(name: "Organic", percent: 0.14, color: .production),
                .init(name: "Paper", percent: 0.06, color: .transport),
                .init(name: "Glass", percent: 0.04, color: .waste),
            ],
            insight: AIInsight(
                headline: "Single-use plastic is your largest source of landfill waste.",
                recommendation: "Switching to a reusable bottle can cut roughly 8 kg of waste and 500 liters of water per year.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            ),
            roadmap: [
                RoadmapYear(year: 2026, items: [
                    .init(title: "Baseline waste footprint measured", isComplete: true),
                    .init(title: "Switch to a reusable bottle and bag", isComplete: false),
                ]),
                RoadmapYear(year: 2027, items: [
                    .init(title: "Start composting food waste", isComplete: false),
                ]),
            ]
        )
    }
}
