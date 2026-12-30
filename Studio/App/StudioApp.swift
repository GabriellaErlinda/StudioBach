//
//  projectdetailApp.swift
//  projectdetail
//
//  Created by Rendi Septrian on 03/05/26.
//

import SwiftUI

@main
struct StudioApp: App {
    @StateObject private var store = ProjectStore()

    init() {
        StudioFonts.register()
        StudioNavigationAppearance.configure()
    }

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if let screen = ProcessInfo.processInfo.environment["BACH_DEBUG_SCREEN"] {
                DebugScreenView(screen: screen)
            } else {
                ContentView()
                    .environmentObject(store)
            }
            #else
            ContentView()
                .environmentObject(store)
            #endif
        }
    }
}
