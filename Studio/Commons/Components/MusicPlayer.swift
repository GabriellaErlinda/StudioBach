//
//  MusicPlayer.swift
//  Studio
//
//  Created by Nickson Leviel on 05/05/26.
//

import SwiftUI

/// Player card for a project's base recording: a waveform you can tap or drag to seek,
/// play/pause and 5-second skip buttons, and the elapsed and total time.
struct MusicPlayer: View {
    var audioURL: URL?
    /// Identifies the audio in `player` so the card knows whether it is the one playing.
    var songId: String?
    /// Known length in seconds, shown before playback starts.
    var knownDuration: Double = 0

    @ObservedObject var player: SnippetPlayerManager

    private var isLoaded: Bool {
        songId != nil && player.currentSongId == songId
    }

    private var progress: Double {
        isLoaded ? min(max(player.progress, 0), 1) : 0
    }

    private var totalTime: Double {
        isLoaded && player.duration > 0 ? player.duration : knownDuration
    }

    var body: some View {
        VStack(spacing: 14) {
            WaveformScrubber(seed: songId ?? "", progress: progress) { fraction in
                seek(to: fraction)
            }
            .frame(height: 76)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("blue-ribbon-800"), Color("blue-ribbon-950")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )

            HStack(spacing: 18) {
                Button(action: togglePlay) {
                    Image(systemName: isLoaded && player.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Color.black)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color.white))
                }
                .accessibilityLabel(isLoaded && player.isPlaying ? "Pause" : "Play")

                Button {
                    player.skipBackward()
                } label: {
                    Image(systemName: "gobackward.5")
                        .font(.system(size: 20, weight: .semibold))
                        .frame(width: 36, height: 44)
                }
                .disabled(!isLoaded)
                .accessibilityLabel("Back 5 seconds")

                Button {
                    player.skipForward()
                } label: {
                    Image(systemName: "goforward.5")
                        .font(.system(size: 20, weight: .semibold))
                        .frame(width: 36, height: 44)
                }
                .disabled(!isLoaded)
                .accessibilityLabel("Forward 5 seconds")

                Spacer(minLength: 0)

                HStack(spacing: 0) {
                    Text(player.formatTime(isLoaded ? player.currentTime : 0))
                        .foregroundStyle(.white)
                    Text(" / \(player.formatTime(totalTime))")
                        .foregroundStyle(Theme.textTertiary)
                }
                .font(.urbanist(15, .semibold, relativeTo: .subheadline).monospacedDigit())
                .accessibilityElement(children: .combine)
            }
            .foregroundStyle(.white)
            .buttonStyle(.pressable)
        }
        .padding(12)
        .studioCard(cornerRadius: 30)
    }

    private func togglePlay() {
        if isLoaded {
            player.togglePlayPause()
        } else if let url = audioURL {
            player.play(url: url, songId: songId)
        }
    }

    private func seek(to fraction: Double) {
        if isLoaded {
            player.seek(to: fraction)
        } else if let url = audioURL {
            player.play(url: url, songId: songId)
        }
    }
}

/// Decorative waveform. Bars left of the playhead are highlighted.
/// The shape comes from `seed`, so each recording always looks the same.
private struct WaveformScrubber: View {
    let seed: String
    let progress: Double
    let onSeek: (Double) -> Void

    private static let barCount = 36

    private var heights: [CGFloat] {
        // FNV-1a hash of the seed: stable across launches, unlike `hashValue`.
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in seed.utf8 {
            hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3
        }
        return (0..<Self.barCount).map { _ in
            hash = hash &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return 0.2 + CGFloat(hash >> 40) / CGFloat(1 << 24) * 0.8
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let heights = heights
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                HStack(alignment: .center, spacing: 0) {
                    ForEach(0..<Self.barCount, id: \.self) { index in
                        let played = Double(index) / Double(Self.barCount) < progress
                        Capsule()
                            .fill(played ? Theme.accentLight : Color.white.opacity(0.55))
                            .frame(width: 3, height: max(6, proxy.size.height * 0.85 * heights[index]))
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxHeight: .infinity)

                // Playhead
                VStack(spacing: 0) {
                    Image(systemName: "triangle.fill")
                        .font(.system(size: 8))
                        .rotationEffect(.degrees(180))
                        .foregroundStyle(Color("blue-ribbon-300"))
                    Rectangle()
                        .fill(Color("blue-ribbon-300"))
                        .frame(width: 1.5)
                }
                .offset(x: max(0, min(width, width * progress)) - 4)
                .frame(width: 8)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { value in
                        onSeek(min(max(0, value.location.x / max(width, 1)), 1))
                    }
            )
            .animation(.linear(duration: 0.25), value: progress)
        }
        .accessibilityElement()
        .accessibilityLabel("Playback position")
        .accessibilityValue("\(Int(progress * 100)) percent")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onSeek(min(1, progress + 0.1))
            case .decrement: onSeek(max(0, progress - 0.1))
            @unknown default: break
            }
        }
    }
}

#Preview {
    MusicPlayer(audioURL: nil, songId: "take-1", knownDuration: 95, player: SnippetPlayerManager())
        .padding()
        .background(StudioBackground())
}
