//
//  ProjectCardModel.swift
//  Studio
//
//  Created by Gabriella Erlinda on 04/05/26.
//
import Foundation

/// A recording saved inside a project. The audio file lives in the store's Takes folder.
struct ProjectTake: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    let dateRecorded: Date
    let duration: Double
    let fileName: String
}

struct ProjectCardModel: Identifiable, Codable {
    let id: UUID
    var title: String
    var createdAt: Date
    /// Reference songs the user saved, oldest first.
    var songs: [Song]
    /// Recordings, oldest first.
    var takes: [ProjectTake]

    init(id: UUID = UUID(), title: String, createdAt: Date = Date(), songs: [Song] = [], takes: [ProjectTake] = []) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.songs = songs
        self.takes = takes
    }

    /// Shows the first emotion of the most recently saved song.
    var subtitle: String {
        if let emotion = songs.last?.emotion.first {
            return emotion.capitalized
        }
        return takes.isEmpty ? "Empty Project" : "No reference songs yet"
    }
}
