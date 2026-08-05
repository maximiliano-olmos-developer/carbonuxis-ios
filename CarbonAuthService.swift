//
//  CarbonAuthService.swift
//  Carbonuxis
//
//  Carbonuxis has no login screen, but the shared ENODEUS Firestore schema
//  requires an authenticated inspectorUID on every registered report.
//  Anonymous auth gets us a stable per-device UID without any sign-in UI.
//

import FirebaseAuth

enum CarbonAuthService {
    /// Call once at launch. No-ops if already signed in (anonymous session
    /// persists across launches on the same device/app install).
    static func ensureSignedIn() async {
        guard Auth.auth().currentUser == nil else { return }
        do {
            try await Auth.auth().signInAnonymously()
        } catch {
            #if DEBUG
            print("CarbonAuthService: anonymous sign-in failed - \(error.localizedDescription)")
            #endif
        }
    }
}
