//
//  CarbonDashboardModels.swift
//  Carbonuxis
//

import Foundation

// MARK: - Carbon Score

struct CarbonScore {
    let value: Int              // 0...1000
    let deltaYTD: Int           // + / - points this year
    let status: CarbonStatus
}

enum CarbonStatus: String {
    case excellent = "EXCELLENT"
    case good      = "GOOD PERFORMANCE"
    case fair      = "NEEDS ATTENTION"
    case poor      = "AT RISK"
}

// MARK: - Emissions evolution (time series)

struct EmissionPoint: Identifiable {
    let id = UUID()
    let month: String
    let tonsCO2: Double
    let isForecast: Bool
}

// MARK: - Reduction goal

struct ReductionGoal {
    let targetYear: Int
    let currentTons: Double
    let targetTons: Double
    let reductionPercent: Double
    var progress: Double {
        // progress toward the target, clamped 0...1
        guard currentTons > targetTons else { return 1 }
        let baseline = currentTons + (currentTons - targetTons) // rough baseline before effort
        let achieved = baseline - currentTons
        let needed = baseline - targetTons
        return min(max(achieved / needed, 0), 1)
    }
}

// MARK: - Carbon source breakdown

struct CarbonSource: Identifiable {
    let id = UUID()
    let name: String
    let percent: Double
    let color: CarbonSourceKind
}

enum CarbonSourceKind {
    case energy, transport, production, travel, waste
}

// MARK: - AI Insight

struct AIInsight: Identifiable {
    let id = UUID()
    let headline: String
    let recommendation: String
    let impactKgCO2: Int
    let savingEUR: Int
    let roiMonths: Int
}

// MARK: - Roadmap

struct RoadmapItem: Identifiable {
    let id = UUID()
    let title: String
    let isComplete: Bool
}

struct RoadmapYear: Identifiable {
    let id = UUID()
    let year: Int
    let items: [RoadmapItem]
}

// MARK: - Sample data (preview / placeholder — replace with live Firestore data)

enum CarbonSampleData {
    static let score = CarbonScore(value: 782, deltaYTD: 85, status: .good)

    static let emissions: [EmissionPoint] = [
        .init(month: "Jan", tonsCO2: 8.5, isForecast: false),
        .init(month: "Feb", tonsCO2: 8.1, isForecast: false),
        .init(month: "Mar", tonsCO2: 7.9, isForecast: false),
        .init(month: "Apr", tonsCO2: 7.2, isForecast: false),
        .init(month: "May", tonsCO2: 6.8, isForecast: false),
        .init(month: "Jun", tonsCO2: 6.4, isForecast: false),
        .init(month: "Jul", tonsCO2: 6.2, isForecast: true),
        .init(month: "Aug", tonsCO2: 6.0, isForecast: true),
    ]

    static let goal = ReductionGoal(
        targetYear: 2027,
        currentTons: 8.4,
        targetTons: 7.4,
        reductionPercent: 12
    )

    static let sources: [CarbonSource] = [
        .init(name: "Energy",     percent: 0.40, color: .energy),
        .init(name: "Transport",  percent: 0.25, color: .transport),
        .init(name: "Production", percent: 0.20, color: .production),
        .init(name: "Travel",     percent: 0.10, color: .travel),
        .init(name: "Waste",      percent: 0.05, color: .waste),
    ]

    static let insight = AIInsight(
        headline: "Your electricity consumption increased 14% compared with last month.",
        recommendation: "Install smart energy monitoring.",
        impactKgCO2: 850,
        savingEUR: 1250,
        roiMonths: 14
    )

    static let roadmap: [RoadmapYear] = [
        .init(year: 2026, items: [
            .init(title: "Energy audit completed", isComplete: true),
            .init(title: "LED optimization", isComplete: true),
            .init(title: "Renewable energy contract", isComplete: false),
        ]),
        .init(year: 2027, items: [
            .init(title: "Fleet electrification", isComplete: false),
            .init(title: "Supplier optimization", isComplete: false),
        ]),
    ]

    /// Bundles the sample data as a CarbonFootprintResult, so previews and
    /// first-run fallbacks can use the same shape the real calculator returns.
    static var asResult: CarbonFootprintResult {
        CarbonFootprintResult(
            totalTons: 8.4,
            score: score,
            sources: sources,
            emissions: emissions,
            goal: goal,
            insight: insight,
            roadmap: roadmap
        )
    }
}
