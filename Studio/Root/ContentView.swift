//
//  ContentView.swift
//  Minty
//
//  Created by User on 22/04/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var router = AppRouter()

    var body: some View {
        ZStack {
            tab(.record) {
                RecordingSoundView()
                    .studioNavbar(showsInfoButton: true)
            }
            tab(.projects) {
                ProjectListView()
                    .studioNavbar()
            }
        }
        .overlay(alignment: .bottom) {
            StudioTabBar(selection: $router.selectedTab)
                .padding(.bottom, 4)
        }
        .overlay {
            if router.isInfoPresented {
                InfoPopUpView(isPresented: $router.isInfoPresented)
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .animation(.easeOut(duration: 0.2), value: router.isInfoPresented)
        .environmentObject(router)
        .tint(.white)
        .preferredColorScheme(.dark)
        // Fixed layouts stay readable up to this size.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Both tabs stay alive so each keeps its navigation history, like a system TabView.
    private func tab<Content: View>(_ tab: AppTab, @ViewBuilder content: () -> Content) -> some View {
        let isActive = router.selectedTab == tab
        return NavigationStack {
            content()
        }
        .environment(\.isTabActive, isActive)
        .opacity(isActive ? 1 : 0)
        .allowsHitTesting(isActive)
        .accessibilityHidden(!isActive)
    }
}

#Preview {
    ContentView()
        .environmentObject(ProjectStore(persist: false))
}
