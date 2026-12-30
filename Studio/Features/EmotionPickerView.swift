//
//  EmotionPickerView.swift
//  Studio
//
//  Created by Gabriella Erlinda on 04/05/26.
//

import SwiftUI

/// Lets the user pick up to three emotions from a vertical card stack.
/// Swipe up or down (or tap a dimmed card) to move; tap the focused card to select it.
struct EmotionPickerView: View {
    let recordedAudioURL: URL?

    @State private var focusedIndex = 1
    @State private var selectedEmotionIDs: Set<Int> = []
    @State private var dragOffset: CGFloat = 0

    private let emotions = EmotionModel.all
    private let maxSelection = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.horizontal, 24)
                .padding(.top, 24)

            Spacer(minLength: 24)

            cardStack
                .frame(maxWidth: .infinity)
                .frame(height: 300)

            Spacer(minLength: 24)

            NavigationLink {
                SongResultsView(recordedAudioURL: recordedAudioURL)
                    .studioNavbar()
            } label: {
                Text("Continue")
                    .padding(.horizontal, 20)
            }
            .buttonStyle(SecondaryButtonStyle(fontSize: 18))
            .frame(maxWidth: .infinity)
            .padding(.bottom, 32)
        }
        .background(StudioBackground())
        .sensoryFeedback(.selection, trigger: focusedIndex)
        .sensoryFeedback(.impact(weight: .light), trigger: selectedEmotionIDs)
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Current State")
                .font(.urbanist(28, .semibold, relativeTo: .largeTitle))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)

            Text("Select the term that best describes your primary emotion right now.")
                .font(.urbanist(16, .medium))
                .foregroundStyle(Color.white.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)

            Text("\(selectedEmotionIDs.count)/\(maxSelection) selected")
                .font(.urbanist(15, .medium))
                .foregroundStyle(Theme.textTertiary)
                .contentTransition(.numericText())
        }
    }

    private var cardStack: some View {
        GeometryReader { proxy in
            let activeWidth = min(proxy.size.width - 48, 360)
            ZStack {
                ForEach(emotions.indices, id: \.self) { index in
                    let distance = index - focusedIndex
                    if abs(distance) <= 1 {
                        let isActive = distance == 0
                        LargeEmotionCard(
                            emotion: emotions[index],
                            isActive: isActive,
                            isMarked: selectedEmotionIDs.contains(index),
                            onToggle: { toggle(index) }
                        )
                        .frame(width: isActive ? activeWidth : activeWidth * 0.7,
                               height: isActive ? 172 : 130)
                        .offset(y: isActive ? dragOffset * 0.4 : CGFloat(distance) * 62)
                        .opacity(isActive ? 1 : 0.75)
                        .zIndex(isActive ? 1 : 0)
                        .onTapGesture {
                            if isActive {
                                toggle(index)
                            } else {
                                focus(index)
                            }
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.9)))
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 12)
                    .onChanged { value in dragOffset = value.translation.height }
                    .onEnded { value in
                        let distance = value.predictedEndTranslation.height
                        if distance < -60 {
                            focus(focusedIndex + 1)
                        } else if distance > 60 {
                            focus(focusedIndex - 1)
                        }
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { dragOffset = 0 }
                    }
            )
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Emotion")
        .accessibilityValue("\(emotions[focusedIndex].name), \(selectedEmotionIDs.contains(focusedIndex) ? "selected" : "not selected")")
        .accessibilityHint("Swipe up or down to change. Double tap to select.")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: focus(focusedIndex + 1)
            case .decrement: focus(focusedIndex - 1)
            @unknown default: break
            }
        }
        .accessibilityAction { toggle(focusedIndex) }
    }

    // MARK: - Actions

    private func focus(_ index: Int) {
        guard emotions.indices.contains(index) else { return }
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            focusedIndex = index
        }
    }

    private func toggle(_ index: Int) {
        withAnimation(.easeOut(duration: 0.15)) {
            if selectedEmotionIDs.contains(index) {
                selectedEmotionIDs.remove(index)
            } else if selectedEmotionIDs.count < maxSelection {
                selectedEmotionIDs.insert(index)
            }
        }
    }
}

#Preview {
    NavigationStack {
        EmotionPickerView(recordedAudioURL: nil)
            .studioNavbar()
    }
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
