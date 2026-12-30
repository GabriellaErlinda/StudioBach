import SwiftUI

/// Uploads the recording, then shows matching songs in a horizontal carousel.
/// The centered card's preview snippet plays automatically.
struct SongResultsView: View {
    let recordedAudioURL: URL?

    @State private var songs: [Song] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var visibleCount = 5
    @State private var currentIndex: Int = 0
    @State private var scrolledIndex: Int?
    @StateObject private var playerManager = SnippetPlayerManager()
    @Environment(\.isTabActive) private var isTabActive

    private let service = AudioSearchService.shared

    #if DEBUG
    /// Shows `previewSongs` without calling the API. For previews and design checks only.
    init(recordedAudioURL: URL?, previewSongs: [Song]) {
        self.recordedAudioURL = recordedAudioURL
        _songs = State(initialValue: previewSongs)
    }
    #endif

    init(recordedAudioURL: URL?) {
        self.recordedAudioURL = recordedAudioURL
    }

    var body: some View {
        ZStack {
            StudioBackground()

            if isLoading {
                loadingView
            } else if let error = errorMessage {
                errorView(error)
            } else {
                resultsView
            }
        }
        .onAppear {
            if songs.isEmpty && !isLoading {
                performSearch()
            }
        }
        .onDisappear {
            playerManager.stop()
        }
        .onChange(of: isTabActive) { _, active in
            if !active { playerManager.pause() }
        }
    }

    // MARK: - Loading

    private var loadingView: some View {
        VStack(spacing: 24) {
            ProgressView()
                .controlSize(.large)
                .tint(Theme.accentLight)

            VStack(spacing: 10) {
                Text("Analyzing your recording...")
                    .font(.urbanist(22, .bold, relativeTo: .title2))
                    .foregroundStyle(Theme.textPrimary)

                Text("Finding songs that match your melody. This may take up to a minute.\nYour recording is sent to our server for matching.")
                    .font(.urbanist(15, .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 32)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Error

    private func errorView(_ message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.accentLight)

            Text("Something went wrong")
                .font(.urbanist(22, .bold, relativeTo: .title2))
                .foregroundStyle(Theme.textPrimary)

            Text(message)
                .font(.urbanist(15, .medium))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            if recordedAudioURL != nil {
                Button("Try Again", action: performSearch)
                    .buttonStyle(.studioPrimary)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, 32)
    }

    // MARK: - Results

    private var resultsView: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {
                VStack(spacing: 10) {
                    Label {
                        Text("Your reference songs are here.")
                    } icon: {
                        Image(systemName: "music.note.list")
                    }
                    .font(.urbanist(26, .bold, relativeTo: .title))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)

                    Text("These songs are built from the same harmonic DNA as your progression. Tap any of them to see how close they feel.")
                        .font(.urbanist(16, .regular))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                if songs.isEmpty {
                    Text("No matching songs were found. Try a longer or clearer recording.")
                        .font(.urbanist(16, .medium))
                        .foregroundStyle(Theme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                        .padding(.top, 40)
                } else {
                    carousel
                    nowPlaying
                }
            }
            .padding(.bottom, 24)
        }
    }

    private var carousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 16) {
                ForEach(Array(songs.prefix(visibleCount).enumerated()), id: \.element.id) { index, entry in
                    SongCard(entry: entry)
                        .id(index)
                        .scrollTransition(.interactive) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity ? 1.0 : 0.92)
                                .opacity(phase.isIdentity ? 1.0 : 0.6)
                        }
                }

                if visibleCount < songs.count {
                    ShowMoreCard {
                        withAnimation(.spring()) {
                            visibleCount += 5
                        }
                    }
                    .id(visibleCount)
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: $scrolledIndex)
        .safeAreaPadding(.horizontal, 50)
        .onChange(of: scrolledIndex) { _, newIndex in
            // The "Show more" card also has an id, so check the index belongs to a visible song.
            guard let newIndex, newIndex < min(visibleCount, songs.count), currentIndex != newIndex else { return }
            currentIndex = newIndex
            playSnippet(for: songs[newIndex])
        }
    }

    @ViewBuilder
    private var nowPlaying: some View {
        if playerManager.isPlaying, currentIndex < songs.count {
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .symbolEffect(.variableColor.iterative, isActive: playerManager.isPlaying)
                    .foregroundStyle(Theme.accentText)
                Text("Now playing: \(songs[currentIndex].title)")
                    .font(.urbanist(14, .semibold, relativeTo: .footnote))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(1)
                Button {
                    playerManager.pause()
                } label: {
                    Image(systemName: "pause.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.white.opacity(0.12)))
                }
                .accessibilityLabel("Pause preview")
            }
            .padding(.leading, 16)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .background(Capsule().fill(Theme.surface))
            .overlay(Capsule().strokeBorder(Theme.stroke, lineWidth: 1))
            .padding(.horizontal, 24)
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    // MARK: - Playback

    private func playSnippet(for song: Song) {
        guard let songId = song.songId,
              let start = song.timestampStart,
              let end = song.timestampEnd,
              let url = service.snippetURL(songId: songId, start: start, end: end) else { return }
        playerManager.play(url: url, songId: songId)
    }

    // MARK: - API

    private func performSearch() {
        guard let audioURL = recordedAudioURL else {
            errorMessage = "No recording found. Go back and record or import audio first."
            return
        }

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let results = try await service.search(audioURL: audioURL)
                await MainActor.run {
                    songs = results.map { Song(from: $0) }
                    isLoading = false
                    if let firstSong = songs.first {
                        playSnippet(for: firstSong)
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                }
            }
        }
    }
}

/// Last card in the carousel. Reveals five more results.
struct ShowMoreCard: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 16) {
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 72, height: 72)
                    .background(Circle().fill(Theme.accentGradientDiagonal))

                Text("SHOW MORE")
                    .font(.urbanist(18, .bold, relativeTo: .headline))
                    .tracking(0.5)
                    .foregroundStyle(.white)
            }
            .frame(width: SongCard.size.width, height: SongCard.size.height)
            .studioCard(cornerRadius: 36)
        }
        .buttonStyle(.pressable)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        SongResultsView(recordedAudioURL: nil, previewSongs: SampleData.songs)
            .studioNavbar()
    }
    .environmentObject(AppRouter())
    .environmentObject(ProjectStore(persist: false))
    .preferredColorScheme(.dark)
}
#endif
