//
//  EmotionDetailCard.swift
//  Minty
//
//  Created by Nickson Leviel on 04/05/26.
//

import SwiftUI

/// Dark capsule with an icon and an emotion name.
struct EmotionPill: View {
    let emotion: String
    let iconName: String
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 8 : 10) {
            Image(systemName: iconName)
                .font(.system(size: compact ? 15 : 18, weight: .regular))
            Text(emotion.capitalized)
                .font(.urbanist(compact ? 15 : 17, .semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, compact ? 16 : 22)
        .padding(.vertical, compact ? 10 : 14)
        .background(Capsule().fill(Theme.surface))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.28), lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HStack {
        EmotionPill(emotion: "Sadness", iconName: "drop")
        EmotionPill(emotion: "Sadness", iconName: "drop", compact: true)
    }
    .padding()
    .background(Color.black)
}
