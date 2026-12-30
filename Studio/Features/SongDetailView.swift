import SwiftUI

/// Details of one matched song: preview, emotions, chords and "Add to Project".
struct SongDetailView: View {
    let entry: Song
    @EnvironmentObject private var store: ProjectStore
    @State private var showAddToProject = false
    @State private var addedProjectName: String?

    /// The API can return many moods. Two fit on one row.
    private var visibleEmotions: [(name: String, icon: String)] {
        entry.emotion.prefix(2).enumerated().map { index, name in
            let icon = index < entry.emotionIcon.count ? entry.emotionIcon[index] : Song.iconForMood(name)
            return (name, icon)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                SongDetailCard(entry: entry)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 12)

                if !visibleEmotions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "Emotion")
                        HStack(spacing: 10) {
                            ForEach(visibleEmotions.indices, id: \.self) { index in
                                EmotionPill(emotion: visibleEmotions[index].name, iconName: visibleEmotions[index].icon)
                            }
                        }
                    }
                }

                if !entry.chords.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        SectionLabel(title: "Matching Chords", color: Theme.textTertiary)
                        HStack(spacing: 10) {
                            ForEach(entry.chords.indices, id: \.self) { index in
                                ChordCard(
                                    chord: entry.chords[index],
                                    chordImage: index < entry.chordImage.count ? entry.chordImage[index] : "chord"
                                )
                            }
                        }
                    }
                }

                Button {
                    showAddToProject = true
                } label: {
                    Label("Add to Project", systemImage: "folder.fill")
                }
                .buttonStyle(.studioPrimary(fullWidth: true))

                creditLine
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(StudioBackground())
        .sheet(isPresented: $showAddToProject) {
            AddToProjectSheet(song: entry) { name in
                addedProjectName = name
            }
            .environmentObject(store)
            .presentationDetents([.medium, .large])
        }
        .alert("Added to \(addedProjectName ?? "project")", isPresented: Binding(
            get: { addedProjectName != nil },
            set: { if !$0 { addedProjectName = nil } }
        )) {
            Button("OK", role: .cancel) { }
        }
    }
}

extension SongDetailView {
    /// Credit for tracks that come from the search API (Jamendo, Creative Commons).
    @ViewBuilder
    fileprivate var creditLine: some View {
        if entry.songId != nil {
            VStack(spacing: 6) {
                Text("\"\(entry.title)\" by \(entry.artist), via Jamendo")
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
                HStack(spacing: 16) {
                    if let license = entry.licenseURL, let url = URL(string: license) {
                        Link("Creative Commons license", destination: url)
                    }
                    if let url = URL(string: entry.shareURL ?? "https://www.jamendo.com") {
                        Link("View on Jamendo", destination: url)
                    }
                }
                .foregroundStyle(Theme.accentText)
            }
            .font(.urbanist(13, .medium, relativeTo: .footnote))
            .foregroundStyle(Theme.textTertiary)
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    NavigationStack {
        SongDetailView(entry: SampleData.songs[0])
            .studioNavbar()
    }
    .environmentObject(ProjectStore(persist: false))
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
