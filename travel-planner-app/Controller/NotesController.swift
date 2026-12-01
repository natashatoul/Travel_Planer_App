//
//  NotesController.swift
//  travel-planner-app
//
//  Created by Natalia Kiriachek on 01/12/2026.
//


import Foundation
import SwiftData
import Combine
import UIKit

@MainActor
final class NotesController: ObservableObject {
    @Published var notes: [TravelNoteModel] = []
    var modelContext: ModelContext?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        loadNotes()
    }

    init() {
        self.modelContext = nil
    }

    func loadNotes() {
        guard let modelContext else { return }
        let descriptor = FetchDescriptor<TravelNoteModel>()
        do {
            let fetched = try modelContext.fetch(descriptor)
            notes = fetched.sorted { lhs, rhs in
                if lhs.isPinned != rhs.isPinned {
                    return lhs.isPinned && !rhs.isPinned
                }
                return lhs.updatedAt > rhs.updatedAt
            }
        } catch {
            print("[ERROR] Failed to fetch notes: \(error.localizedDescription)")
            notes = []
        }
    }

    func addNote(
        title: String,
        content: String,
        cityName: String,
        category: String,
        photoData: Data?,
        isPinned: Bool = false
    ) {
        guard let modelContext else { return }
        let fileName = photoData.flatMap { savePhoto(data: $0) }
        let newNote = TravelNoteModel(
            title: title,
            content: content,
            cityName: cityName,
            category: category,
            photoFileName: fileName,
            isPinned: isPinned
        )
        modelContext.insert(newNote)
        saveAndReload()
    }

    func updateNote(
        _ note: TravelNoteModel,
        title: String,
        content: String,
        cityName: String,
        category: String,
        photoData: Data?,
        removeExistingPhoto: Bool,
        isPinned: Bool
    ) {
        if let newData = photoData {
            if let oldName = note.photoFileName {
                deletePhotoFile(named: oldName)
            }
            note.photoFileName = savePhoto(data: newData)
        } else if removeExistingPhoto {
            if let oldName = note.photoFileName {
                deletePhotoFile(named: oldName)
            }
            note.photoFileName = nil
        }

        note.title = title
        note.content = content
        note.cityName = cityName
        note.category = category
        note.isPinned = isPinned
        note.updatedAt = Date()
        saveAndReload()
    }

    func togglePin(_ note: TravelNoteModel) {
        note.isPinned.toggle()
        note.updatedAt = Date()
        saveAndReload()
    }

    func deleteNote(_ note: TravelNoteModel) {
        guard let modelContext else { return }
        if let fileName = note.photoFileName {
            deletePhotoFile(named: fileName)
        }
        modelContext.delete(note)
        saveAndReload()
    }

    func loadImage(named fileName: String?) -> UIImage? {
        guard let fileName, !fileName.isEmpty else { return nil }
        let url = notesDirectoryURL().appendingPathComponent(fileName)
        return UIImage(contentsOfFile: url.path)
    }

    private func savePhoto(data: Data) -> String? {
        guard let original = UIImage(data: data) else { return nil }
        let resized = resizeIfNeeded(image: original, maxDimension: 1400)
        guard let jpegData = resized.jpegData(compressionQuality: 0.78) else { return nil }

        let dir = notesDirectoryURL()
        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = dir.appendingPathComponent(fileName)

        do {
            try jpegData.write(to: fileURL, options: .atomic)
            return fileName
        } catch {
            print("[ERROR] Failed to save photo: \(error.localizedDescription)")
            return nil
        }
    }

    private func deletePhotoFile(named fileName: String) {
        let fileURL = notesDirectoryURL().appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func notesDirectoryURL() -> URL {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fm.temporaryDirectory
        let dir = base.appendingPathComponent("TravelNotesPhotos", isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    private func resizeIfNeeded(image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let maxSide = max(size.width, size.height)
        guard maxSide > maxDimension, maxSide > 0 else { return image }

        let scale = maxDimension / maxSide
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    private func saveAndReload() {
        guard let modelContext else { return }
        do {
            try modelContext.save()
            loadNotes()
        } catch {
            print("[ERROR] Failed to save notes: \(error.localizedDescription)")
        }
    }
}
