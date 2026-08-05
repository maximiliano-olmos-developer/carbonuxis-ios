//
//  CarbonProfileSetupView.swift
//  Carbonuxis
//
//  Name + photo for the person or company, reachable from Settings.
//  The name feeds directly into the PDF report letterhead (personName
//  parameter, already wired into every report generator call).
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
                photoData = Self.compressedImageData(data)
            }
        }
    }

    /// Downsizes to a small avatar (max 480px) and re-encodes as JPEG at
    /// moderate quality. A phone camera photo can be several MB - this
    /// keeps what we persist to a few hundred KB, appropriate for a file
    /// on disk rather than a UserDefaults blob.
    private static func compressedImageData(_ data: Data, maxDimension: CGFloat = 480, quality: CGFloat = 0.7) -> Data? {
        guard let image = UIImage(data: data) else { return nil }
        let size = image.size
        let scale = min(1, maxDimension / max(size.width, size.height))
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resized = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        return resized.jpegData(compressionQuality: quality)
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
