//
//  CarbonSettingsView.swift
//  Carbonuxis
//
//  Reachable from the gear icon on any dashboard. Lets the person redo any
//  questionnaire, edit their profile, or switch between Personal and
//  Business account type, without reinstalling the app.
//

import SwiftUI

struct CarbonSettingsView: View {
    let mode: CarbonUserMode

    var onRetakeCarbon: () -> Void
    var onRetakeWater: (() -> Void)? = nil
    var onRetakeWaste: (() -> Void)? = nil
    var onRetakeCompany: (() -> Void)? = nil
    var onSwitchMode: () -> Void
    var onEditProfile: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var isConfirming = false
    @State private var confirmMessage = ""
    @State private var pendingAction: (() -> Void)?

    var body: some View {
        NavigationStack {
            List {
                Section("PROFILE") {
                    row(mode == .personal ? "Edit Name & Photo" : "Edit Company Name & Logo", icon: "person.crop.circle.fill") {
                        onEditProfile()
                    }
                }

                if mode == .personal {
                    Section("RETAKE A QUESTIONNAIRE") {
                        row("Carbon Footprint", icon: "leaf.fill") {
                            confirm("Retake the carbon questionnaire? This also clears your Water results, since Water depends on your Carbon answers.", action: onRetakeCarbon)
                        }
                        if let onRetakeWater {
                            row("Water Footprint", icon: "drop.fill") {
                                confirm("Retake the water questionnaire? Your current Water results will be replaced.", action: onRetakeWater)
                            }
                        }
                        if let onRetakeWaste {
                            row("Waste Footprint", icon: "arrow.3.trianglepath") {
                                confirm("Retake the waste questionnaire? Your current Waste results will be replaced.", action: onRetakeWaste)
                            }
                        }
                    }
                } else if let onRetakeCompany {
                    Section("RETAKE") {
                        row("Company Profile", icon: "building.2.fill") {
                            confirm("Retake the company profile? Your current results will be replaced.", action: onRetakeCompany)
                        }
                    }
                }

                Section("ACCOUNT TYPE") {
                    row(mode == .personal ? "Switch to Business" : "Switch to Personal", icon: "arrow.left.arrow.right") {
                        confirm("Switch account type? You'll leave this dashboard - your data for the other type is kept if you switch back.", action: onSwitchMode)
                    }
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .alert("Are you sure?", isPresented: $isConfirming) {
            Button("Cancel", role: .cancel) {}
            Button("Continue", role: .destructive) {
                pendingAction?()
                dismiss()
            }
        } message: {
            Text(confirmMessage)
        }
    }

    private func confirm(_ message: String, action: @escaping () -> Void) {
        confirmMessage = message
        pendingAction = action
        isConfirming = true
    }

    private func row(_ title: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
        }
    }
}

#Preview {
    CarbonSettingsView(
        mode: .personal,
        onRetakeCarbon: {},
        onRetakeWater: {},
        onRetakeWaste: {},
        onSwitchMode: {},
        onEditProfile: {}
    )
}
