//
//  ProjectDetailView.swift
//  projectdetail
//
//  Created by Rendi Septrian on 03/05/26.
//

import SwiftUI

struct ProjectDetailView: View {
    @EnvironmentObject var store: ProjectStore
    @StateObject private var player = SnippetPlayerManager()

    private let projectID: UUID
    private let fallbackProject: ProjectCardModel

    init(project: ProjectCardModel) {
        self.projectID = project.id
        self.fallbackProject = project
    }

    /// Always read from the store so new songs and takes show up right away.
    private var project: ProjectCardModel {
        store.projects.first(where: { $0.id == projectID }) ?? fallbackProject
    }

    @State private var sortOrder: SortOrder = .latest
    @State private var selectedTakeID: UUID?
    @State private var takeToDelete: ProjectTake?
    @State private var songToRemove: Song?

    enum SortOrder {
        case latest, earliest
    }

    private var sortedTakes: [ProjectTake] {
        project.takes.sorted {
            sortOrder == .latest ? $0.dateRecorded > $1.dateRecorded : $0.dateRecorded < $1.dateRecorded
        }
    }

    /// The take shown in the player: the selected one, otherwise the newest.
    private var baseTake: ProjectTake? {
        if let id = selectedTakeID, let take = project.takes.first(where: { $0.id == id }) {
            return take
        }
        return project.takes.max(by: { $0.dateRecorded < $1.dateRecorded })
    }

    private static let takeDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        f.timeStyle = .short
        return f
    }()

    private func subtitle(for take: ProjectTake) -> String {
        let minutes = Int(take.duration) / 60
        let seconds = Int(take.duration) % 60
        return "\(Self.takeDateFormatter.string(from: take.dateRecorded)) • \(minutes):\(String(format: "%02d", seconds))"
    }

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color("blue-ribbon-900"),
                    Color("blue-ribbon-950"),
                    Color("primary-950")
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 0) {
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 32) {
                        
                        // Header
                        VStack(alignment: .leading, spacing: 4) {
                            Text("LIBRARY / \(project.title)")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.gray)
                            Text("Current Status")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal)
                        
                        // Current Base Recording
                        if let take = baseTake {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("CURRENT BASE RECORDING")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(take.name)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color(red: 0.2, green: 0.15, blue: 0.35))
                                        .studioGlass()
                                        .cornerRadius(12)
                                }
                                MusicPlayer(
                                    title: take.name,
                                    artist: subtitle(for: take),
                                    audioURL: store.url(for: take),
                                    songId: take.id.uuidString,
                                    player: player
                                )
                                .padding(.bottom, 8)
                            }
                            .padding(.horizontal)
                        }

                        // Selected Emotion
                        if let emotion = project.songs.last?.emotion.first {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("SELECTED EMOTION")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                HStack(spacing: 8) {
                                    Image(systemName: Song.iconForMood(emotion))
                                    Text(emotion.capitalized)
                                        .font(.system(size: 14, weight: .semibold))
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 12)
                                .background(Color(red: 0.12, green: 0.09, blue: 0.22))
                                .studioGlass()
                                .cornerRadius(24)
                            }
                            .padding(.horizontal)
                        }

                        // Song References
                        VStack (alignment: .leading, spacing: 8) {
                            Text("SONG REFERENCES")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                            
                            if project.songs.isEmpty {
                                Text("No reference songs yet. Open a song from your search results and tap \"Add to Project\".")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            } else {
                                VStack() {
                                    ForEach(Array(project.songs.enumerated()), id: \.element.id) { index, song in
                                        NavigationLink {
                                            SongDetailView(entry: song)
                                        } label: {
                                            SavedSongCard(song: song)
                                        }
                                        .buttonStyle(.plain)
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                songToRemove = song
                                            } label: {
                                                Label("Remove from Project", systemImage: "trash")
                                            }
                                        }
                                        if index < project.songs.count - 1 {
                                            Divider()
                                                .background(Color.white.opacity(0.1))
                                                .padding(.horizontal)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)

                        // Recording History
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("RECORDING HISTORY")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                Spacer()
                                Menu {
                                    Button(action: { sortOrder = .latest }) {
                                        Label("Latest", systemImage: "arrow.down")
                                    }
                                    
                                    Button(action: { sortOrder = .earliest }) {
                                        Label("Earliest", systemImage: "arrow.up")
                                    }
                                } label: {
                                    Image(systemName: "line.3.horizontal.decrease")
                                        .foregroundColor(.white)
                                        .font(.system(size: 18))
                                }
                                
                            }
                            
                            if project.takes.isEmpty {
                                Text("No recordings yet.")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            } else {
                                VStack(spacing: 12) {
                                    ForEach(sortedTakes) { take in
                                        RecordHistoryCard(
                                            model: RecordHistoryCardModel(
                                                id: take.id,
                                                title: take.name,
                                                subtitle: subtitle(for: take),
                                                fileURL: store.url(for: take)
                                            ),
                                            isPlaying: player.isPlaying && player.currentSongId == take.id.uuidString,
                                            onPlay: { playTake(take) }
                                        )
                                        .contextMenu {
                                            Button(role: .destructive) {
                                                takeToDelete = take
                                            } label: {
                                                Label("Delete Recording", systemImage: "trash")
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 20)
                }
                
                // Bottom Buttons
                VStack(spacing: 12) {
//                    Button(action: {}) {
//                        HStack {
//                            Image(systemName: "waveform")
//                            Text("EDIT VISION")
//                        }
//                        .font(.system(size: 14, weight: .bold))
//                        .foregroundColor(.white)
//                        .frame(maxWidth: .infinity)
//                        .padding()
//                        .background(Color(red: 0.25, green: 0.25, blue: 0.45)) // Purple-ish blue
//                        .glassEffect(.clear, in: .rect(cornerRadius: 24))
//                        .cornerRadius(24)
//                    }
                    
                    NavigationLink {
                        RecordingNewTakeView(returnCard: project)
                    } label: {
                        HStack {
                            Image(systemName: "mic.fill")
                            Text("RECORD NEW TAKE")
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 0.12, green: 0.09, blue: 0.22))
                        .studioGlass(in: RoundedRectangle(cornerRadius: 24))
                        .cornerRadius(24)
                    }
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 32)
                .padding(.top, 8)
            }
        }
        .onDisappear { player.pause() }
        .confirmationDialog(
            "Delete \"\(takeToDelete?.name ?? "recording")\"?",
            isPresented: Binding(
                get: { takeToDelete != nil },
                set: { if !$0 { takeToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Recording", role: .destructive) {
                if let take = takeToDelete { deleteTake(take) }
                takeToDelete = nil
            }
            Button("Cancel", role: .cancel) { takeToDelete = nil }
        } message: {
            Text("The audio file will be removed. This can't be undone.")
        }
        .confirmationDialog(
            "Remove \"\(songToRemove?.title ?? "song")\" from this project?",
            isPresented: Binding(
                get: { songToRemove != nil },
                set: { if !$0 { songToRemove = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Remove Song", role: .destructive) {
                if let song = songToRemove {
                    store.removeSong(id: song.id, fromProject: projectID)
                }
                songToRemove = nil
            }
            Button("Cancel", role: .cancel) { songToRemove = nil }
        }
    }

    private func deleteTake(_ take: ProjectTake) {
        if player.currentSongId == take.id.uuidString {
            player.stop()
        }
        if selectedTakeID == take.id {
            selectedTakeID = nil
        }
        store.deleteTake(id: take.id, fromProject: projectID)
    }

    private func playTake(_ take: ProjectTake) {
        selectedTakeID = take.id
        if player.currentSongId == take.id.uuidString {
            player.togglePlayPause()
        } else {
            player.play(url: store.url(for: take), songId: take.id.uuidString)
        }
    }
}
