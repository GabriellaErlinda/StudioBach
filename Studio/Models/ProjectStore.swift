//
//  ProjectStore.swift
//  Studio
//
//  Shared, persisted list of projects. Injected as an environment object from StudioApp.
//
import Foundation
import SwiftUI
import Combine

final class ProjectStore: ObservableObject {
    @Published private(set) var projects: [ProjectCardModel] = []

    // The recording the user is currently working with (set when they tap Next after recording).
    // "Add to Project" attaches it to the project as a take.
    @Published private(set) var draftProjectName: String = ""
    private(set) var draftID = UUID()
    private(set) var draftAudioURL: URL?
    private(set) var draftDuration: Double = 0

    private let persist: Bool
    private let fm = FileManager.default

    /// - Parameter persist: Pass `false` for previews so nothing is written to disk.
    init(persist: Bool = true) {
        self.persist = persist
        if persist {
            excludeFromBackup()
            removeTemporaryAudio()
            load()
        }
    }

    // MARK: - Draft

    func setDraft(name: String, audioURL: URL?, duration: Double) {
        if audioURL != draftAudioURL { draftID = UUID() }
        draftProjectName = name
        draftAudioURL = audioURL
        draftDuration = duration
    }

    // MARK: - Songs

    func contains(_ song: Song, inProject id: UUID) -> Bool {
        projects.first(where: { $0.id == id })?.songs.contains(where: { $0.id == song.id }) ?? false
    }

    /// Adds a song to an existing project. Also attaches the current draft recording as a take.
    func addSong(_ song: Song, toProject id: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == id }) else { return }
        if !projects[index].songs.contains(where: { $0.id == song.id }) {
            projects[index].songs.append(song)
        }
        attachDraftTake(at: index)
        save()
    }

    /// Creates a project containing `song`. An empty title becomes "Project N".
    @discardableResult
    func addSongToNewProject(_ song: Song, title: String) -> ProjectCardModel {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "Project \(projects.count + 1)" : trimmed
        var project = ProjectCardModel(title: name, songs: [song])
        projects.insert(project, at: 0)
        attachDraftTake(at: 0)
        project = projects[0]
        save()
        return project
    }

    // MARK: - Delete

    /// Removes a project and the audio files of its takes.
    func deleteProject(id: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == id }) else { return }
        for take in projects[index].takes {
            try? fm.removeItem(at: url(for: take))
        }
        projects.remove(at: index)
        save()
    }

    // MARK: - Edit

    /// Renames a project. Empty names are ignored.
    func renameProject(id: UUID, to title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let index = projects.firstIndex(where: { $0.id == id }) else { return }
        projects[index].title = trimmed
        save()
    }

    func removeSong(id songID: String, fromProject id: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == id }) else { return }
        projects[index].songs.removeAll { $0.id == songID }
        save()
    }

    /// Removes one recording and its audio file.
    func deleteTake(id takeID: UUID, fromProject id: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == id }),
              let take = projects[index].takes.first(where: { $0.id == takeID }) else { return }
        try? fm.removeItem(at: url(for: take))
        projects[index].takes.removeAll { $0.id == takeID }
        save()
    }

    // MARK: - Takes

    func addTake(from url: URL, duration: Double, toProject id: UUID) {
        guard let index = projects.firstIndex(where: { $0.id == id }),
              let take = copyTake(id: UUID(), from: url, duration: duration, number: projects[index].takes.count + 1)
        else { return }
        projects[index].takes.append(take)
        save()
    }

    func url(for take: ProjectTake) -> URL {
        takesDirectory.appendingPathComponent(take.fileName)
    }

    private func attachDraftTake(at index: Int) {
        guard let source = draftAudioURL,
              fm.fileExists(atPath: source.path),
              !projects[index].takes.contains(where: { $0.id == draftID }),
              let take = copyTake(id: draftID, from: source, duration: draftDuration, number: projects[index].takes.count + 1)
        else { return }
        projects[index].takes.append(take)
    }

    private func copyTake(id: UUID, from source: URL, duration: Double, number: Int) -> ProjectTake? {
        let ext = source.pathExtension.isEmpty ? "m4a" : source.pathExtension
        let fileName = "\(UUID().uuidString).\(ext)"
        do {
            try fm.copyItem(at: source, to: takesDirectory.appendingPathComponent(fileName))
        } catch {
            return nil
        }
        return ProjectTake(id: id, name: "Take \(number)", dateRecorded: Date(), duration: duration, fileName: fileName)
    }

    // MARK: - Persistence

    private var baseDirectory: URL {
        let dir = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("StudioBach", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    private var takesDirectory: URL {
        let dir = baseDirectory.appendingPathComponent("Takes", isDirectory: true)
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Keeps projects and takes out of iCloud and computer backups.
    /// Note: after restoring to a new device, projects will be empty.
    private func excludeFromBackup() {
        var dir = baseDirectory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try? dir.setResourceValues(values)
    }

    /// Deletes recordings and imports left in the temp folder by earlier sessions.
    /// Runs at launch, when none of them can be in use.
    private func removeTemporaryAudio() {
        let temp = fm.temporaryDirectory
        let files = (try? fm.contentsOfDirectory(at: temp, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.lastPathComponent.hasPrefix("studiobach_") {
            try? fm.removeItem(at: file)
        }
    }

    private var projectsFile: URL {
        baseDirectory.appendingPathComponent("projects.json")
    }

    private func load() {
        guard let data = try? Data(contentsOf: projectsFile),
              let decoded = try? JSONDecoder().decode([ProjectCardModel].self, from: data)
        else { return }
        projects = decoded
    }

    private func save() {
        guard persist, let data = try? JSONEncoder().encode(projects) else { return }
        try? data.write(to: projectsFile, options: .atomic)
    }
}
