//
//  TravelNotesView.swift
//  travel-planner-app
//
//  Created by Natalia Kiriachek on 01/12/2026.
//

import SwiftUI
import SwiftData
import PhotosUI

struct TravelNotesView: View {
    @ObservedObject var controller: NotesController
    @State private var searchText: String = ""
    @State private var selectedCategory: String = "All"
    @State private var showingEditor = false
    @State private var noteToEdit: TravelNoteModel?

    private let categories = ["All", "Journal", "Ideas", "Food", "Important"]

    private var filteredNotes: [TravelNoteModel] {
        controller.notes.filter { note in
            let matchesCategory = (selectedCategory == "All" || note.category == selectedCategory)
            let matchesSearch = searchText.isEmpty ||
                note.title.localizedCaseInsensitiveContains(searchText) ||
                note.content.localizedCaseInsensitiveContains(searchText) ||
                note.cityName.localizedCaseInsensitiveContains(searchText)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(categories, id: \.self) { category in
                            Button {
                                selectedCategory = category
                            } label: {
                                Text(category)
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(selectedCategory == category ? Color.blue : Color(.systemGray6))
                                    .foregroundStyle(selectedCategory == category ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }

                if filteredNotes.isEmpty {
                    ContentUnavailableView(
                        "No Notes Yet",
                        systemImage: "book.closed",
                        description: Text("Tap the edit icon in the top-right corner to write down your travel thoughts, places or plans.")
                    )
                } else {
                    List {
                        ForEach(filteredNotes) { note in
                            Button {
                                noteToEdit = note
                            } label: {
                                NoteRowView(
                                    note: note,
                                    thumbnail: controller.loadImage(named: note.photoFileName)
                                )
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .leading) {
                                Button {
                                    controller.togglePin(note)
                                } label: {
                                    Label(note.isPinned ? "Unpin" : "Pin", systemImage: note.isPinned ? "pin.slash" : "pin")
                                }
                                .tint(.orange)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    controller.deleteNote(note)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("Travel Journal")
            .searchable(text: $searchText, prompt: "Search notes or cities")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingEditor = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }

            .sheet(isPresented: $showingEditor) {
                NoteEditorView(
                    controller: controller,
                    existingNote: nil,
                    sectionCategory: selectedCategory
                )
            }
            .sheet(item: $noteToEdit) { note in
                NoteEditorView(controller: controller, existingNote: note)
            }
        }
    }
}

private struct NoteRowView: View {
    let note: TravelNoteModel
    let thumbnail: UIImage?

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    if note.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                    Text(note.title.isEmpty ? "Untitled Note" : note.title)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    Text(note.updatedAt, style: .date)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !note.content.isEmpty {
                    Text(note.content)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    Text(note.category)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.12))
                        .foregroundStyle(.blue)
                        .clipShape(Capsule())

                    if !note.cityName.isEmpty {
                        Label(note.cityName, systemImage: "mappin.and.ellipse")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if let thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
        }
        .padding(.vertical, 4)
    }
}

struct NoteEditorView: View {
    @ObservedObject var controller: NotesController
    let existingNote: TravelNoteModel?
    var sectionCategory: String = "Journal"
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var content: String = ""
    @State private var cityName: String = ""
    @State private var category: String = "Journal"
    @State private var isPinned: Bool = false

    @State private var selectedPickerItem: PhotosPickerItem?
    @State private var pickedPhotoData: Data?
    @State private var previewImage: UIImage?
    @State private var removeExistingPhoto = false

    private var resolvedSectionCategory: String {
        sectionCategory == "All" ? "Journal" : sectionCategory
    }

    private var canSave: Bool {
        let hasText = !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                      !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return hasText || previewImage != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title (e.g. First evening in Rome)", text: $title)
                    TextField("City (optional)", text: $cityName)
                    Toggle("Pin to top", isOn: $isPinned)
                }

                Section("Photo") {
                    if let previewImage {
                        Image(uiImage: previewImage)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity)
                            .frame(height: 190)
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .listRowInsets(EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8))

                        Button(role: .destructive) {
                            self.previewImage = nil
                            self.pickedPhotoData = nil
                            self.selectedPickerItem = nil
                            self.removeExistingPhoto = true
                        } label: {
                            Label("Remove Photo", systemImage: "trash")
                        }
                    }

                    PhotosPicker(
                        selection: $selectedPickerItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        Label(
                            previewImage == nil ? "Add Photo" : "Change Photo",
                            systemImage: "photo.on.rectangle"
                        )
                    }
                }

                Section("Your Note") {
                    TextEditor(text: $content)
                        .frame(minHeight: 180)
                }
            }
            .navigationTitle(existingNote == nil ? "New Note" : "Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if let existingNote {
                            controller.updateNote(
                                existingNote,
                                title: title,
                                content: content,
                                cityName: cityName,
                                category: category,
                                photoData: pickedPhotoData,
                                removeExistingPhoto: removeExistingPhoto,
                                isPinned: isPinned
                            )
                        } else {
                            controller.addNote(
                                title: title,
                                content: content,
                                cityName: cityName,
                                category: resolvedSectionCategory,
                                photoData: pickedPhotoData,
                                isPinned: isPinned
                            )
                        }
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
            .onChange(of: selectedPickerItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        pickedPhotoData = data
                        previewImage = uiImage
                        removeExistingPhoto = false
                    }
                }
            }
            .onAppear {
                if let note = existingNote {
                    title = note.title
                    content = note.content
                    cityName = note.cityName
                    category = note.category
                    isPinned = note.isPinned
                    previewImage = controller.loadImage(named: note.photoFileName)
                } else {
                    category = resolvedSectionCategory
                }
            }
        }
    }
}
