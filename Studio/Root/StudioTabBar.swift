//
//  StudioTabBar.swift
//  Studio
//
//  Floating capsule tab bar. The selected tab gets the accent gradient pill.
//

import SwiftUI

struct StudioTabBar: View {
    /// Space screens leave at the bottom for the bar: 64pt bar plus margins.
    static let reservedHeight: CGFloat = 80

    @Binding var selection: AppTab
    @Namespace private var pill

    private struct Item {
        let tab: AppTab
        let title: String
        let icon: String
    }

    private let items = [
        Item(tab: .record, title: "Record", icon: "mic.fill"),
        Item(tab: .projects, title: "Projects", icon: "folder.fill")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.tab) { item in
                button(for: item)
            }
        }
        .padding(5)
        .background(Capsule().fill(Color(red: 0.15, green: 0.15, blue: 0.16)))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
        .shadow(color: .black.opacity(0.5), radius: 18, y: 8)
    }

    private func button(for item: Item) -> some View {
        let isSelected = selection == item.tab
        return Button {
            guard selection != item.tab else { return }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                selection = item.tab
            }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: item.icon)
                    .font(.system(size: 18, weight: .semibold))
                    .frame(height: 22)
                Text(item.title)
                    .font(.urbanist(12, .semibold, relativeTo: .caption))
            }
            .foregroundStyle(isSelected ? Color.white : Color.white.opacity(0.32))
            .frame(width: 100, height: 54)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Theme.accentGradient)
                        .matchedGeometryEffect(id: "pill", in: pill)
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    ZStack {
        StudioBackground()
        StudioTabBar(selection: .constant(.record))
    }
}
