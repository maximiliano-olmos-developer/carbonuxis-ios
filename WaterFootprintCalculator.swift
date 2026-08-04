//
//  WaterFootprintCalculator.swift
//  Carbonuxis
//
//  IMPORTANT: like the carbon calculator, these are rounded, illustrative
//  averages (direct household use is fairly well-documented; the indirect/
//  embedded water figures for diet and goods are broad public estimates,
//  which vary a lot by source and methodology). Good for showing relative
//  impact and a directional score — not a certified water audit.
//

import Foundation

enum WaterFootprintCalculator {

    // MARK: - Direct use (liters/day)

    private static func showerLiters(_ profile: UserWaterProfile) -> Double {
        [30.0, 60.0, 100.0][profile.showerLength]
    }

    private static func laundryLiters(_ profile: UserWaterProfile) -> Double {
        let loadsPerWeek: Double = [2.5, 5.0, 7.0][profile.laundryFrequency]
        let litersPerLoad = 50.0
        return (loadsPerWeek * litersPerLoad) / 7.0
    }

    private static func dishwashingLiters(_ profile: UserWaterProfile) -> Double {
        [15.0, 20.0, 35.0][profile.dishwashing]
    }

    private static func gardenPoolLiters(_ profile: UserWaterProfile) -> Double {
        [0.0, 40.0, 120.0][profile.gardenOrPool]
    }

    // MARK: - Indirect / embedded use (liters/day) — from the carbon profile's diet & shopping answers

    private static func dietLiters(_ carbonProfile: UserCarbonProfile) -> Double {
        [1400.0, 2400.0, 3600.0][carbonProfile.dietType]
    }

    private static func shoppingLiters(_ carbonProfile: UserCarbonProfile) -> Double {
        [200.0, 500.0, 900.0][carbonProfile.shoppingHabits]
    }

    // MARK: - Hydration target (physiological need, separate from footprint)

    private static func hydrationTargetLiters(_ profile: UserWaterProfile) -> Double {
        let weightKg: Double = [50.0, 70.0, 90.0, 110.0][profile.bodyWeight]
        let baseline = weightKg * 0.035
        let activityBonus: Double = [0.0, 0.5, 1.0][profile.activityLevel]
        let climateBonus: Double = [0.0, 0.3, 0.7][profile.climate]
        return baseline + activityBonus + climateBonus
    }

    // MARK: - Main entry point

    static func calculate(waterProfile: UserWaterProfile, carbonProfile: UserCarbonProfile) -> WaterFootprintResult {
        let shower = showerLiters(waterProfile)
        let laundry = laundryLiters(waterProfile)
        let dishwashing = dishwashingLiters(waterProfile)
        let gardenPool = gardenPoolLiters(waterProfile)
        let diet = dietLiters(carbonProfile)
        let shopping = shoppingLiters(carbonProfile)

        let total = shower + laundry + dishwashing + gardenPool + diet + shopping
        let averageBenchmark = 5200.0 // rough illustrative reference point

        let score = scoreFor(total: total)
        let sources = sourcesFor(shower: shower, laundry: laundry, dishwashing: dishwashing, gardenPool: gardenPool, diet: diet, shopping: shopping)
        let hydration = hydrationTargetLiters(waterProfile)
        let insight = insightFor(shower: shower, laundry: laundry, dishwashing: dishwashing, gardenPool: gardenPool, diet: diet, shopping: shopping)
        let roadmap = roadmapFor(waterProfile: waterProfile, shower: shower, laundry: laundry, diet: diet)

        return WaterFootprintResult(
            totalLitersPerDay: total.rounded(),
            averageLitersPerDay: averageBenchmark,
            score: score,
            hydrationTargetLiters: (hydration * 10).rounded() / 10,
            sources: sources,
            insight: insight,
            roadmap: roadmap
        )
    }

    // MARK: - Score
    // 1000 = near-zero footprint (aspirational), 0 at ~10,000 L/day.
    // The ~5,200 L/day benchmark lands around the middle of the "good" band,
    // matching "below average = good" intuition.

    private static func scoreFor(total: Double) -> CarbonScore {
        let raw = 1000 - (total * 0.1)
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

    private static func sourcesFor(shower: Double, laundry: Double, dishwashing: Double, gardenPool: Double, diet: Double, shopping: Double) -> [CarbonSource] {
        let total = shower + laundry + dishwashing + gardenPool + diet + shopping
        guard total > 0 else { return [] }
        func pct(_ v: Double) -> Double { v / total }

        return [
            CarbonSource(name: "Diet (indirect)", percent: pct(diet), color: .production),
            CarbonSource(name: "Shopping (indirect)", percent: pct(shopping), color: .waste),
            CarbonSource(name: "Shower", percent: pct(shower), color: .energy),
            CarbonSource(name: "Laundry", percent: pct(laundry), color: .transport),
            CarbonSource(name: "Dishwashing", percent: pct(dishwashing), color: .travel),
            CarbonSource(name: "Garden / Pool", percent: pct(gardenPool), color: .waste),
        ]
        .filter { $0.percent > 0 }
        .sorted { $0.percent > $1.percent }
    }

    // MARK: - AI insight

    private static func insightFor(shower: Double, laundry: Double, dishwashing: Double, gardenPool: Double, diet: Double, shopping: Double) -> AIInsight {
        let categories: [(String, Double)] = [
            ("shower", shower), ("laundry", laundry), ("dishwashing", dishwashing),
            ("gardenPool", gardenPool), ("diet", diet), ("shopping", shopping),
        ]
        let biggest = categories.max(by: { $0.1 < $1.1 })?.0 ?? "diet"

        switch biggest {
        case "diet":
            return AIInsight(
                headline: "Diet accounts for the largest share of your water footprint.",
                recommendation: "Swap 2–3 meat meals a week for plant-based alternatives — meat production is highly water-intensive.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "shopping":
            return AIInsight(
                headline: "Clothing and goods purchases are a bigger lever than you'd expect.",
                recommendation: "Buy secondhand where you can — a single new cotton t-shirt takes roughly 2,700 liters to produce.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "shower":
            return AIInsight(
                headline: "Showers are your biggest direct water use.",
                recommendation: "Shortening showers to under 5 minutes can meaningfully cut daily direct use.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "laundry":
            return AIInsight(
                headline: "Laundry frequency is driving a large share of your direct water use.",
                recommendation: "Wait for full loads instead of running smaller, more frequent cycles.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        case "gardenPool":
            return AIInsight(
                headline: "Garden or pool maintenance is a major direct water draw.",
                recommendation: "Water your garden in the early morning or evening to reduce evaporation loss.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        default:
            return AIInsight(
                headline: "Dishwashing is adding up more than expected.",
                recommendation: "Only run the dishwasher on full loads, or switch from hand-washing to an efficient dishwasher.",
                impactKgCO2: 0, savingEUR: 0, roiMonths: 0
            )
        }
    }

    // MARK: - Roadmap

    private static func roadmapFor(waterProfile: UserWaterProfile, shower: Double, laundry: Double, diet: Double) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline water footprint measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if waterProfile.showerLength == 2 {
            thisYear.append(.init(title: "Shorten showers to under 5 minutes", isComplete: false))
        }
        if waterProfile.laundryFrequency == 2 {
            thisYear.append(.init(title: "Run laundry only on full loads", isComplete: false))
        }
        if diet > 2800 {
            nextYear.append(.init(title: "Reduce meat consumption by half", isComplete: false))
        }
        if waterProfile.gardenOrPool == 2 {
            nextYear.append(.init(title: "Water garden during low-evaporation hours", isComplete: false))
        }
        if nextYear.isEmpty {
            nextYear.append(.init(title: "Reassess water footprint and set new target", isComplete: false))
        }

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }
}
