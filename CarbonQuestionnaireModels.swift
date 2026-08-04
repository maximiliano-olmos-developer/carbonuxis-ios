//
//  CarbonQuestionnaireModels.swift
//  Carbonuxis
//
//  The onboarding questionnaire that turns "a person's life" into a
//  personal carbon profile. Each question maps to one lever in the
//  footprint calculation (see CarbonFootprintCalculator.swift).
//

import Foundation

// MARK: - Question definition

struct CarbonQuestion: Identifiable {
    let id: CarbonQuestionID
    let title: String
    let subtitle: String?
    let icon: String              // SF Symbol
    let options: [CarbonAnswerOption]
}

enum CarbonQuestionID: String, CaseIterable {
    case household
    case homeEnergy
    case heating
    case car
    case carDistance
    case flights
    case diet
    case shopping
    case waste
}

struct CarbonAnswerOption: Identifiable, Hashable {
    let id = UUID()
    let label: String
    let detail: String?
    let icon: String
}

// MARK: - Collected answers (raw profile)

struct UserCarbonProfile: Codable {
    var householdSize: Int = 1
    var homeEnergySource: Int = 1     // 0 = renewable, 1 = mixed grid, 2 = mostly fossil
    var heatingType: Int = 1          // 0 = efficient/heat pump, 1 = gas, 2 = oil/inefficient
    var carType: Int = 1              // 0 = none/electric, 1 = average, 2 = large/SUV
    var weeklyCarKm: Int = 1          // 0 = <50km, 1 = 50-150km, 2 = 150km+
    var flightsPerYear: Int = 0       // 0 = none, 1 = 1-2 short, 2 = 3-5 or long-haul, 3 = frequent
    var dietType: Int = 1             // 0 = vegan/vegetarian, 1 = average, 2 = meat-heavy
    var shoppingHabits: Int = 1       // 0 = minimal/secondhand, 1 = moderate, 2 = frequent new
    var recyclingHabits: Int = 1      // 0 = consistent, 1 = sometimes, 2 = rarely

    var isComplete = false
}

// MARK: - The questionnaire script

enum CarbonQuestionnaire {
    static let questions: [CarbonQuestion] = [
        CarbonQuestion(
            id: .household,
            title: "How many people live in your household?",
            subtitle: "Shared energy use gets split across everyone at home.",
            icon: "house.fill",
            options: [
                .init(label: "Just me", detail: nil, icon: "person.fill"),
                .init(label: "2 people", detail: nil, icon: "person.2.fill"),
                .init(label: "3–4 people", detail: nil, icon: "person.3.fill"),
                .init(label: "5+ people", detail: nil, icon: "person.3.sequence.fill"),
            ]
        ),
        CarbonQuestion(
            id: .homeEnergy,
            title: "Where does your home's electricity come from?",
            subtitle: nil,
            icon: "bolt.fill",
            options: [
                .init(label: "Renewable / green tariff", detail: "Solar, wind, or certified green plan", icon: "leaf.fill"),
                .init(label: "Standard grid mix", detail: "Whatever the utility provides by default", icon: "powerplug.fill"),
                .init(label: "Not sure", detail: "Treat as standard grid mix", icon: "questionmark.circle"),
            ]
        ),
        CarbonQuestion(
            id: .heating,
            title: "How is your home heated?",
            subtitle: nil,
            icon: "thermometer.sun.fill",
            options: [
                .init(label: "Heat pump / electric, efficient", detail: nil, icon: "fanblades.fill"),
                .init(label: "Natural gas", detail: nil, icon: "flame.fill"),
                .init(label: "Oil / older system", detail: nil, icon: "drop.fill"),
            ]
        ),
        CarbonQuestion(
            id: .car,
            title: "What do you drive?",
            subtitle: nil,
            icon: "car.fill",
            options: [
                .init(label: "No car / electric vehicle", detail: nil, icon: "bolt.car.fill"),
                .init(label: "Average petrol/diesel car", detail: nil, icon: "car.fill"),
                .init(label: "Large car or SUV", detail: nil, icon: "truck.box.fill"),
            ]
        ),
        CarbonQuestion(
            id: .carDistance,
            title: "About how far do you drive per week?",
            subtitle: nil,
            icon: "road.lanes",
            options: [
                .init(label: "Under 50 km", detail: nil, icon: "figure.walk"),
                .init(label: "50–150 km", detail: nil, icon: "car.side.fill"),
                .init(label: "150 km+", detail: "Regular long commute or road trips", icon: "gauge.with.needle.fill"),
            ]
        ),
        CarbonQuestion(
            id: .flights,
            title: "How many flights did you take last year?",
            subtitle: nil,
            icon: "airplane",
            options: [
                .init(label: "None", detail: nil, icon: "airplane.departure"),
                .init(label: "1–2 short-haul", detail: nil, icon: "airplane"),
                .init(label: "3–5, or any long-haul", detail: nil, icon: "airplane.circle.fill"),
                .init(label: "6 or more", detail: "Frequent flyer", icon: "globe.europe.africa.fill"),
            ]
        ),
        CarbonQuestion(
            id: .diet,
            title: "How would you describe your diet?",
            subtitle: nil,
            icon: "fork.knife",
            options: [
                .init(label: "Vegan or vegetarian", detail: nil, icon: "leaf.fill"),
                .init(label: "Average — meat a few times a week", detail: nil, icon: "fork.knife.circle.fill"),
                .init(label: "Meat with most meals", detail: nil, icon: "flame.fill"),
            ]
        ),
        CarbonQuestion(
            id: .shopping,
            title: "How often do you buy new things? (clothes, gadgets, goods)",
            subtitle: nil,
            icon: "bag.fill",
            options: [
                .init(label: "Rarely — I buy secondhand or minimal", detail: nil, icon: "arrow.3.trianglepath"),
                .init(label: "Moderate — a mix of new and used", detail: nil, icon: "bag.fill"),
                .init(label: "Often — I buy new things regularly", detail: nil, icon: "cart.fill"),
            ]
        ),
        CarbonQuestion(
            id: .waste,
            title: "Do you recycle and compost?",
            subtitle: nil,
            icon: "arrow.3.trianglepath",
            options: [
                .init(label: "Consistently", detail: nil, icon: "checkmark.circle.fill"),
                .init(label: "Sometimes", detail: nil, icon: "circle.lefthalf.filled"),
                .init(label: "Rarely", detail: nil, icon: "trash.fill"),
            ]
        ),
    ]
}
