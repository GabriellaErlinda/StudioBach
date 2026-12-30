import SwiftUI

/// Row for a saved reference song inside a project. Placed inside a grouped card.
struct SavedSongCard: View {
    let song: Song

    var body: some View {
        HStack(spacing: 14) {
            SongArtwork(song: song, size: 48)

            VStack(alignment: .leading, spacing: 3) {
                Text(song.title)
                    .font(.urbanist(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text(song.artist)
                    .font(.urbanist(14, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            Image(systemName: "arrow.up.forward.square")
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Color.white.opacity(0.85))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens song details")
    }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(SampleData.songs) { song in
            SavedSongCard(song: song)
        }
    }
    .studioCard()
    .padding()
    .background(Color.black)
}
