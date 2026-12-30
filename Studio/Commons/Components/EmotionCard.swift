import SwiftUI

struct EmotionModel: Identifiable {
    let id: Int
    let name: String
    let icon: String
    let gradientColors: [Color]

    static let all: [EmotionModel] = [
        EmotionModel(
            id: 0,
            name: "Anger",
            icon: "flame",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        ),
        EmotionModel(
            id: 1,
            name: "Disgust",
            icon: "hand.raised",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        ),
        EmotionModel(
            id: 2,
            name: "Fear",
            icon: "eye",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        ),
        EmotionModel(
            id: 3,
            name: "Happiness",
            icon: "sun.max",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        ),
        EmotionModel(
            id: 4,
            name: "Sadness",
            icon: "drop",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        ),
        EmotionModel(
            id: 5,
            name: "Surprise",
            icon: "sparkles",
            gradientColors: [
                Color("blue-ribbon-400"),
                Color("blue-ribbon-700"),
                Color("blue-ribbon-950"),
            ]
        )
    ]
}

/// One card in the emotion picker stack.
/// The focused card is large with the accent gradient; the cards above and below it are dimmed.
struct LargeEmotionCard: View {
    let emotion: EmotionModel
    let isActive: Bool
    var isMarked: Bool = false
    var onToggle: () -> Void = {}

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            background

            if isActive {
                VStack(spacing: 14) {
                    Text(emotion.name)
                        .font(.urbanist(26, .bold, relativeTo: .title2))
                        .foregroundStyle(.white)
                    Image(systemName: emotion.icon)
                        .font(.system(size: 52, weight: .regular))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                // Name at the top and icon at the bottom, so whichever edge peeks out
                // from behind the focused card still shows something.
                VStack(spacing: 0) {
                    Text(emotion.name)
                        .font(.urbanist(18, .bold, relativeTo: .headline))
                        .foregroundStyle(Color.white.opacity(0.5))
                    Spacer(minLength: 0)
                    Image(systemName: emotion.icon)
                        .font(.system(size: 28, weight: .regular))
                        .foregroundStyle(Color.white.opacity(0.35))
                }
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if isActive {
                Button(action: onToggle) {
                    ZStack {
                        Circle()
                            .fill(isMarked ? Color.white : Color.white.opacity(0.7))
                        if isMarked {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Color("blue-ribbon-600"))
                        }
                    }
                    .frame(width: 24, height: 24)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(8)
                .accessibilityHidden(true)
            }
        }
        .clipShape(shape)
        .overlay(shape.strokeBorder(isActive ? Color.white.opacity(0.2) : Theme.stroke, lineWidth: 1))
        .shadow(color: isActive ? Color("blue-ribbon-600").opacity(0.45) : .clear, radius: 24, y: 10)
    }

    @ViewBuilder
    private var background: some View {
        if isActive {
            shape.fill(
                LinearGradient(
                    colors: [Color("blue-ribbon-400"), Color("blue-ribbon-600"), Color("blue-ribbon-700")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        } else {
            shape.fill(Theme.surface)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        LargeEmotionCard(emotion: EmotionModel.all[4], isActive: true, isMarked: true)
            .frame(width: 342, height: 172)
        LargeEmotionCard(emotion: EmotionModel.all[3], isActive: false)
            .frame(width: 260, height: 120)
    }
    .padding()
    .background(Color.black)
}
