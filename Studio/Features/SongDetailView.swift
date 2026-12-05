import SwiftUI

struct SongDetailView: View {
    
    let entry: Song
    @EnvironmentObject private var store: ProjectStore
    @State private var showAddToProject = false
    @State private var addedProjectName: String?
    
    var body: some View {
        ZStack(alignment: .top) {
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
            
            VStack(alignment: .leading, spacing: 20) {
                SongDetailCard(entry: entry)
                    .padding(.vertical, 32)
                
                // Emotion / Moods section
                if !entry.emotion.isEmpty {
                    VStack(alignment: .leading) {
                        Text("EMOTION")
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 8) {
                            // Use .prefix(2) and Array() to keep it stable
                            let limitedEmotions = Array(entry.emotion.prefix(2))
                            
                            ForEach(limitedEmotions.indices, id: \.self) { index in
                                let iconName = index < entry.emotionIcon.count ? entry.emotionIcon[index] : "music.note"
                                EmotionPill(emotion: limitedEmotions[index], iconName: iconName)
                            }
                        }
                    }
                }
                
                // Chords section (only show if chords exist)
                if !entry.chords.isEmpty {
                    VStack(alignment: .leading) {
                        Text("MATCHING CHORDS")
                            .foregroundStyle(.white)
                            .fontWeight(.bold)
                        
                        HStack(spacing: 8) {
                            ForEach(entry.chords.indices, id: \.self) { index in
                                ChordCard(chord: entry.chords[index], chordImage: entry.chordImage[index])
                            }
                        }
                    }
                }
                
                // Score badge (nanti aja)
                // if let score = entry.score {
                //     VStack(alignment: .leading) {
                //         Text("MATCH CONFIDENCE")
                //             .foregroundStyle(.white)
                //             .fontWeight(.bold)
                        
                //         Text(String(format: "%.0f%%", score * 100))
                //             .font(.system(size: 28, weight: .bold, design: .monospaced))
                //             .foregroundStyle(Color(red: 0.53, green: 0.6, blue: 0.94))
                //     }
                // }
                
                Button(action: {
                    showAddToProject = true
                }) {
                    HStack(spacing: 10) {
                        Image(systemName: "folder.fill")
                        Text("Add to Project")
                    }
                    .padding()
                    .frame(width: 280)
                    .foregroundStyle(.white)
                    .fontWeight(.bold)
                    .studioGlass(regular: true, interactive: true)
                    .background(Color(red: 0.050980392156862744, green: 0, blue:0.3137254901960784)
                    .clipShape(RoundedRectangle(cornerRadius: 48)))
                    .overlay(
                        RoundedRectangle(cornerRadius: 48)
                            .stroke(Color.white, lineWidth: 0.5)
                    )
                }
                creditLine
            }
        }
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
            VStack(spacing: 2) {
                Text("\"\(entry.title)\" by \(entry.artist), via Jamendo")
                    .lineLimit(1)
                HStack(spacing: 8) {
                    if let license = entry.licenseURL, let url = URL(string: license) {
                        Link("Creative Commons license", destination: url)
                    }
                    if let url = URL(string: entry.shareURL ?? "https://www.jamendo.com") {
                        Link("View on Jamendo", destination: url)
                    }
                }
            }
            .font(.system(size: 11))
            .foregroundStyle(.white.opacity(0.5))
            .tint(Color(red: 0.53, green: 0.6, blue: 0.94))
            .frame(maxWidth: .infinity)
            .padding(.horizontal)
        }
    }
}

#Preview {
    SongDetailView(entry: Song(imageName: "laufey", title: "Promise", artist: "Laufey", emotion: ["Sadness", "Surprise"], emotionIcon: ["drop", "sparkles"]))
        .environmentObject(ProjectStore(persist: false))
}
