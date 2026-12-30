//
//  DebugScreens.swift
//  Studio
//
//  DEBUG builds only. Opens one screen directly with sample data so the design can be checked
//  in the simulator without recording or calling the API. Not compiled into Release / TestFlight.
//
//  Usage: SIMCTL_CHILD_BACH_DEBUG_SCREEN=results xcrun simctl launch booted com.nicksonhermawan.BachStudio
//  Screens: info, emotion, results, detail, projects, projectDetail, newTake
//

#if DEBUG
import SwiftUI

struct DebugScreenView: View {
    let screen: String

    @StateObject private var router = AppRouter()
    @StateObject private var store = DebugScreenView.makeStore()

    var body: some View {
        ZStack {
            NavigationStack {
                content
            }
        }
        .overlay(alignment: .bottom) {
            StudioTabBar(selection: $router.selectedTab)
                .padding(.bottom, 4)
        }
        .overlay {
            if router.isInfoPresented {
                InfoPopUpView(isPresented: $router.isInfoPresented)
            }
        }
        .environmentObject(router)
        .environmentObject(store)
        .tint(.white)
        .preferredColorScheme(.dark)
        .onAppear {
            if screen == "info" { router.isInfoPresented = true }
            if screen.hasPrefix("project") { router.selectedTab = .projects }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch screen {
        case "emotion":
            EmotionPickerView(recordedAudioURL: nil).studioNavbar()
        case "results":
            SongResultsView(recordedAudioURL: nil, previewSongs: Self.songs).studioNavbar()
        case "detail":
            SongDetailView(entry: Self.songs[0]).studioNavbar()
        case "projects":
            ProjectListView().studioNavbar()
        case "projectDetail":
            if let project = store.projects.first {
                ProjectDetailView(project: project).studioNavbar()
            }
        case "newTake":
            RecordingNewTakeView(returnCard: ProjectCardModel(title: "Project 1")).studioNavbar()
        default:
            RecordingSoundView().studioNavbar(showsInfoButton: true)
        }
    }

    private static let songs: [Song] = [
        Song(imageName: "", title: "Promise", artist: "Laufey", emotion: ["Sadness", "Surprise"], emotionIcon: ["drop", "sparkles"]),
        Song(imageName: "", title: "You Belong With Me", artist: "Taylor Swift", emotion: ["Happiness"], emotionIcon: ["sun.max"]),
        Song(imageName: "", title: "Clair de Lune", artist: "Debussy", emotion: ["Calm"], emotionIcon: ["leaf"])
    ]

    private static func makeStore() -> ProjectStore {
        let store = ProjectStore(persist: false)
        store.addSongToNewProject(songs[2], title: "Project 1")
        store.addSongToNewProject(songs[1], title: "Project 2")
        let third = store.addSongToNewProject(songs[0], title: "Project 3")
        store.addSong(songs[1], toProject: third.id)
        // Empty placeholder file so the project detail screen has takes to show. Playback won't work.
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("studiobach_debug.m4a")
        try? Data().write(to: url)
        store.addTake(from: url, duration: 84, toProject: third.id)
        store.addTake(from: url, duration: 222, toProject: third.id)
        return store
    }
}
#endif
