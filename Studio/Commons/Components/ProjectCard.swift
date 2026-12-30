//
//  ProjectCard.swift
//  Studio
//
//  Created by Gabriella Erlinda on 04/05/26.
//

import SwiftUI

/// Row in the project list: title, subtitle, recent song covers and a chevron.
struct ProjectCard: View {
    let project: ProjectCardModel

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(project.title.uppercased())
                    .font(.urbanist(18, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(1)
                Text(project.subtitle)
                    .font(.urbanist(15, .medium, relativeTo: .subheadline))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            RecentSongsStack(songs: project.songs, hasTakes: !project.takes.isEmpty)

            Image(systemName: "chevron.right")
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(.white)
                .padding(.leading, 4)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .studioCard(cornerRadius: 26)
        .contentShape(RoundedRectangle(cornerRadius: 26))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the project")
    }
}

/// Overlapping album covers of the latest saved songs (max 3).
private struct RecentSongsStack: View {
    let songs: [Song]
    let hasTakes: Bool

    var body: some View {
        HStack(spacing: -12) {
            ForEach(Array(songs.suffix(3).reversed())) { song in
                SongArtwork(song: song, size: 40)
                    .overlay(Circle().strokeBorder(Theme.surface, lineWidth: 2))
            }
            if songs.isEmpty && hasTakes {
                Image(systemName: "waveform")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.accentLight)
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color("blue-ribbon-950")))
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack {
        ProjectCard(project: ProjectCardModel(title: "Project 3", songs: SampleData.songs))
        ProjectCard(project: ProjectCardModel(title: "Project 2"))
    }
    .padding()
    .background(StudioBackground())
}
