//
//  CarbonProfileSetupView.swift
//  Carbonuxis
//
//  Name + photo for the person or company, reachable from Settings.
//  The name feeds directly into the PDF report letterhead (personName
//  parameter, already wired into every report generator call). The photo
//  is stored for now - a natural next step is adding it to the report
//  header alongside the name.
//

import SwiftUI
import PhotosUI

struct CarbonProfileSetupView: View {
    let mode: CarbonUserMode
    var initialName: String
    var initialPhotoData: Data?
    var onSave: (String, Data?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var name: String
    @State private var photoData: Data?
    @State private var photoPickerItem: PhotosPickerItem?

    init(mode: CarbonUserMode, initialName: String, initialPhotoData: Data?, onSave: @escaping (String, Data?) -> Void) {
        self.mode = mode
        self.initialName = initialName
        self.initialPhotoData = initialPhotoData
        self.onSave = onSave
        _name = State(initialValue: initialName)
        _photoData = State(initialValue: initialPhotoData)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Spacer()
                        PhotosPicker(selection: $photoPickerItem, matching: .images) {
                            avatar
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }

                Section(mode == .personal ? "YOUR NAME" : "COMPANY NAME") {
                    TextField(mode == .personal ? "Your name" : "Company name", text: $name)
                }

                if photoData != nil {
                    Section {
                        Button("Remove Photo", role: .destructive) {
                            photoData = nil
                            photoPickerItem = nil
                        }
                    }
                }
            }
            .navigationTitle("Profile")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), photoData)
                        dismiss()
                    }
                }
            }
        }
        .task(id: photoPickerItem) {
            guard let photoPickerItem else { return }
            if let data = try? await photoPickerItem.loadTransferable(type: Data.self) {
                photoData = data
            }
        }
    }

    private var avatar: some View {
        Group {
            if let photoData, let uiImage = UIImage(data: photoData) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Circle().fill(CarbonTokens.Color.surfaceAlt)
                    Image(systemName: mode == .personal ? "person.fill" : "building.2.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(CarbonTokens.Color.textTertiary)
                }
            }
        }
        .frame(width: 96, height: 96)
        .clipShape(Circle())
        .overlay(Circle().stroke(CarbonTokens.Color.stroke, lineWidth: 1))
    }
}

#Preview {
    CarbonProfileSetupView(mode: .personal, initialName: "", initialPhotoData: nil, onSave: { _, _ in })
}
