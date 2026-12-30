import SwiftUI
import UniformTypeIdentifiers

/// Records or imports a new take and saves it into an existing project.
/// Pushed from ProjectDetailView.
struct RecordingNewTakeView: View {
    let returnCard: ProjectCardModel

    @StateObject private var recorder = AudioRecorderController(filePrefix: "studiobach_newtake_")
    @EnvironmentObject private var store: ProjectStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.isTabActive) private var isTabActive

    @State private var isImporterPresented = false

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    Spacer(minLength: 8)

                    header
                        .frame(height: 96)

                    RecorderWaveform(state: recorder.state, level: recorder.level)
                        .padding(.top, 24)

                    RecordButton(state: recorder.state, action: recorder.toggle)
                        .padding(.top, 32)

                    actionArea
                        .frame(minHeight: 64)
                        .padding(.top, 28)

                    Spacer(minLength: 16)
                }
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background(StudioBackground(glow: true))
        .animation(.easeInOut(duration: 0.3), value: recorder.state)
        .recorderAlerts(for: recorder)
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.audio]) { result in
            if case .success(let url) = result {
                recorder.importFile(url)
            }
        }
        .onChange(of: isTabActive) { _, active in
            if !active { recorder.stop() }
        }
        .onDisappear {
            // Leaving without saving discards the recording.
            if recorder.state == .recording { recorder.stop() }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var header: some View {
        switch recorder.state {
        case .idle:
            VStack(spacing: 10) {
                Text("Record a New Take")
                    .font(.urbanist(30, .bold, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.textPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Text("for \(returnCard.title)")
                    .font(.urbanist(16, .medium))
                    .foregroundStyle(Theme.accentText)
                    .lineLimit(1)
            }
            .padding(.horizontal, 24)
            .transition(.opacity)
        case .recording, .done:
            Text(recorder.formattedTime)
                .font(.urbanist(32, .semibold, relativeTo: .largeTitle).monospacedDigit())
                .foregroundStyle(Theme.textPrimary)
                .contentTransition(.numericText())
                .accessibilityLabel("Recording length \(recorder.formattedTime)")
                .transition(.opacity)
        }
    }

    @ViewBuilder
    private var actionArea: some View {
        switch recorder.state {
        case .idle:
            VStack(spacing: 18) {
                Text("TAP TO RECORD")
                    .font(.urbanist(20, .bold, relativeTo: .title3))
                    .tracking(0.6)
                    .foregroundStyle(Theme.textPrimary)
                    .accessibilityHidden(true)

                Button {
                    isImporterPresented = true
                } label: {
                    Label("Import Audio File", systemImage: "doc.badge.plus")
                }
                .buttonStyle(SecondaryButtonStyle(fontSize: 14))
            }
            .transition(.opacity)

        case .recording:
            Text("TAP TO STOP")
                .font(.urbanist(15, .bold, relativeTo: .subheadline))
                .tracking(0.6)
                .foregroundStyle(Theme.textTertiary)
                .accessibilityHidden(true)
                .transition(.opacity)

        case .done:
            HStack(spacing: 16) {
                Button {
                    recorder.reset()
                } label: {
                    Label("Re-Record", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.studioSecondary)

                Button(action: saveTakeAndClose) {
                    Label("Save Take", systemImage: "checkmark")
                }
                .buttonStyle(.studioPrimary)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    /// Saves the recording as a new take and returns to the project.
    private func saveTakeAndClose() {
        if let url = recorder.recordedURL {
            store.addTake(from: url, duration: Double(recorder.elapsedSeconds), toProject: returnCard.id)
        }
        dismiss()
    }
}

#Preview {
    NavigationStack {
        RecordingNewTakeView(returnCard: ProjectCardModel(title: "Project 1"))
            .studioNavbar()
    }
    .environmentObject(ProjectStore(persist: false))
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
