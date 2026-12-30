//
//  RecordingSoundView.swift
//  airbach
//
//  Created by Farrell Habibie Putra Haris pagi pagi di teras academy tanggal 04/05/26
//

import SwiftUI
import UniformTypeIdentifiers

/// Home screen of the Record tab: record or import audio, then continue to the emotion picker.
struct RecordingSoundView: View {
    @StateObject private var recorder = AudioRecorderController(filePrefix: "studiobach_recording_")
    @EnvironmentObject private var store: ProjectStore
    @EnvironmentObject private var router: AppRouter
    @Environment(\.isTabActive) private var isTabActive

    @State private var isImporterPresented = false
    @State private var showEmotionPicker = false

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

                    existingProjectLink
                        .padding(.top, 20)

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
        .navigationDestination(isPresented: $showEmotionPicker) {
            EmotionPickerView(recordedAudioURL: recorder.recordedURL)
                .studioNavbar()
        }
        .onChange(of: isTabActive) { _, active in
            if !active { recorder.stop() }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var header: some View {
        switch recorder.state {
        case .idle:
            VStack(spacing: 10) {
                Text("Let's Compose Music")
                    .font(.urbanist(34, .bold, relativeTo: .largeTitle))
                    .foregroundStyle(Theme.textPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                    .accessibilityAddTraits(.isHeader)
                Text("You can record your existing chord")
                    .font(.urbanist(16, .medium))
                    .foregroundStyle(Theme.textTertiary)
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

                Button {
                    store.setDraft(name: "", audioURL: recorder.recordedURL, duration: Double(recorder.elapsedSeconds))
                    showEmotionPicker = true
                } label: {
                    Label("Next", systemImage: "play.fill")
                }
                .buttonStyle(.studioSecondary)
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))
        }
    }

    /// Opens the Projects tab, where the user can pick a project and record a new take.
    private var existingProjectLink: some View {
        Button {
            router.selectedTab = .projects
        } label: {
            Text("RECORD TO EXISTING PROJECT?")
                .font(.urbanist(15, .semibold, relativeTo: .subheadline))
                .tracking(0.3)
                .underline()
                .foregroundStyle(Color.white.opacity(recorder.state == .idle ? 0.85 : 0.3))
                .padding(.vertical, 10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .disabled(recorder.state != .idle)
        .opacity(recorder.state == .recording ? 0 : 1)
    }
}

#Preview {
    NavigationStack {
        RecordingSoundView()
            .studioNavbar(showsInfoButton: true)
    }
    .environmentObject(ProjectStore(persist: false))
    .environmentObject(AppRouter())
    .preferredColorScheme(.dark)
}
