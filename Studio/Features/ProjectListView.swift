import SwiftUI

/// Projects tab: every saved project. Press and hold a project to rename or delete it.
struct ProjectListView: View {
    @EnvironmentObject var store: ProjectStore
    @EnvironmentObject private var router: AppRouter
    @State private var projectToDelete: ProjectCardModel?
    @State private var projectToRename: ProjectCardModel?
    @State private var renameText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("PROJECTS")
                    .font(.urbanist(26, .bold, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 24)
                    .padding(.bottom, 6)
                    .padding(.horizontal, 4)

                if store.projects.isEmpty {
                    emptyState
                } else {
                    ForEach(store.projects) { project in
                        NavigationLink {
                            ProjectDetailView(project: project)
                                .studioNavbar()
                        } label: {
                            ProjectCard(project: project)
                        }
                        .buttonStyle(.pressable)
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

                    Text("Press and hold a project to rename or delete it.")
                        .font(.urbanist(13, .medium, relativeTo: .footnote))
                        .foregroundStyle(Theme.textTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(StudioBackground())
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
        VStack(spacing: 14) {
            Image(systemName: "folder.badge.plus")
                .font(.system(size: 40, weight: .regular))
                .foregroundStyle(Theme.accentLight)
                .frame(width: 88, height: 88)
                .background(Circle().fill(Color("blue-ribbon-950")))
                .overlay(Circle().strokeBorder(Color("blue-ribbon-700").opacity(0.6), lineWidth: 1))
                .accessibilityHidden(true)

            Text("No projects yet")
                .font(.urbanist(22, .bold, relativeTo: .title2))
                .foregroundStyle(Theme.textPrimary)

            Text("Record or import a song, then tap \"Add to Project\" on a result to start one.")
                .font(.urbanist(16, .medium))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                router.selectedTab = .record
            } label: {
                Label("Start Recording", systemImage: "mic.fill")
            }
            .buttonStyle(.studioPrimary)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.top, 60)
    }
}

#Preview {
    NavigationStack {
        ProjectListView()
            .studioNavbar()
    }
    .environmentObject(ProjectStore(persist: false))
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
