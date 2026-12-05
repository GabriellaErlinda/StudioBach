//
//  RecordHistoryCardModels.swift
//  projectdetail
//
//  Created by Rendi Septrian on 03/05/26.
//
import Foundation

struct RecordHistoryCardModel: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let fileURL: URL?

    init(id: UUID = UUID(), title: String, subtitle: String, fileURL: URL? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.fileURL = fileURL
    }
}
