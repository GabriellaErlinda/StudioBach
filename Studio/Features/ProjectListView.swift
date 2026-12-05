import SwiftUI

struct ProjectListView: View {
    @EnvironmentObject var store: ProjectStore
    @State private var isPresentingRecordingView = false
    @State private var projectToDelete: ProjectCardModel?
    @State private var projectToRename: ProjectCardModel?
    @State private var renameText = ""
    
    let themeColor = LinearGradient(
        gradient: Gradient(colors: [
            Color("blue-ribbon-900"),
            Color("blue-ribbon-950"),
            Color("primary-950")
        ]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    let footerProjectColor = Color(red: 85/255, green: 96/255, blue: 247/255) // #5560F7
    
    var body: some View {
        VStack(spacing: 0) {
                HStack {
                    Text("PROJECTS")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 25)
                .padding(.top, 30)
                .padding(.bottom, 10)
                
                if store.projects.isEmpty {
                    emptyState
                }
                ScrollView {
                    VStack(spacing: 15) {
                        ForEach(store.projects) { project in
                            NavigationLink(destination: ProjectDetailView(project: project)) {
                                ProjectCard(project: project)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .contextMenu {
                                Button {
                                    renameText = project.title
                                    projectToRename = project
                                } label: {
                                    Label("Rename", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    projectToDelete = project
                                } label: {
                                    Label("Delete Project", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    .padding(.bottom, 120)
                }
                
                // --- FIXED BUTTON STYLE ---
                HStack {
                    Spacer()
                    Button {
                        isPresentingRecordingView = true
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                            Text("Add New Project")
                                .font(.custom("SF Pro", size: 17).weight(.medium))
                        }
                        .foregroundColor(.white)
                        .padding(.vertical, 16)
                        .padding(.horizontal, 40)
                        .background(Capsule()
                            .fill(Color("blue-ribbon-400")))
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                    }
                    Spacer()
                }
                .offset(y: -30)
            }
            .navigationDestination(isPresented: $isPresentingRecordingView) {
                RecordingSoundView()
                    .studioNavbar()
            }
        .preferredColorScheme(.dark)
        .alert("Rename Project", isPresented: Binding(
            get: { projectToRename != nil },
            set: { if !$0 { projectToRename = nil } }
        )) {
            TextField("Project name", text: $renameText)
            Button("Save") {
                if let project = projectToRename {
                    store.renameProject(id: project.id, to: renameText)
                }
                projectToRename = nil
            }
            Button("Cancel", role: .cancel) { projectToRename = nil }
        }
        .confirmationDialog(
            "Delete \"\(projectToDelete?.title ?? "project")\"?",
            isPresented: Binding(
                get: { projectToDelete != nil },
                set: { if !$0 { projectToDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Project", role: .destructive) {
                if let project = projectToDelete {
                    withAnimation { store.deleteProject(id: project.id) }
                }
                projectToDelete = nil
            }
            Button("Cancel", role: .cancel) { projectToDelete = nil }
        } message: {
            Text("Its saved songs and recordings will be removed. This can't be undone.")
        }
    }
}

extension ProjectListView {
    fileprivate var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 40))
                .foregroundColor(.white.opacity(0.5))
            Text("No projects yet")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            Text("Record or import a song, then tap \"Add to Project\" on a result to start one. Press and hold a project to rename or delete it.")
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 60)
    }
}

#Preview {
    ProjectListView()
        .environmentObject(ProjectStore(persist: false))
}
