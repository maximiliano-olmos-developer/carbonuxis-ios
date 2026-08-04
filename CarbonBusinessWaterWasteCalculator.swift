//
//  CarbonBusinessWaterWasteCalculator.swift
//  Carbonuxis
//
//  Converts the Business questionnaire's Water and Waste answers into the
//  same WaterFootprintResult / WasteFootprintResult types the Personal flow
//  uses - so the existing WaterDashboardView / WasteDashboardView work
//  unmodified for companies too.
//
//  IMPORTANT: same disclaimer as the personal calculators - these are
//  rounded, illustrative company-scale estimates from self-reported answer
//  buckets, not a certified water or waste audit.
//

import Foundation

enum CarbonBusinessWaterWasteCalculator {

    // MARK: - Water

    static func calculateWater(_ profile: CompanyCarbonProfile) -> WaterFootprintResult {
        let annualM3: Double = [500, 5_000, 25_000, 80_000][profile.waterConsumption]
        let litersPerDay = (annualM3 * 1000) / 365
        let employees = employeeCountEstimate(profile)
        let averageLitersPerDay = employees * 180

        let intensity = litersPerDay / max(employees, 1)
        let sourceBonus: Double = [0, 5, 40, 15][profile.waterSource]
        let raw = 1000 - (intensity * 2) + sourceBonus
        let value = Int(max(0, min(1000, raw)))
        let score = CarbonScore(value: value, deltaYTD: 0, status: statusFor(value))

        let annualCost: Double = [2_500, 12_500, 60_000, 150_000][profile.waterCost]
        let insight = waterInsight(profile: profile, annualM3: annualM3, annualCost: annualCost)

        return WaterFootprintResult(
            totalLitersPerDay: litersPerDay.rounded(),
            averageLitersPerDay: averageLitersPerDay.rounded(),
            score: score,
            hydrationTargetLiters: 0,
            sources: [CarbonSource(name: "Company Operations", percent: 1.0, color: .energy)],
            insight: insight,
            roadmap: waterRoadmap(profile: profile)
        )
    }

    private static func waterInsight(profile: CompanyCarbonProfile, annualM3: Double, annualCost: Double) -> AIInsight {
        let potentialSavingPercent = profile.waterSource == 2 ? 8 : 18
        let savingEUR = Int(annualCost * Double(potentialSavingPercent) / 100)
        return AIInsight(
            headline: "Your company uses approximately \(Int(annualM3)) cubic meters of water per year - an estimated \(potentialSavingPercent) percent reduction opportunity.",
            recommendation: profile.waterSource == 0
                ? "Installing independent meters by area and monitoring for leaks typically surfaces the fastest wins."
                : "Auditing high-consumption processes and formalizing a water reduction target is the next step.",
            impactKgCO2: 0, savingEUR: savingEUR, roiMonths: 12
        )
    }

    private static func waterRoadmap(profile: CompanyCarbonProfile) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline water consumption measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if profile.waterSource != 2 {
            thisYear.append(.init(title: "Assess feasibility of water recycling for key processes", isComplete: false))
        }
        thisYear.append(.init(title: "Install area-level water metering", isComplete: false))
        nextYear.append(.init(title: "Set an annual water reduction target", isComplete: false))

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }

    // MARK: - Waste

    static func calculateWaste(_ profile: CompanyCarbonProfile) -> WasteFootprintResult {
        let annualTons: Double = [5, 25, 100, 300][profile.wasteGenerated]
        let kgPerMonth = (annualTons * 1000) / 12
        let diversionRate: Double = [80, 45, 15][profile.wasteSorting]
        let landfillKgPerMonth = kgPerMonth * (1 - diversionRate / 100)

        let employees = employeeCountEstimate(profile)
        let intensity = landfillKgPerMonth / max(employees, 1)
        let raw = 1000 - (intensity * 15)
        let value = Int(max(0, min(1000, raw)))
        let score = CarbonScore(value: value, deltaYTD: 0, status: statusFor(value))

        let annualCost: Double = [2_500, 12_500, 60_000, 150_000][profile.wasteCost]
        let insight = wasteInsight(profile: profile, annualTons: annualTons, annualCost: annualCost, diversionRate: diversionRate)

        return WasteFootprintResult(
            landfillKgPerMonth: (landfillKgPerMonth * 10).rounded() / 10,
            diversionRatePercent: diversionRate,
            score: score,
            sources: [CarbonSource(name: "Company Operations", percent: 1.0, color: .waste)],
            insight: insight,
            roadmap: wasteRoadmap(profile: profile)
        )
    }

    private static func wasteInsight(profile: CompanyCarbonProfile, annualTons: Double, annualCost: Double, diversionRate: Double) -> AIInsight {
        let potentialSavingPercent = profile.wasteSorting == 0 ? 8 : 22
        let savingEUR = Int(annualCost * Double(potentialSavingPercent) / 100)
        return AIInsight(
            headline: "Your company generates approximately \(Int(annualTons)) tons of waste per year, with a \(Int(diversionRate)) percent diversion rate.",
            recommendation: profile.wasteSorting == 2
                ? "Introducing separated bins by material type at your largest site is typically the fastest way to raise the diversion rate."
                : "Negotiating separate contracts by waste type often uncovers the biggest cost savings once sorting is already in place.",
            impactKgCO2: 0, savingEUR: savingEUR, roiMonths: 9
        )
    }

    private static func wasteRoadmap(profile: CompanyCarbonProfile) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline waste generation measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if profile.wasteSorting != 0 {
            thisYear.append(.init(title: "Introduce material-separated bins at highest-volume site", isComplete: false))
        }
        nextYear.append(.init(title: "Set a Zero Waste or diversion-rate target", isComplete: false))

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }

    // MARK: - Shared

    private static func employeeCountEstimate(_ profile: CompanyCarbonProfile) -> Double {
        [25.0, 250.0, 2500.0, 8000.0][profile.employeeCount]
    }

    private static func statusFor(_ value: Int) -> CarbonStatus {
        switch value {
        case 750...1000: return .excellent
        case 550..<750:  return .good
        case 350..<550:  return .fair
        default:          return .poor
        }
    }
}
