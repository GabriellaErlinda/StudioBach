//
//  AudioImporter.swift
//  Studio
//
//  Copies a user-picked audio file into the app's temp folder so it can be
//  uploaded and played like a fresh recording.
//
import Foundation
import AVFoundation

enum AudioImporter {
    struct ImportedAudio {
        let url: URL
        let duration: Double
    }

    static func importFile(at source: URL) throws -> ImportedAudio {
        // Files chosen through the document picker are security-scoped.
        let scoped = source.startAccessingSecurityScopedResource()
        defer { if scoped { source.stopAccessingSecurityScopedResource() } }

        let ext = source.pathExtension.isEmpty ? "m4a" : source.pathExtension
        let destination = FileManager.default.temporaryDirectory
            .appendingPathComponent("studiobach_import_\(UUID().uuidString).\(ext)")
        try FileManager.default.copyItem(at: source, to: destination)

        // Fails for files that are not readable audio.
        do {
            let player = try AVAudioPlayer(contentsOf: destination)
            return ImportedAudio(url: destination, duration: player.duration)
        } catch {
            try? FileManager.default.removeItem(at: destination)
            throw error
        }
    }
}
