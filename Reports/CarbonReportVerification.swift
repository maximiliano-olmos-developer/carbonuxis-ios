//
//  CarbonReportVerification.swift
//  Carbonuxis
//
//  Generates the unique, verifiable ID every Carbonuxis report carries, and
//  registers it in the same Firestore "inspectionReports" collection that
//  ENODEUS's ReportVerificationService.swift writes to - so enodeus.ch/verify.html
//  resolves Carbonuxis codes exactly like ENODEUS ones. Schema matched field
//  for field against that file.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

enum CarbonReportModule: String {
    case carbon = "CAR"
    case water  = "WTR"
    case waste  = "WST"

    var firestoreModuleLabel: String {
        switch self {
        case .carbon: return "Carbon Footprint"
        case .water:  return "Water Footprint"
        case .waste:  return "Waste Footprint"
        }
    }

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
        "https://www.enodeus.ch/verify.html?code=\(code)"
    }
}

enum CarbonReportVerificationGenerator {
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

protocol CarbonReportVerificationRegistering {
    func register(_ verification: ReportVerification, summary: [String: Any]) async
}

struct ENODEUSReportVerificationService: CarbonReportVerificationRegistering {
    private let db = Firestore.firestore()

    func register(_ verification: ReportVerification, summary: [String: Any]) async {
        guard let uid = Auth.auth().currentUser?.uid else {
            #if DEBUG
            print("ENODEUSReportVerificationService: no authenticated user yet, skipping registration for \(verification.code)")
            #endif
            return
        }

        let data: [String: Any] = [
            "assetCode": verification.code,
            "reportID": verification.code,
            "module": verification.module.firestoreModuleLabel,
            "status": "ACTIVE",
            "inspectorUID": uid,
            "createdAt": FieldValue.serverTimestamp(),
        ]

        do {
            try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                db.collection("inspectionReports").document(verification.code).setData(data, merge: true) { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            }
        } catch {
            #if DEBUG
            print("ENODEUSReportVerificationService: failed to register \(verification.code) - \(error.localizedDescription)")
            #endif
        }
    }
}
