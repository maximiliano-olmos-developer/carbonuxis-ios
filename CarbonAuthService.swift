//
//  CarbonAuthService.swift
//  Carbonuxis
//
//  Carbonuxis has no login screen. Anonymous auth gets a stable per-device
//  UID (needed as the inspectorUID field on report verification records)
//  with zero sign-in friction.
//

import FirebaseAuth

enum CarbonAuthService {
    /// Call once at launch. No-ops if already signed in (session persists
    /// across launches on the same device/install).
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
