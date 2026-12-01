//
//  TravelNoteModel.swift
//  travel-planner-app
//
//  Created by Natalia Kiriachek on 01/12/2026.
//

import Foundation
import SwiftData

@Model
final class TravelNoteModel {
    var id: UUID = UUID()
    var title: String = ""
    var content: String = ""
    var cityName: String = ""
    var category: String = "Journal"
    var photoFileName: String? = nil
    var isPinned: Bool = false
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    init(
        title: String = "",
        content: String = "",
        cityName: String = "",
        category: String = "Journal",
        photoFileName: String? = nil,
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.cityName = cityName
        self.category = category
        self.photoFileName = photoFileName
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
