//
//  CarbonBusinessQuestionnaireModels.swift
//  Carbonuxis
//
//  Onboarding questionnaire for the Business flow. Written for whoever
//  actually fills this out at a company: the owner of a small shop, or the
//  risk-prevention / EHS (Environmental, Health & Safety) manager at a
//  larger industrial site — people who know headcount, facilities, water
//  bills, and waste contracts, but aren't carbon accountants.
//
//  Scoped to the minimum viable set of questions per pillar (Carbon, Water,
//  Waste) — enough to produce a real three-pillar business dashboard without
//  turning onboarding into a 40-question audit. The fuller commercial/sales
//  discovery questionnaire (pricing sensitivity, audit pain points, etc.)
//  is a separate conversation, not app UI.
//

import Foundation

// MARK: - Question definition

struct CarbonBusinessQuestion: Identifiable {
    let id: CarbonBusinessQuestionID
    let title: String
    let subtitle: String?
    let icon: String
    let options: [CarbonAnswerOption]
}

enum CarbonBusinessQuestionID: String, CaseIterable {
    case industry
    case employees
    case facilities
    case energySource
    case productionIntensity
    case fleet
    case businessTravel
    case wasteManagement
    case certifications
    case waterConsumption
    case waterCost
    case waterSource
    case wasteGenerated
    case wasteCost
    case wasteSorting
    case primaryGoal
}

// MARK: - Collected answers (raw company profile)

struct CompanyCarbonProfile: Codable {
    var industry: Int = 0
    var employeeCount: Int = 0
    var facilityCount: Int = 0
    var energySource: Int = 1
    var productionIntensity: Int = 1
    var fleetSize: Int = 0
    var businessTravel: Int = 1
    var wasteManagement: Int = 1
    var certifications: Int = 0

    // Water pillar (MVP subset)
    var waterConsumption: Int = 1
    var waterCost: Int = 1
    var waterSource: Int = 0

    // Waste pillar (MVP subset)
    var wasteGenerated: Int = 1
    var wasteCost: Int = 1
    var wasteSorting: Int = 1

    // Informational — not scored, tailors the AI insight tone
    var primaryGoal: Int = 0

    var isComplete = false
}

// MARK: - The questionnaire script

enum CarbonBusinessQuestionnaire {
    static let questions: [CarbonBusinessQuestion] = [
        CarbonBusinessQuestion(
            id: .industry,
            title: "What industry is your company in?",
            subtitle: nil,
            icon: "building.2.fill",
            options: [
                .init(label: "Manufacturing / Industrial", detail: nil, icon: "gearshape.2.fill"),
                .init(label: "Aerospace / Automotive", detail: nil, icon: "airplane"),
                .init(label: "Energy / Oil & Gas / Chemical", detail: nil, icon: "flame.fill"),
                .init(label: "Construction / Logistics", detail: nil, icon: "truck.box.fill"),
                .init(label: "Office / Services / Other", detail: nil, icon: "building.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .employees,
            title: "How many employees does your company have?",
            subtitle: nil,
            icon: "person.3.fill",
            options: [
                .init(label: "Under 50", detail: nil, icon: "person.2.fill"),
                .init(label: "50–500", detail: nil, icon: "person.3.fill"),
                .init(label: "500–5,000", detail: nil, icon: "person.3.sequence.fill"),
                .init(label: "5,000+", detail: nil, icon: "building.2.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .facilities,
            title: "How many facilities or sites do you operate?",
            subtitle: "Plants, warehouses, offices, or branches.",
            icon: "map.fill",
            options: [
                .init(label: "Just 1", detail: nil, icon: "mappin.circle.fill"),
                .init(label: "2–5", detail: nil, icon: "mappin.and.ellipse"),
                .init(label: "6–20", detail: nil, icon: "map.fill"),
                .init(label: "20+", detail: nil, icon: "globe"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .energySource,
            title: "How is your energy sourced?",
            subtitle: nil,
            icon: "bolt.fill",
            options: [
                .init(label: "Renewable / green energy contract", detail: nil, icon: "leaf.fill"),
                .init(label: "Standard grid mix", detail: nil, icon: "powerplug.fill"),
                .init(label: "Mostly fossil (on-site generation, gas, oil)", detail: nil, icon: "flame.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .productionIntensity,
            title: "How production/process-intensive is your operation?",
            subtitle: "This drives most Scope 1 emissions for industrial companies.",
            icon: "gearshape.fill",
            options: [
                .init(label: "Low — mostly office or service work", detail: nil, icon: "desktopcomputer"),
                .init(label: "Moderate — some manufacturing or processing", detail: nil, icon: "wrench.and.screwdriver.fill"),
                .init(label: "Heavy — continuous industrial production", detail: nil, icon: "flame.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .fleet,
            title: "How large is your vehicle fleet?",
            subtitle: "Company cars, delivery vans, trucks, or heavy equipment.",
            icon: "car.2.fill",
            options: [
                .init(label: "No fleet", detail: nil, icon: "car.fill"),
                .init(label: "1–10 vehicles", detail: nil, icon: "car.side.fill"),
                .init(label: "11–50 vehicles", detail: nil, icon: "truck.box.fill"),
                .init(label: "50+ vehicles", detail: nil, icon: "shippingbox.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .businessTravel,
            title: "How often does staff travel for business (flights)?",
            subtitle: nil,
            icon: "airplane",
            options: [
                .init(label: "Rarely or never", detail: nil, icon: "airplane.departure"),
                .init(label: "Occasional — a few trips a year", detail: nil, icon: "airplane"),
                .init(label: "Frequent — regular flying for multiple staff", detail: nil, icon: "globe.europe.africa.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .wasteManagement,
            title: "How is waste managed across your sites?",
            subtitle: nil,
            icon: "arrow.3.trianglepath",
            options: [
                .init(label: "Consistent recycling / waste program", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Partial — some sites, not all", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "No formal program", detail: nil, icon: "trash.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .certifications,
            title: "Do you currently hold any of these certifications?",
            subtitle: nil,
            icon: "checkmark.seal.fill",
            options: [
                .init(label: "None yet", detail: nil, icon: "circle"),
                .init(label: "ISO 9001 (Quality) only", detail: nil, icon: "checkmark.seal"),
                .init(label: "ISO 14001 or 50001 (Environmental/Energy)", detail: nil, icon: "checkmark.seal.fill"),
                .init(label: "Multiple / advanced (ISO + GHG Protocol, CSRD, etc.)", detail: nil, icon: "rosette"),
            ]
        ),

        // MARK: Water pillar

        CarbonBusinessQuestion(
            id: .waterConsumption,
            title: "What's your company's annual water consumption?",
            subtitle: nil,
            icon: "drop.fill",
            options: [
                .init(label: "Under 1,000 m³/year", detail: nil, icon: "drop"),
                .init(label: "1,000–10,000 m³/year", detail: nil, icon: "drop.fill"),
                .init(label: "10,000–50,000 m³/year", detail: nil, icon: "drop.circle.fill"),
                .init(label: "Over 50,000 m³/year", detail: nil, icon: "cloud.rain.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .waterCost,
            title: "How much do you currently pay for water annually?",
            subtitle: nil,
            icon: "eurosign.circle.fill",
            options: [
                .init(label: "Under €5,000", detail: nil, icon: "eurosign.circle"),
                .init(label: "€5,000–20,000", detail: nil, icon: "eurosign.circle.fill"),
                .init(label: "€20,000–100,000", detail: nil, icon: "banknote.fill"),
                .init(label: "Over €100,000", detail: nil, icon: "banknote.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .waterSource,
            title: "Where does your water come from?",
            subtitle: nil,
            icon: "spigot.fill",
            options: [
                .init(label: "Public network", detail: nil, icon: "spigot.fill"),
                .init(label: "Own well", detail: nil, icon: "mountain.2.fill"),
                .init(label: "Recycled water", detail: nil, icon: "arrow.3.trianglepath"),
                .init(label: "Mixed sources", detail: nil, icon: "shuffle"),
            ]
        ),

        // MARK: Waste pillar

        CarbonBusinessQuestion(
            id: .wasteGenerated,
            title: "How much waste does your company generate annually?",
            subtitle: nil,
            icon: "trash.fill",
            options: [
                .init(label: "Under 10 tons/year", detail: nil, icon: "trash"),
                .init(label: "10–50 tons/year", detail: nil, icon: "trash.fill"),
                .init(label: "50–200 tons/year", detail: nil, icon: "shippingbox.fill"),
                .init(label: "Over 200 tons/year", detail: nil, icon: "shippingbox.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .wasteCost,
            title: "How much do you currently pay for waste management annually?",
            subtitle: nil,
            icon: "eurosign.circle.fill",
            options: [
                .init(label: "Under €5,000", detail: nil, icon: "eurosign.circle"),
                .init(label: "€5,000–20,000", detail: nil, icon: "eurosign.circle.fill"),
                .init(label: "€20,000–100,000", detail: nil, icon: "banknote.fill"),
                .init(label: "Over €100,000", detail: nil, icon: "banknote.fill"),
            ]
        ),
        CarbonBusinessQuestion(
            id: .wasteSorting,
            title: "How well is your waste sorted for recycling?",
            subtitle: nil,
            icon: "arrow.3.trianglepath",
            options: [
                .init(label: "Well-sorted, high recycling rate", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Partially sorted", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Mostly unsorted", detail: nil, icon: "trash.fill"),
            ]
        ),

        // MARK: Goal (informational)

        CarbonBusinessQuestion(
            id: .primaryGoal,
            title: "What's your main goal with sustainability tracking?",
            subtitle: nil,
            icon: "target",
            options: [
                .init(label: "Reduce operating costs", detail: nil, icon: "eurosign.circle.fill"),
                .init(label: "ISO certification compliance", detail: nil, icon: "checkmark.seal.fill"),
                .init(label: "ESG reporting for stakeholders", detail: nil, icon: "doc.text.fill"),
                .init(label: "Reduce carbon emissions", detail: nil, icon: "leaf.fill"),
            ]
        ),
    ]
}
