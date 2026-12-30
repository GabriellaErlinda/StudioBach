//
//  RecorderViews.swift
//  Studio
//
//  Waveform, record button and alerts shared by RecordingSoundView and RecordingNewTakeView.
//

import SwiftUI

// MARK: - Waveform

/// Symmetric bar waveform with a taller playhead line in the middle.
/// Idle and done: static gray bars. Recording: indigo bars that follow the microphone level.
struct RecorderWaveform: View {
    let state: RecordingState
    /// Input level from 0 to 1. Only used while recording.
    var level: CGFloat = 0

    private static let barCount = 31
    /// Bar height multipliers, tallest at the center, so the shape reads as a sound wave.
    private static let profile: [CGFloat] = (0..<barCount).map { index in
        let center = CGFloat(barCount - 1) / 2
        let distance = abs(CGFloat(index) - center) / center
        let ripple = 0.55 + 0.45 * abs(sin(CGFloat(index) * 1.7))
        return max(0.12, (1 - distance * 0.85) * ripple)
    }

    @State private var jitter: [CGFloat] = Array(repeating: 1, count: barCount)

    var body: some View {
        ZStack {
            HStack(spacing: 5) {
                ForEach(0..<Self.barCount, id: \.self) { index in
                    Capsule()
                        .fill(barColor)
                        .frame(width: 4, height: height(for: index))
                }
            }
            // Playhead line
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 4, height: 150)
        }
        .frame(height: 150)
        .animation(.easeOut(duration: 0.12), value: level)
        .animation(.easeInOut(duration: 0.3), value: state)
        .onChange(of: level) { _, _ in
            guard state == .recording else { return }
            jitter = (0..<Self.barCount).map { _ in CGFloat.random(in: 0.65...1) }
        }
        .accessibilityHidden(true)
    }

    private var barColor: Color {
        state == .recording ? Color("blue-ribbon-500").opacity(0.85) : Color.white.opacity(0.22)
    }

    private func height(for index: Int) -> CGFloat {
        let base = Self.profile[index]
        switch state {
        case .idle, .done:
            return 10 + base * 80
        case .recording:
            let live = 0.12 + level * 0.88
            return 8 + base * live * jitter[index] * 112
        }
    }
}

// MARK: - Record button

/// Large round microphone button. Shows a ring when idle or done and a pulsing halo while recording.
struct RecordButton: View {
    let state: RecordingState
    let action: () -> Void

    @State private var pulse = false

    var body: some View {
        Button(action: action) {
            ZStack {
                if state == .recording {
                    Circle()
                        .stroke(Color("blue-ribbon-400").opacity(0.45), lineWidth: 2)
                        .frame(width: 136, height: 136)
                        .scaleEffect(pulse ? 1.35 : 1)
                        .opacity(pulse ? 0 : 1)
                } else {
                    Circle()
                        .fill(Theme.surface)
                        .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                        .frame(width: 150, height: 150)
                }

                Circle()
                    .fill(Theme.accentGradientDiagonal)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.25), lineWidth: 1))
                    .frame(width: innerSize, height: innerSize)
                    .shadow(color: Color("blue-ribbon-500").opacity(state == .recording ? 0.6 : 0.3),
                            radius: state == .recording ? 28 : 14)

                Image(systemName: "mic.fill")
                    .font(.system(size: state == .recording ? 38 : 34, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .frame(width: 150, height: 150)
            .contentShape(Circle())
        }
        .buttonStyle(.pressable)
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: state)
        .onChange(of: state) { _, newState in
            updatePulse(for: newState)
        }
        .onAppear { updatePulse(for: state) }
        .accessibilityLabel(accessibilityLabel)
    }

    private var innerSize: CGFloat {
        state == .recording ? 132 : 112
    }

    private var accessibilityLabel: String {
        switch state {
        case .idle: return "Start recording"
        case .recording: return "Stop recording"
        case .done: return "Record again"
        }
    }

    private func updatePulse(for state: RecordingState) {
        if state == .recording {
            pulse = false
            withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) {
                pulse = true
            }
        } else {
            withAnimation(.easeOut(duration: 0.2)) { pulse = false }
        }
    }
}

// MARK: - Alerts

extension View {
    /// Shows the microphone, recorder and import error alerts for `recorder`.
    func recorderAlerts(for recorder: AudioRecorderController) -> some View {
        modifier(RecorderAlerts(recorder: recorder))
    }
}

private struct RecorderAlerts: ViewModifier {
    @ObservedObject var recorder: AudioRecorderController

    func body(content: Content) -> some View {
        content
            .alert("Microphone Access Needed", isPresented: binding(for: .microphoneDenied)) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Bach Studio needs the microphone to record your music. You can turn it on in Settings.")
            }
            .alert("Couldn't Start Recording", isPresented: binding(for: .recorderFailed)) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Something stopped the microphone from starting. Close other apps that use audio and try again.")
            }
            .alert("Couldn't Open File", isPresented: binding(for: .importFailed)) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("That file couldn't be read as audio. Try an MP3, M4A or WAV file.")
            }
    }

    private func binding(for problem: AudioRecorderController.Problem) -> Binding<Bool> {
        Binding(
            get: { recorder.problem == problem },
            set: { if !$0 { recorder.problem = nil } }
        )
    }
}

#Preview {
    VStack(spacing: 40) {
        RecorderWaveform(state: .idle)
        RecordButton(state: .idle) {}
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(StudioBackground(glow: true))
}
