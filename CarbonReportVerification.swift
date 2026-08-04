//
//  CarbonReportVerification.swift
//  Carbonuxis
//
//  Generates the unique, verifiable ID every Carbonuxis report carries —
//  same pattern as ENODEUS Reports (ENR-2026-000001): a module prefix,
//  the year, and a unique code, resolvable at enodeus.ch/verify.
//

import Foundation

enum CarbonReportModule: String {
    case carbon = "CAR"
    case water  = "WTR"
    case waste  = "WST"

    var displayName: String {
        switch self {
        case .carbon: return "Carbon Footprint Report"
        case .water:  return "Water Footprint Report"
        case .waste:  return "Waste Footprint Report"
        }
    }
}

struct ReportVerification {
    let code: String
    let module: CarbonReportModule
    let generatedAt: Date

    var verifyURLString: String {
        "https://enodeus.ch/verify?id=\(code)"
    }
}

enum CarbonReportVerificationGenerator {
    /// Format: {MODULE}-{YEAR}-{6-char code}, e.g. CAR-2026-A3F9K1.
    /// Excludes visually ambiguous characters (0/O, 1/I) from the code.
    static func generate(module: CarbonReportModule) -> ReportVerification {
        let year = Calendar.current.component(.year, from: Date())
        let code = "\(module.rawValue)-\(year)-\(randomCode(length: 6))"
        return ReportVerification(code: code, module: module, generatedAt: Date())
    }

    private static func randomCode(length: Int) -> String {
        let chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
        return String((0..<length).compactMap { _ in chars.randomElement() })
    }
}

// MARK: - Registration

protocol CarbonReportVerificationRegistering {
    func register(_ verification: ReportVerification, summary: [String: Any]) async
}

/// STUB — wires to the same ENODEUS Verify backend that
/// `ReportVerificationService.swift` already uses in the ENODEUS iOS app.
///
/// To make this real, three things need to happen:
///
/// 1. Add the Firebase SDK to this Xcode project (File → Add Package
///    Dependencies → https://github.com/firebase/firebase-ios-sdk),
///    selecting the FirebaseFirestore product — same as ENODEUS.
/// 2. Add this app (or reuse the ENODEUS one) in the Firebase console, and
///    drop the resulting GoogleService-Info.plist into this project.
///    Call FirebaseApp.configure() from CARBONUXISApp.init().
/// 3. Confirm the exact Firestore collection name and field names that
///    enodeus.ch/verify reads — paste ReportVerificationService.swift from
///    the ENODEUS project here and this stub gets replaced with a real
///    Firestore write matching that schema exactly.
struct ENODEUSReportVerificationService: CarbonReportVerificationRegistering {
    func register(_ verification: ReportVerification, summary: [String: Any]) async {
        // TODO: replace with the real write once the schema is confirmed, e.g.:
        //
        // try? await Firestore.firestore()
        //     .collection("inspectionReports")
        //     .document(verification.code)
        //     .setData([
        //         "module": verification.module.rawValue,
        //         "generatedAt": verification.generatedAt,
        //         "summary": summary,
        //     ])

        #if DEBUG
        print("📋 [Stub] Would register report \(verification.code) (\(verification.module.displayName)) with ENODEUS Verify.")
        #endif
    }
}
