//
//  CarbonFootprintCalculator.swift
//  Carbonuxis
//
//  Converts a UserCarbonProfile into an estimated annual footprint.
//
//  IMPORTANT: the factors below are rounded, illustrative averages
//  (broadly consistent with public EPA / DEFRA / Our World in Data
//  reference ranges for an individual in a developed economy) — good
//  enough to rank a person's biggest levers and show relative progress.
//  They are NOT a certified carbon-accounting methodology. Before this
//  ships to real users, swap in a licensed factor set (e.g. DEFRA
//  conversion factors or a Climatiq/CoolClimate API) and say so in the
//  UI's methodology footnote.
//

import Foundation

struct CarbonFootprintResult {
    let totalTons: Double
    let score: CarbonScore
    let sources: [CarbonSource]
    let emissions: [EmissionPoint]
    let goal: ReductionGoal
    let insight: AIInsight
    let roadmap: [RoadmapYear]
}

enum CarbonFootprintCalculator {

    // MARK: - Category factors (tons CO2 / year)

    private static func homeEnergyTons(_ profile: UserCarbonProfile) -> Double {
        let base: Double = [0.5, 1.8, 1.8][profile.homeEnergySource]
        let heatingAdd: Double = [0.0, 1.1, 2.0][profile.heatingType]
        let household = max(1, profile.householdSize)
        // Shared appliances scale sub-linearly with household size.
        return (base + heatingAdd) / sqrt(Double(household))
    }

    private static func transportTons(_ profile: UserCarbonProfile) -> Double {
        guard profile.carType != 0 || profile.weeklyCarKm != 0 else { return 0.2 } // walking/transit baseline
        let carFactor: Double = [0.0, 1.0, 1.6][profile.carType]
        let distanceFactor: Double = [0.4, 1.0, 1.8][profile.weeklyCarKm]
        return carFactor * distanceFactor * 1.4
    }

    private static func flightTons(_ profile: UserCarbonProfile) -> Double {
        [0.0, 0.3, 1.2, 3.0][profile.flightsPerYear]
    }

    private static func dietTons(_ profile: UserCarbonProfile) -> Double {
        [1.3, 2.3, 3.3][profile.dietType]
    }

    private static func shoppingWasteTons(_ profile: UserCarbonProfile) -> Double {
        let shopping: Double = [0.4, 1.2, 2.5][profile.shoppingHabits]
        let waste: Double = [0.2, 0.5, 0.9][profile.recyclingHabits]
        return shopping + waste
    }

    // MARK: - Main entry point

    static func calculate(_ profile: UserCarbonProfile) -> CarbonFootprintResult {
        let energy = homeEnergyTons(profile)
        let transport = transportTons(profile)
        let flights = flightTons(profile)
        let diet = dietTons(profile)
        let shoppingWaste = shoppingWasteTons(profile)

        let total = energy + transport + flights + diet + shoppingWaste
        let roundedTotal = (total * 10).rounded() / 10

        let score = scoreFor(total: total)
        let sources = sourcesFor(energy: energy, transport: transport, flights: flights, diet: diet, shoppingWaste: shoppingWaste)
        let emissions = emissionsSeriesFor(annualTotal: total)
        let goal = goalFor(total: total)
        let insight = insightFor(profile: profile, energy: energy, transport: transport, flights: flights, diet: diet, shoppingWaste: shoppingWaste)
        let roadmap = roadmapFor(profile: profile, energy: energy, transport: transport, flights: flights, diet: diet)

        return CarbonFootprintResult(
            totalTons: roundedTotal,
            score: score,
            sources: sources,
            emissions: emissions,
            goal: goal,
            insight: insight,
            roadmap: roadmap
        )
    }

    // MARK: - Score
    // 1000 = ~0 t/yr (aspirational low), 0 = 10 t/yr or more.
    // For reference: global average ~4.7 t/yr per person (2023, Our World in Data);
    // Paris-aligned 2030 target is roughly ~2.3 t/yr per person.

    private static func scoreFor(total: Double) -> CarbonScore {
        let raw = 1000 - (total * 100)
        let value = Int(max(0, min(1000, raw)))
        let status: CarbonStatus
        switch value {
        case 750...1000: status = .excellent
        case 550..<750:  status = .good
        case 350..<550:  status = .fair
        default:          status = .poor
        }
        // deltaYTD is unknown on first run — shown as 0 until a second
        // calculation exists to compare against (wire to persisted history).
        return CarbonScore(value: value, deltaYTD: 0, status: status)
    }

    // MARK: - Sources breakdown

    private static func sourcesFor(energy: Double, transport: Double, flights: Double, diet: Double, shoppingWaste: Double) -> [CarbonSource] {
        let total = energy + transport + flights + diet + shoppingWaste
        guard total > 0 else { return [] }
        func pct(_ v: Double) -> Double { v / total }

        return [
            CarbonSource(name: "Home Energy", percent: pct(energy), color: .energy),
            CarbonSource(name: "Transport", percent: pct(transport), color: .transport),
            CarbonSource(name: "Diet & Food", percent: pct(diet), color: .production),
            CarbonSource(name: "Flights", percent: pct(flights), color: .travel),
            CarbonSource(name: "Shopping & Waste", percent: pct(shoppingWaste), color: .waste),
        ]
        .sorted { $0.percent > $1.percent }
    }

    // MARK: - Synthetic monthly series
    // No history exists yet on first run, so we show the current monthly
    // average flat, plus a light forecast trend toward the reduction goal —
    // this becomes a real tracked series once monthly check-ins exist.

    private static func emissionsSeriesFor(annualTotal: Double) -> [EmissionPoint] {
        let monthly = annualTotal / 12
        let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]
        let forecastMonths = ["Jul", "Aug"]
        var points: [EmissionPoint] = months.map {
            EmissionPoint(month: $0, tonsCO2: monthly, isForecast: false)
        }
        let forecastMonthly = monthly * 0.96 // modest projected improvement
        points += forecastMonths.map {
            EmissionPoint(month: $0, tonsCO2: forecastMonthly, isForecast: true)
        }
        return points
    }

    // MARK: - Reduction goal
    // Target: a 12% cut, matching the Paris-aligned pace used elsewhere in the product.

    private static func goalFor(total: Double) -> ReductionGoal {
        let target = total * 0.88
        return ReductionGoal(
            targetYear: Calendar.current.component(.year, from: Date()) + 1,
            currentTons: (total * 10).rounded() / 10,
            targetTons: (target * 10).rounded() / 10,
            reductionPercent: 12
        )
    }

    // MARK: - AI insight
    // Points at the single largest lever with a concrete, low-friction action.

    private static func insightFor(profile: UserCarbonProfile, energy: Double, transport: Double, flights: Double, diet: Double, shoppingWaste: Double) -> AIInsight {
        let categories: [(String, Double)] = [
            ("energy", energy), ("transport", transport), ("flights", flights),
            ("diet", diet), ("shoppingWaste", shoppingWaste),
        ]
        let biggest = categories.max(by: { $0.1 < $1.1 })?.0 ?? "energy"

        switch biggest {
        case "energy":
            return AIInsight(
                headline: "Home energy is your single biggest source of emissions.",
                recommendation: "Switch to a renewable electricity tariff, or ask about a heat pump if you're on gas or oil.",
                impactKgCO2: 900, savingEUR: 300, roiMonths: 18
            )
        case "transport":
            return AIInsight(
                headline: "Driving is your biggest lever — more than diet or flights combined.",
                recommendation: "Try replacing 2 car trips a week with transit, cycling, or carpooling.",
                impactKgCO2: 600, savingEUR: 450, roiMonths: 1
            )
        case "flights":
            return AIInsight(
                headline: "Air travel is driving most of your footprint this year.",
                recommendation: "Combine trips where possible, or offset unavoidable long-haul flights through a verified program.",
                impactKgCO2: 1100, savingEUR: 0, roiMonths: 0
            )
        case "diet":
            return AIInsight(
                headline: "Diet is your largest category — meat and dairy carry an outsized footprint.",
                recommendation: "Swap 2–3 meat meals a week for plant-based alternatives.",
                impactKgCO2: 400, savingEUR: 150, roiMonths: 1
            )
        default:
            return AIInsight(
                headline: "Shopping and waste habits are adding up more than you'd expect.",
                recommendation: "Buy secondhand where you can, and set up a weekly compost or recycling routine.",
                impactKgCO2: 300, savingEUR: 200, roiMonths: 3
            )
        }
    }

    // MARK: - Roadmap
    // A generic 2-step plan, weighted toward whichever categories are largest.

    private static func roadmapFor(profile: UserCarbonProfile, energy: Double, transport: Double, flights: Double, diet: Double) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline footprint measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if energy > 1.0 {
            thisYear.append(.init(title: "Switch to renewable electricity tariff", isComplete: false))
        }
        if transport > 1.0 {
            thisYear.append(.init(title: "Cut 2 car trips/week for transit or cycling", isComplete: false))
        }
        if diet > 2.0 {
            nextYear.append(.init(title: "Reduce meat consumption by half", isComplete: false))
        }
        if flights > 1.0 {
            nextYear.append(.init(title: "Offset or reduce long-haul flights", isComplete: false))
        }
        if nextYear.isEmpty {
            nextYear.append(.init(title: "Reassess footprint and set new target", isComplete: false))
        }

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }
}
