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
            ContentView()
                .environmentObject(store)
        }
    }
}
