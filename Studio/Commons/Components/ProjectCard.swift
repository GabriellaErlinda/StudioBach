//
//  ProjectCard.swift
//  Studio
//
//  Created by Gabriella Erlinda on 04/05/26.
//

import SwiftUI

struct ProjectCard: View {
    let project: ProjectCardModel
    
    let themeColor = Color(red: 135/255, green: 153/255, blue: 239/255) // #8799EF
    let cardBackgroundColor = Color(red: 0.08, green: 0.07, blue: 0.13) // Dark purple-black
    
    var body: some View {
        HStack {
            // Sisi Kiri: Teks
            VStack(alignment: .leading, spacing: 4) {
                Text(project.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                Text(project.subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(themeColor)
            }
            
            Spacer()
            
            // Sisi Kanan: Logika Stack Gambar (Max 3, numpuk)
            RecentSongsStack(songs: project.songs, hasTakes: !project.takes.isEmpty)
            
            Image(systemName: "chevron.right")
                .font(.system(size: 20, weight: .light))
                .foregroundColor(.white)
                .padding(.leading, 8)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(cardBackgroundColor)
        .cornerRadius(32)
        .overlay(
            RoundedRectangle(cornerRadius: 32)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
    }
}

// Overlapping album covers of the latest saved songs (max 3)
private struct RecentSongsStack: View {
    let songs: [Song]
    let hasTakes: Bool

    var body: some View {
        HStack(spacing: -12) {
            ForEach(Array(songs.suffix(3).reversed())) { song in
                CircularSongImage(urlString: song.imageURL)
            }
            if songs.isEmpty && hasTakes {
                CircularSongImage(urlString: nil, systemName: "waveform")
            }
        }
    }
}

private struct CircularSongImage: View {
    let urlString: String?
    var systemName: String = "music.note"

    var body: some View {
        Group {
            if let urlString, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    if let image = phase.image {
                        image.resizable().scaledToFill()
                    } else {
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: 40, height: 40)
        .clipShape(Circle())
        .overlay(Circle().stroke(Color.black, lineWidth: 2))
    }

    private var placeholder: some View {
        Image(systemName: systemName)
            .resizable()
            .scaledToFit()
            .padding(10)
            .foregroundColor(.white.opacity(0.7))
            .background(Color.gray.opacity(0.3))
    }
}
