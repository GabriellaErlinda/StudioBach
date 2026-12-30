//
//  SongArtwork.swift
//  Studio
//
//  Circular album art: the remote image if the song has one, otherwise a local asset or a placeholder.
//

import SwiftUI

struct SongArtwork: View {
    let song: Song
    let size: CGFloat

    var body: some View {
        content
            .frame(width: size, height: size)
            .clipShape(Circle())
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var content: some View {
        if let urlString = song.imageURL, let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .empty:
                    ZStack {
                        placeholder
                        ProgressView().tint(.white)
                    }
                default:
                    placeholder
                }
            }
        } else if !song.imageName.isEmpty, UIImage(named: song.imageName) != nil {
            Image(song.imageName)
                .resizable()
                .scaledToFill()
        } else {
            placeholder
        }
    }

    private var placeholder: some View {
        ZStack {
            Circle().fill(
                LinearGradient(
                    colors: [Color("blue-ribbon-800"), Color("blue-ribbon-950")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            Image(systemName: "music.note")
                .font(.system(size: size * 0.32, weight: .medium))
                .foregroundStyle(Color.white.opacity(0.45))
        }
    }
}
