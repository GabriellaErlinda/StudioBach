import SwiftUI

/// Top card on the song detail screen: artwork, title, artist and a preview play button.
struct SongDetailCard: View {
    let entry: Song
    @StateObject private var player = SnippetPlayerManager()
    @Environment(\.isTabActive) private var isTabActive

    var body: some View {
        VStack(spacing: 0) {
            SongArtwork(song: entry, size: 200)
                .padding(.top, 20)

            VStack(spacing: 6) {
                Text(entry.title)
                    .font(.urbanist(26, .bold, relativeTo: .title2))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(entry.artist)
                    .font(.urbanist(17, .medium))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .accessibilityElement(children: .combine)

            if let url = snippetURL {
                previewButton(url: url)
                    .padding(.top, 18)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 20)
        .frame(maxWidth: 320)
        .studioCard(cornerRadius: 36)
        .shadow(color: .black.opacity(0.35), radius: 20, y: 10)
        .onDisappear { player.stop() }
        .onChange(of: isTabActive) { _, active in
            if !active { player.pause() }
        }
    }

    private var isThisPlaying: Bool {
        player.isPlaying && player.currentSongId == entry.songId
    }

    private func previewButton(url: URL) -> some View {
        VStack(spacing: 10) {
            Button {
                if isThisPlaying {
                    player.pause()
                } else if player.currentSongId == entry.songId, player.duration > 0 {
                    player.togglePlayPause()
                } else {
                    player.play(url: url, songId: entry.songId)
                }
            } label: {
                Label(isThisPlaying ? "Pause Preview" : "Play Preview",
                      systemImage: isThisPlaying ? "pause.fill" : "play.fill")
            }
            .buttonStyle(.studioPrimary(fullWidth: true))

            if player.currentSongId == entry.songId, player.duration > 0 {
                HStack(spacing: 10) {
                    Text(player.formatTime(player.currentTime))
                    ProgressView(value: min(max(player.progress, 0), 1))
                        .tint(Theme.accentText)
                    Text(player.formatTime(player.duration))
                }
                .font(.urbanist(12, .semibold, relativeTo: .caption).monospacedDigit())
                .foregroundStyle(Theme.textSecondary)
                .accessibilityElement(children: .combine)
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.2), value: player.duration > 0)
    }

    private var snippetURL: URL? {
        guard let songId = entry.songId,
              let start = entry.timestampStart,
              let end = entry.timestampEnd else {
            return nil
        }
        return AudioSearchService.shared.snippetURL(songId: songId, start: start, end: end)
    }
}

#Preview {
    SongDetailCard(entry: SampleData.songs[0])
        .padding()
        .background(StudioBackground())
}
