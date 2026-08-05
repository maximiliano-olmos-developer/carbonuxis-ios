//
//  CarbonEmailVerifyView.swift
//  Carbonuxis
//
//  Shown only when generating a report while still on an anonymous
//  session. Verifying links the existing anonymous account to the email
//  entered - no data is lost, no fresh account is created underneath them.
//
//  This view only dismisses itself on success/cancel - it does NOT trigger
//  report generation directly. The caller's sheet(onDismiss:) does that,
//  after this sheet has fully closed, to avoid presenting two sheets from
//  the same view at once (which SwiftUI silently drops).
//

import SwiftUI
import FirebaseAuth

struct CarbonEmailVerifyView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var isSignIn = false
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(CarbonTokens.Color.carbon)
                    Text("Verify Your Identity")
                        .font(CarbonTokens.Font.sans(20, weight: .bold))
                        .foregroundStyle(CarbonTokens.Color.textPrimary)
                    Text("Reports need a verified email so they can be trusted when checked at enodeus.ch/verify.html.")
                        .font(CarbonTokens.Font.body)
                        .foregroundStyle(CarbonTokens.Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                }
                .padding(.top, 20)

                VStack(spacing: 12) {
                    TextField("Email", text: $email)
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 12).fill(CarbonTokens.Color.surface))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CarbonTokens.Color.stroke, lineWidth: 1))

                    SecureField("Password", text: $password)
                        .textContentType(isSignIn ? .password : .newPassword)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 12).fill(CarbonTokens.Color.surface))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(CarbonTokens.Color.stroke, lineWidth: 1))
                }
                .padding(.horizontal, 20)

                if let errorMessage {
                    Text(errorMessage)
                        .font(CarbonTokens.Font.caption)
                        .foregroundStyle(CarbonTokens.Color.bad)
                        .padding(.horizontal, 20)
                        .multilineTextAlignment(.center)
                }

                Button {
                    submit()
                } label: {
                    Group {
                        if isLoading {
                            ProgressView()
                        } else {
                            Text(isSignIn ? "Sign In" : "Create Account & Continue")
                                .font(CarbonTokens.Font.sans(15, weight: .semibold))
                        }
                    }
                    .foregroundStyle(CarbonTokens.Color.bg)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(CarbonTokens.Color.carbon)
                    )
                }
                .disabled(email.isEmpty || password.count < 6 || isLoading)
                .padding(.horizontal, 20)

                Button {
                    isSignIn.toggle()
                    errorMessage = nil
                } label: {
                    Text(isSignIn ? "New here? Create an account" : "Already have an account? Sign In")
                        .font(CarbonTokens.Font.caption)
                        .foregroundStyle(CarbonTokens.Color.textSecondary)
                }

                Spacer()
            }
            .background(CarbonTokens.Color.bg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.light)
    }

    private func submit() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await CarbonAuthService.verifyWithEmail(email, password: password, isSignIn: isSignIn)
                await MainActor.run {
                    isLoading = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = Self.friendlyError(error)
                }
            }
        }
    }

    private static func friendlyError(_ error: Error) -> String {
        let nsError = error as NSError
        switch AuthErrorCode(rawValue: nsError.code) {
        case .invalidEmail: return "That email doesn't look valid."
        case .weakPassword: return "Password needs to be at least 6 characters."
        case .wrongPassword, .userNotFound: return "Email or password is incorrect."
        case .emailAlreadyInUse: return "That email is already registered - try Sign In instead."
        default: return "Something went wrong. Please try again."
        }
    }
}

#Preview {
    CarbonEmailVerifyView()
}
