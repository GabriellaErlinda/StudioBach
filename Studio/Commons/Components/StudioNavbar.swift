//
//  NavBar.swift
//  Studio
//
//  Created by Nickson Leviel on 05/05/26.
//

import SwiftUI

/// Shared navigation bar: "BACH STUDIO" title, the system back button on pushed screens,
/// and an optional info button that opens the app info card.
///
/// The back button is the system one, so it only appears on pushed screens (never on a tab's
/// first screen) and the swipe-back gesture keeps working.
struct StudioNavbar: ViewModifier {
    var showsInfoButton: Bool
    @EnvironmentObject private var router: AppRouter

    func body(content: Content) -> some View {
        content
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            // Keeps content clear of the floating tab bar drawn by ContentView.
            // Applied per screen because insets set outside a NavigationStack don't reach its screens.
            .safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear
                    .frame(height: StudioTabBar.reservedHeight)
                    .allowsHitTesting(false)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("BACH STUDIO")
                        .font(.urbanist(20, .semibold, relativeTo: .headline))
                        .tracking(0.5)
                        .foregroundStyle(Theme.accentLight)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityLabel("Bach Studio")
                }
                if showsInfoButton {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            router.isInfoPresented = true
                        } label: {
                            Image(systemName: "info")
                                .font(.system(size: 17, weight: .semibold))
                        }
                        .accessibilityLabel("About Bach Studio")
                    }
                }
            }
    }
}

enum StudioNavigationAppearance {
    /// Shows only the chevron on back buttons, without the "Back" text. Call once at launch.
    static func configure() {
        let back = UIBarButtonItemAppearance(style: .plain)
        back.normal.titleTextAttributes = [.foregroundColor: UIColor.clear]
        back.highlighted.titleTextAttributes = [.foregroundColor: UIColor.clear]
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backButtonAppearance = back
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
    }
}

extension View {
    func studioNavbar(showsInfoButton: Bool = false) -> some View {
        modifier(StudioNavbar(showsInfoButton: showsInfoButton))
    }
}
