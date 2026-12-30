import SwiftUI

/// Carousel card on the results screen: artwork, title, artist and a "See details" button.
struct SongCard: View {
    static let size = CGSize(width: 290, height: 410)

    let entry: Song

    var body: some View {
        VStack(spacing: 0) {
            SongArtwork(song: entry, size: 220)
                .padding(.top, 20)

            Spacer(minLength: 12)

            VStack(spacing: 6) {
                Text(entry.title)
                    .font(.urbanist(26, .bold, relativeTo: .title2))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                Text(entry.artist)
                    .font(.urbanist(17, .medium))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)

            Spacer(minLength: 12)

            NavigationLink {
                SongDetailView(entry: entry)
                    .studioNavbar()
            } label: {
                Text("SEE DETAILS")
                    .tracking(0.4)
            }
            .buttonStyle(.studioPrimary(fullWidth: true))
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .accessibilityLabel("See details for \(entry.title)")
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .studioCard(cornerRadius: 36)
        .shadow(color: .black.opacity(0.35), radius: 20, y: 10)
    }
}

#Preview {
    NavigationStack {
        SongCard(entry: SampleData.songs[0])
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(StudioBackground())
    }
    .environmentObject(AppRouter())
}
