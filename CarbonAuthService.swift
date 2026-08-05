//
//  CarbonAuthService.swift
//  Carbonuxis
//
//  Carbonuxis starts every session with anonymous auth (no login screen,
//  no friction to explore the app). Generating a report needs a real,
//  verifiable identity though - so at that moment the anonymous session
//  gets linked to an email/password account, preserving the same UID
//  (and therefore all data already tied to it) instead of starting fresh.
//

import FirebaseAuth

enum CarbonAuthService {
    /// Call once at launch. No-ops if already signed in (anonymous or
    /// email session persists across launches on the same device/install).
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

    /// True until the person has verified with a real email - gates report
    /// generation, nothing else in the app.
    static var isAnonymous: Bool {
        Auth.auth().currentUser?.isAnonymous ?? true
    }

    static var currentEmail: String? {
        Auth.auth().currentUser?.email
    }

    /// Links the current anonymous session to a real email/password
    /// account. If that email is already registered (e.g. from a previous
    /// device or a reinstall), falls back to signing in to that existing
    /// account instead of failing.
    static func verifyWithEmail(_ email: String, password: String, isSignIn: Bool) async throws {
        if isSignIn {
            try await Auth.auth().signIn(withEmail: email, password: password)
            return
        }

        let credential = EmailAuthProvider.credential(withEmail: email, password: password)
        guard let user = Auth.auth().currentUser, user.isAnonymous else {
            try await Auth.auth().signIn(withEmail: email, password: password)
            return
        }

        do {
            try await user.link(with: credential)
        } catch let error as NSError {
            if AuthErrorCode(rawValue: error.code) == .emailAlreadyInUse {
                try await Auth.auth().signIn(withEmail: email, password: password)
            } else {
                throw error
            }
        }
    }
}
