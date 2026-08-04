//
//  ShareSheet.swift
//  Carbonuxis
//
//  Thin SwiftUI wrapper around UIActivityViewController — lets the person
//  save the generated PDF to Files, AirDrop it, email it, or print it.
//

import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
