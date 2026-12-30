import SwiftUI

/// Row in a project's recording history: play button, name, date and length, and a share button.
struct RecordHistoryCard: View {
    let model: RecordHistoryCardModel
    var isPlaying: Bool = false
    var onPlay: () -> Void = {}

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onPlay) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Theme.accentGradientDiagonal))
            }
            .buttonStyle(.pressable)
            .accessibilityLabel(isPlaying ? "Pause \(model.title)" : "Play \(model.title)")

            VStack(alignment: .leading, spacing: 4) {
                Text(model.title)
                    .font(.urbanist(17, .bold, relativeTo: .headline))
                    .foregroundStyle(Theme.textPrimary)
                    .lineLimit(2)
                Text(model.subtitle)
                    .font(.urbanist(13, .medium, relativeTo: .footnote))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)

            Spacer(minLength: 8)

            if let fileURL = model.fileURL {
                ShareLink(item: fileURL) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 19, weight: .regular))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Share \(model.title)")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 8)
        .padding(.vertical, 12)
        .studioCard(cornerRadius: 24)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        RecordHistoryCard(model: RecordHistoryCardModel(title: "Vocal Take_04 (Harmony Focus)", subtitle: "Today • 14:22 • 0:45"))
            .padding()
    }
}
