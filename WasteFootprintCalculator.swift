//
//  WasteFootprintCalculator.swift
//  Carbonuxis
//
//  IMPORTANT: same disclaimer as the other calculators — these are rounded,
//  illustrative averages for household waste generation and typical
//  diversion (recycling/composting) rates by habit. Good for ranking levers
//  and giving a directional score, not a certified waste audit.
//

import Foundation

enum WasteFootprintCalculator {

    // MARK: - Category generation (kg/month, before diversion)

    private static let paperGenerated = 3.0
    private static let glassGenerated = 2.0
    private static let organicGenerated = 8.0

    // MARK: - Landfill-bound kg/month per category

    private static func plasticLandfillKg(_ profile: UserWasteProfile) -> Double {
        let base: Double = [1.5, 4.0, 8.0][profile.plasticUsage]
        let reusableFactor: Double = [0.6, 1.0, 1.4][profile.reusableHabits]
        return base * reusableFactor
    }

    private static func paperLandfillKg(_ profile: UserWasteProfile) -> Double {
        let diversionFactor: Double = [0.1, 0.5, 1.0][profile.paperRecycling]
        return paperGenerated * diversionFactor
    }

    private static func glassLandfillKg(_ profile: UserWasteProfile) -> Double {
        let diversionFactor: Double = [0.05, 0.4, 1.0][profile.glassRecycling]
        return glassGenerated * diversionFactor
    }

    private static func organicLandfillKg(_ profile: UserWasteProfile) -> Double {
        let diversionFactor: Double = [0.1, 0.7, 1.0][profile.organicHandling]
        return organicGenerated * diversionFactor
    }

    private static func electronicsLandfillKg(_ profile: UserWasteProfile) -> Double {
        [0.3, 0.8, 2.0][profile.electronicsTurnover] // e-waste is heavy impact per kg (embedded resources)
    }

    private static func textileLandfillKg(_ profile: UserWasteProfile) -> Double {
        [0.5, 1.5, 3.0][profile.textileDisposal]
    }

    // MARK: - Main entry point

    static func calculate(_ profile: UserWasteProfile) -> WasteFootprintResult {
        let plastic = plasticLandfillKg(profile)
        let paper = paperLandfillKg(profile)
        let glass = glassLandfillKg(profile)
        let organic = organicLandfillKg(profile)
        let electronics = electronicsLandfillKg(profile)
        let textile = textileLandfillKg(profile)

        let total = plastic + paper + glass + organic + electronics + textile
        let generated = plasticLandfillKg(profile) / [0.6, 1.0, 1.4][profile.reusableHabits] // approx un-diverted plastic baseline
            + paperGenerated + glassGenerated + organicGenerated + electronics + textile
        let diverted = max(0, generated - total)
        let diversionRate = generated > 0 ? (diverted / generated) * 100 : 0

        let score = scoreFor(total: total)
        let sources = sourcesFor(plastic: plastic, paper: paper, glass: glass, organic: organic, electronics: electronics, textile: textile)
        let insight = insightFor(plastic: plastic, paper: paper, glass: glass, organic: organic, electronics: electronics, textile: textile)
        let roadmap = roadmapFor(profile: profile, plastic: plastic, organic: organic, electronics: electronics)

        return WasteFootprintResult(
            landfillKgPerMonth: (total * 10).rounded() / 10,
            diversionRatePercent: (diversionRate * 10).rounded() / 10,
            score: score,
            sources: sources,
            insight: insight,
            roadmap: roadmap
        )
    }

    // MARK: - Score
    // ~25 kg/month landfill-bound waste is a rough illustrative average;
    // less than that scores well, more scores worse.

    private static func scoreFor(total: Double) -> CarbonScore {
        let raw = 1000 - (total * 20)
        let value = Int(max(0, min(1000, raw)))
        let status: CarbonStatus
        switch value {
        case 750...1000: status = .excellent
        case 550..<750:  status = .good
        case 350..<550:  status = .fair
        default:          status = .poor
        }
        return CarbonScore(value: value, deltaYTD: 0, status: status)
    }

    // MARK: - Sources breakdown

    private static func sourcesFor(plastic: Double, paper: Double, glass: Double, organic: Double, electronics: Double, textile: Double) -> [CarbonSource] {
        let total = plastic + paper + glass + organic + electronics + textile
        guard total > 0 else { return [] }
        func pct(_ v: Double) -> Double { v / total }

        return [
            CarbonSource(name: "Plastic", percent: pct(plastic), color: .waste),
            CarbonSource(name: "Electronics", percent: pct(electronics), color: .energy),
            CarbonSource(name: "Textile", percent: pct(textile), color: .travel),
            CarbonSource(name: "Organic", percent: pct(organic), color: .production),
            CarbonSource(name: "Paper", percent: pct(paper), color: .transport),
            CarbonSource(name: "Glass", percent: pct(glass), color: .waste),
        ]
        .filter { $0.percent > 0 }
        .sorted { $0.percent > $1.percent }
    }

    // MARK: - AI insight

    private static func insightFor(plastic: Double, paper: Double, glass: Double, organic: Double, electronics: Double, textile: Double) -> AIInsight {
        let categories: [(String, Double)] = [
            ("plastic", plastic), ("paper", paper), ("glass", glass),
            ("organic", organic), ("electronics", electronics), ("textile", textile),
        ]
        let biggest = categories.max(by: { $0.1 < $1.1 })?.0 ?? "plastic"

        switch biggest {
        case "plastic":
            return AIInsight(
                headline: "Single-use plastic is your largest source of landfill waste.",
                recommendation: "Switching to a reusable bottle and bag can cut roughly 8 kg of waste and 500 liters of water per year.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "electronics":
            return AIInsight(
                headline: "Electronics turnover is your biggest waste lever.",
                recommendation: "Extending device lifespan by even one extra year meaningfully cuts e-waste — repair before replacing where you can.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "textile":
            return AIInsight(
                headline: "Clothing disposal is a bigger factor than you'd expect.",
                recommendation: "Donate or recycle clothes instead of trashing them — most textile waste is fully avoidable.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "organic":
            return AIInsight(
                headline: "Food waste is your largest landfill contributor.",
                recommendation: "Starting a compost bin diverts organic waste and cuts methane emissions from landfill.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        default:
            return AIInsight(
                headline: "Paper and glass recycling has room to improve.",
                recommendation: "Make recycling the default — keep a labeled bin next to your regular trash.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        }
    }

    // MARK: - Roadmap

    private static func roadmapFor(profile: UserWasteProfile, plastic: Double, organic: Double, electronics: Double) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline waste footprint measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if profile.reusableHabits == 2 {
            thisYear.append(.init(title: "Switch to a reusable bottle and bag", isComplete: false))
        }
        if profile.organicHandling != 0 {
            thisYear.append(.init(title: "Start composting food waste", isComplete: false))
        }
        if profile.electronicsTurnover == 2 {
            nextYear.append(.init(title: "Repair devices before replacing them", isComplete: false))
        }
        if profile.textileDisposal == 2 {
            nextYear.append(.init(title: "Donate clothes instead of trashing them", isComplete: false))
        }
        if nextYear.isEmpty {
            nextYear.append(.init(title: "Reassess waste footprint and set new target", isComplete: false))
        }

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }
}
