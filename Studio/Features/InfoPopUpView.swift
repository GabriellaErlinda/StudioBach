//
//  InfoPopUpView.swift
//  BachStudio
//
//  Created by Gabriella Erlinda on 06/05/26.
//

import SwiftUI

/// Full-screen dimmed overlay with a centered card that explains the app.
/// Shown from the info button in the navigation bar.
struct InfoPopUpView: View {
    @Binding var isPresented: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .ignoresSafeArea()
                .onTapGesture(perform: dismiss)
                .accessibilityHidden(true)

            card
                .padding(.horizontal, 24)
                .frame(maxWidth: 420)
                .transition(.scale(scale: 0.94).combined(with: .opacity))
        }
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, dismiss)
    }

    private var card: some View {
        VStack(spacing: 24) {
            Image("studio_logo")
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text("Get in Composing")
                    .font(.urbanist(28, .bold, relativeTo: .title))
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                Text("All you need for fast, accurate chords and melody.")
                    .font(.urbanist(16, .medium))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 14) {
                FeatureRow(icon: "waveform", text: "Record or import your melody")
                FeatureRow(icon: "music.note.list", text: "Get suggested songs that match it")
                FeatureRow(icon: "folder.fill", text: "Save takes and songs into projects")
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Button("Get Started", action: dismiss)
                .buttonStyle(.studioPrimary(fullWidth: true))
        }
        .padding(.horizontal, 24)
        .padding(.top, 36)
        .padding(.bottom, 24)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(Color(red: 0.09, green: 0.09, blue: 0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 32, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color("blue-ribbon-800").opacity(0.55), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .strokeBorder(Theme.stroke, lineWidth: 1)
        )
        .overlay(alignment: .topTrailing) {
            Button(action: dismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.textSecondary)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(Color.white.opacity(0.1)))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Close")
            .padding(10)
        }
        .shadow(color: .black.opacity(0.5), radius: 30, y: 12)
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.2)) {
            isPresented = false
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Theme.accentLight)
                .frame(width: 44, height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color("blue-ribbon-950"))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color("blue-ribbon-700").opacity(0.6), lineWidth: 1)
                )
                .accessibilityHidden(true)

            Text(text)
                .font(.urbanist(16, .semibold))
                .foregroundStyle(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ZStack {
        StudioBackground(glow: true)
        InfoPopUpView(isPresented: .constant(true))
    }
}
