//
//  CarbonBusinessQuestionnaireModels.swift
//  Carbonuxis
//
//  Onboarding questionnaire for the Business flow. Written for whoever
//  actually fills this out at a company: the owner of a small shop, or the
//  risk-prevention / EHS (Environmental, Health & Safety) manager at a
//  larger industrial site — people who know headcount, facilities, and
//  fleet, but aren't carbon accountants.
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
    ]
}
