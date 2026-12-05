//
//  AddToProjectSheet.swift
//  Studio
//
//  Lets the user save a song to an existing project or to a new one.
//
import SwiftUI

struct AddToProjectSheet: View {
    let song: Song
    /// Called with the project name after the song was saved.
    var onAdded: (String) -> Void

    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @State private var newProjectName = ""

    var body: some View {
        NavigationStack {
            List {
                Section("New project") {
                    TextField("Project name (optional)", text: $newProjectName)
                    Button {
                        let project = store.addSongToNewProject(song, title: newProjectName)
                        finish(projectName: project.title)
                    } label: {
                        Label("Create and add", systemImage: "plus.circle.fill")
                    }
                }

                if !store.projects.isEmpty {
                    Section("Existing projects") {
                        ForEach(store.projects) { project in
                            let alreadyAdded = store.contains(song, inProject: project.id)
                            Button {
                                store.addSong(song, toProject: project.id)
                                finish(projectName: project.title)
                            } label: {
                                HStack {
                                    Text(project.title)
                                    Spacer()
                                    if alreadyAdded {
                                        Label("Added", systemImage: "checkmark")
                                            .labelStyle(.titleAndIcon)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .disabled(alreadyAdded)
                        }
                    }
                }
            }
            .navigationTitle("Add to Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            // Reuse the name typed on the recording screen
            if newProjectName.isEmpty {
                newProjectName = store.draftProjectName
            }
        }
    }

    private func finish(projectName: String) {
        dismiss()
        onAdded(projectName)
    }
}
