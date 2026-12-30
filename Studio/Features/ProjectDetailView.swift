//
//  ProjectDetailView.swift
//  projectdetail
//
//  Created by Rendi Septrian on 03/05/26.
//

import SwiftUI

/// One project: base recording player, emotion, saved songs and recording history.
struct ProjectDetailView: View {
    @EnvironmentObject var store: ProjectStore
    @StateObject private var player = SnippetPlayerManager()
    @Environment(\.isTabActive) private var isTabActive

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

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                header

                if let take = baseTake {
                    baseRecordingSection(take)
                }

                if let emotion = project.songs.last?.emotion.first {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "Selected Emotion")
                        EmotionPill(emotion: emotion, iconName: Song.iconForMood(emotion), compact: true)
                    }
                }

                songReferencesSection
                recordingHistorySection
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(StudioBackground())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            NavigationLink {
                RecordingNewTakeView(returnCard: project)
                    .studioNavbar()
            } label: {
                Label("RECORD NEW TAKE", systemImage: "mic.fill")
                    .tracking(0.4)
            }
            .buttonStyle(.studioPrimary(fullWidth: false, fontSize: 15))
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(stops: [.init(color: Theme.backgroundBottom.opacity(0), location: 0),
                                       .init(color: Theme.backgroundBottom, location: 0.45)],
                               startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
        }
        .onDisappear { player.pause() }
        .onChange(of: isTabActive) { _, active in
            if !active { player.pause() }
        }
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

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("LIBRARY / \(project.title.uppercased())")
                .font(.urbanist(13, .semibold, relativeTo: .footnote))
                .tracking(0.3)
                .foregroundStyle(Theme.textTertiary)
                .lineLimit(1)
            Text("Current Status")
                .font(.urbanist(32, .bold, relativeTo: .largeTitle))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, 8)
    }

    private func baseRecordingSection(_ take: ProjectTake) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionLabel(title: "Current Base Recording")
                Spacer(minLength: 8)
                Text(take.name)
                    .font(.urbanist(14, .semibold, relativeTo: .footnote))
                    .foregroundStyle(Theme.accentLight)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color("blue-ribbon-950")))
                    .overlay(Capsule().strokeBorder(Color("blue-ribbon-700").opacity(0.8), lineWidth: 1))
            }
            MusicPlayer(
                audioURL: store.url(for: take),
                songId: take.id.uuidString,
                knownDuration: take.duration,
                player: player
            )
        }
    }

    private var songReferencesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionLabel(title: "Song References")
                Spacer()
                if !project.songs.isEmpty {
                    Text(project.songs.count == 1 ? "1 song saved" : "\(project.songs.count) songs saved")
                        .font(.urbanist(13, .semibold, relativeTo: .footnote))
                        .foregroundStyle(Theme.accentText)
                }
            }

            if project.songs.isEmpty {
                Text("No reference songs yet. Open a song from your search results and tap \"Add to Project\".")
                    .font(.urbanist(15, .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(project.songs.enumerated()), id: \.element.id) { index, song in
                        NavigationLink {
                            SongDetailView(entry: song)
                                .studioNavbar()
                        } label: {
                            SavedSongCard(song: song)
                        }
                        .buttonStyle(.pressable)
                        .contextMenu {
                            Button(role: .destructive) {
                                songToRemove = song
                            } label: {
                                Label("Remove from Project", systemImage: "trash")
                            }
                        }
                        if index < project.songs.count - 1 {
                            Rectangle()
                                .fill(Theme.stroke)
                                .frame(height: 1)
                                .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.vertical, 4)
                .studioCard(cornerRadius: 26)
            }
        }
    }

    private var recordingHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recording History")
                    .font(.urbanist(26, .bold, relativeTo: .title))
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Menu {
                    Picker("Sort", selection: $sortOrder) {
                        Label("Latest first", systemImage: "arrow.down").tag(SortOrder.latest)
                        Label("Earliest first", systemImage: "arrow.up").tag(SortOrder.earliest)
                    }
                } label: {
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Sort recordings")
            }

            if project.takes.isEmpty {
                Text("No recordings yet.")
                    .font(.urbanist(15, .medium))
                    .foregroundStyle(Theme.textSecondary)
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
    }

    // MARK: - Helpers

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .none
        f.timeStyle = .short
        return f
    }()

    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.setLocalizedDateFormatFromTemplate("MMM d")
        return f
    }()

    /// "Today • 14:22 • 0:45"
    private func subtitle(for take: ProjectTake) -> String {
        let calendar = Calendar.current
        let day: String
        if calendar.isDateInToday(take.dateRecorded) {
            day = "Today"
        } else if calendar.isDateInYesterday(take.dateRecorded) {
            day = "Yesterday"
        } else {
            day = Self.dayFormatter.string(from: take.dateRecorded)
        }
        let minutes = Int(take.duration) / 60
        let seconds = Int(take.duration) % 60
        let length = "\(minutes):\(String(format: "%02d", seconds))"
        return "\(day) • \(Self.timeFormatter.string(from: take.dateRecorded)) • \(length)"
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

#Preview {
    NavigationStack {
        ProjectDetailView(project: ProjectCardModel(title: "Project 1", songs: SampleData.songs))
            .studioNavbar()
    }
    .environmentObject(ProjectStore(persist: false))
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
