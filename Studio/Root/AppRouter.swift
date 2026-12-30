//
//  AppRouter.swift
//  Studio
//
//  App-wide navigation state: the selected tab and the info card.
//

import SwiftUI
import Combine

enum AppTab: Hashable {
    case record
    case projects
}

final class AppRouter: ObservableObject {
    @Published var selectedTab: AppTab = .record
    @Published var isInfoPresented = false
}

private struct IsTabActiveKey: EnvironmentKey {
    static let defaultValue = true
}

extension EnvironmentValues {
    /// `false` while the view's tab is hidden. Views use it to pause audio when the user switches tabs.
    var isTabActive: Bool {
        get { self[IsTabActiveKey.self] }
        set { self[IsTabActiveKey.self] = newValue }
    }
}
