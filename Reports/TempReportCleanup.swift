//
//  TempReportCleanup.swift
//  Carbonuxis
//
//  Generated report PDFs land in FileManager.default.temporaryDirectory so
//  the share sheet can read them, but nothing was ever deleting them
//  afterward. iOS eventually reclaims temp space, but there's no guarantee
//  of when - and until then, PDFs containing company water/waste/cost data
//  sit on disk indefinitely. This sweeps them on every app launch.
//

import Foundation

enum TempReportCleanup {
    /// Matches the verification code prefixes used for generated reports
    /// (see CarbonReportModule in CarbonReportVerification.swift).
    private static let reportPrefixes = ["CAR-", "WTR-", "WST-"]

    /// Removes generated report PDFs older than `olderThan` (default 1 hour).
    /// Leaves recently-generated ones alone in case a share/save is still
    /// in progress in another process (e.g. Files, Mail).
    static func removeStaleReports(olderThan interval: TimeInterval = 3600) {
        let tempDir = FileManager.default.temporaryDirectory
        let fileManager = FileManager.default

        guard let contents = try? fileManager.contentsOfDirectory(
            at: tempDir,
            includingPropertiesForKeys: [.contentModificationDateKey]
        ) else { return }

        let cutoff = Date().addingTimeInterval(-interval)

        for fileURL in contents {
            let name = fileURL.lastPathComponent
            guard name.hasSuffix(".pdf"), reportPrefixes.contains(where: { name.hasPrefix($0) }) else { continue }

            let modDate = (try? fileURL.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate
            if let modDate, modDate < cutoff {
                try? fileManager.removeItem(at: fileURL)
            }
        }
    }
}
