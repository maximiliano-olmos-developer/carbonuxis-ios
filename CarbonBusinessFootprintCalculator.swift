//
//  CarbonBusinessFootprintCalculator.swift
//  Carbonuxis
//
//  Converts a CompanyCarbonProfile into an estimated company-wide annual
//  footprint. Same disclaimer as the personal calculator applies, louder:
//
//  IMPORTANT: these are rounded, illustrative company-scale factors — good
//  for ranking which lever matters most and giving a directional score.
//  They are NOT a Scope 1/2/3 GHG Protocol accounting and must not be
//  presented to auditors, customers, or regulators as such. Before this
//  reaches a real EHS manager's ISO 14001 audit, swap in verified activity
//  data and a licensed emission-factor database.
//

import Foundation

enum CarbonBusinessFootprintCalculator {

    // MARK: - Scale anchors (rough headcount per employee-count bucket, for per-site/per-vehicle math)

    private static func employeeCountEstimate(_ profile: CompanyCarbonProfile) -> Double {
        [25.0, 250.0, 2500.0, 8000.0][profile.employeeCount]
    }

    private static func facilityCountEstimate(_ profile: CompanyCarbonProfile) -> Double {
        [1.0, 3.5, 13.0, 30.0][profile.facilityCount]
    }

    // MARK: - Category factors (tons CO2 / year, company-wide)

    private static func facilityEnergyTons(_ profile: CompanyCarbonProfile) -> Double {
        let perFacility: Double = [15.0, 55.0, 90.0][profile.energySource]
        return perFacility * facilityCountEstimate(profile)
    }

    private static func productionTons(_ profile: CompanyCarbonProfile) -> Double {
        let employees = employeeCountEstimate(profile)
        let perEmployee: Double = [0.5, 3.0, 9.0][profile.productionIntensity]
        return employees * perEmployee
    }

    private static func fleetTons(_ profile: CompanyCarbonProfile) -> Double {
        let perVehicle = 6.5 // avg light commercial vehicle, ~25,000 km/yr
        let vehicleCountEstimate: Double = [0, 5, 30, 90][profile.fleetSize]
        return vehicleCountEstimate * perVehicle
    }

    private static func businessTravelTons(_ profile: CompanyCarbonProfile) -> Double {
        let employees = employeeCountEstimate(profile)
        let perEmployeeFactor: Double = [0.0, 0.15, 0.6][profile.businessTravel]
        return employees * perEmployeeFactor
    }

    private static func wasteTons(_ profile: CompanyCarbonProfile) -> Double {
        let perFacility: Double = [2.0, 5.0, 9.0][profile.wasteManagement]
        return perFacility * facilityCountEstimate(profile)
    }

    // MARK: - Main entry point

    static func calculate(_ profile: CompanyCarbonProfile) -> CarbonFootprintResult {
        let energy = facilityEnergyTons(profile)
        let production = productionTons(profile)
        let fleet = fleetTons(profile)
        let travel = businessTravelTons(profile)
        let waste = wasteTons(profile)

        let total = energy + production + fleet + travel + waste
        let roundedTotal = (total * 10).rounded() / 10
        let employees = employeeCountEstimate(profile)

        let score = scoreFor(totalTons: total, employees: employees, certifications: profile.certifications)
        let sources = sourcesFor(energy: energy, production: production, fleet: fleet, travel: travel, waste: waste)
        let emissions = emissionsSeriesFor(annualTotal: total)
        let goal = goalFor(total: total)
        let insight = insightFor(profile: profile, energy: energy, production: production, fleet: fleet, travel: travel, waste: waste)
        let roadmap = roadmapFor(profile: profile, energy: energy, production: production, fleet: fleet)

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
    // Normalized by emissions-per-employee (intensity), not raw tons — so a
    // 20-person office and a 5,000-person plant are scored on a comparable
    // scale. Certifications nudge the score up: they usually correlate with
    // (and reinforce) better underlying management practices.

    private static func scoreFor(totalTons: Double, employees: Double, certifications: Int) -> CarbonScore {
        let intensity = totalTons / max(employees, 1) // tons CO2 per employee per year
        var raw = 1000 - (intensity * 60)
        raw += Double([0, 15, 40, 70][certifications]) // certification bonus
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

    private static func sourcesFor(energy: Double, production: Double, fleet: Double, travel: Double, waste: Double) -> [CarbonSource] {
        let total = energy + production + fleet + travel + waste
        guard total > 0 else { return [] }
        func pct(_ v: Double) -> Double { v / total }

        return [
            CarbonSource(name: "Facility Energy", percent: pct(energy), color: .energy),
            CarbonSource(name: "Production", percent: pct(production), color: .production),
            CarbonSource(name: "Fleet", percent: pct(fleet), color: .transport),
            CarbonSource(name: "Business Travel", percent: pct(travel), color: .travel),
            CarbonSource(name: "Waste", percent: pct(waste), color: .waste),
        ]
        .sorted { $0.percent > $1.percent }
    }

    // MARK: - Synthetic monthly series

    private static func emissionsSeriesFor(annualTotal: Double) -> [EmissionPoint] {
        let monthly = annualTotal / 12
        let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun"]
        let forecastMonths = ["Jul", "Aug"]
        var points: [EmissionPoint] = months.map {
            EmissionPoint(month: $0, tonsCO2: monthly, isForecast: false)
        }
        let forecastMonthly = monthly * 0.96
        points += forecastMonths.map {
            EmissionPoint(month: $0, tonsCO2: forecastMonthly, isForecast: true)
        }
        return points
    }

    // MARK: - Reduction goal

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

    private static func insightFor(profile: CompanyCarbonProfile, energy: Double, production: Double, fleet: Double, travel: Double, waste: Double) -> AIInsight {
        let categories: [(String, Double)] = [
            ("energy", energy), ("production", production), ("fleet", fleet),
            ("travel", travel), ("waste", waste),
        ]
        let biggest = categories.max(by: { $0.1 < $1.1 })?.0 ?? "energy"

        switch biggest {
        case "energy":
            return AIInsight(
                headline: "Facility energy is your largest source of emissions across sites.",
                recommendation: "Start an energy audit at your highest-consumption facility and evaluate a renewable power purchase agreement.",
                impactKgCO2: 12000, savingEUR: 8000, roiMonths: 24
            )
        case "production":
            return AIInsight(
                headline: "Production processes drive most of your footprint — typical for your operation type.",
                recommendation: "Evaluate process efficiency upgrades and heat recovery at your primary production line.",
                impactKgCO2: 20000, savingEUR: 5000, roiMonths: 30
            )
        case "fleet":
            return AIInsight(
                headline: "Your vehicle fleet is a bigger lever than facility energy right now.",
                recommendation: "Pilot electrifying your shortest, highest-frequency delivery or commute routes first.",
                impactKgCO2: 9000, savingEUR: 6000, roiMonths: 18
            )
        case "travel":
            return AIInsight(
                headline: "Business travel is adding up more than expected for your headcount.",
                recommendation: "Set a travel policy defaulting to rail or video conferencing under a defined distance threshold.",
                impactKgCO2: 4000, savingEUR: 15000, roiMonths: 1
            )
        default:
            return AIInsight(
                headline: "Waste management varies a lot across your sites.",
                recommendation: "Standardize the recycling and composting program that's working at your best site across all locations.",
                impactKgCO2: 3000, savingEUR: 2000, roiMonths: 6
            )
        }
    }

    // MARK: - Roadmap

    private static func roadmapFor(profile: CompanyCarbonProfile, energy: Double, production: Double, fleet: Double) -> [RoadmapYear] {
        let year = Calendar.current.component(.year, from: Date())
        var thisYear: [RoadmapItem] = [.init(title: "Baseline company footprint measured", isComplete: true)]
        var nextYear: [RoadmapItem] = []

        if profile.certifications == 0 {
            thisYear.append(.init(title: "Scope ISO 14001 or GHG Protocol readiness assessment", isComplete: false))
        }
        if energy > production && energy > fleet {
            thisYear.append(.init(title: "Energy audit at highest-consumption facility", isComplete: false))
        }
        if fleet > 0 {
            nextYear.append(.init(title: "Pilot fleet electrification on highest-mileage routes", isComplete: false))
        }
        if profile.wasteManagement != 0 {
            nextYear.append(.init(title: "Standardize waste program across all sites", isComplete: false))
        }
        if nextYear.isEmpty {
            nextYear.append(.init(title: "Reassess footprint and set next-year target", isComplete: false))
        }

        return [
            RoadmapYear(year: year, items: thisYear),
            RoadmapYear(year: year + 1, items: nextYear),
        ]
    }
}
