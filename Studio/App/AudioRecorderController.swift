//
//  AudioRecorderController.swift
//  Studio
//
//  Recording logic shared by the main record screen and the "record new take" screen:
//  microphone permission, recording to a temp .m4a file, elapsed time, input level and file import.
//

import Foundation
import AVFoundation
import Combine

enum RecordingState {
    case idle
    case recording
    case done
}

@MainActor
final class AudioRecorderController: ObservableObject {
    enum Problem: Identifiable {
        case microphoneDenied
        case recorderFailed
        case importFailed
        var id: Self { self }
    }

    @Published private(set) var state: RecordingState = .idle
    @Published private(set) var elapsedSeconds: Int = 0
    /// Current input level from 0 (silence) to 1 (loud). Drives the waveform while recording.
    @Published private(set) var level: CGFloat = 0
    @Published private(set) var recordedURL: URL?
    @Published var problem: Problem?

    /// Temp file names start with this. ProjectStore deletes `studiobach_*` temp files at launch.
    private let filePrefix: String
    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?

    init(filePrefix: String = "studiobach_recording_") {
        self.filePrefix = filePrefix
    }

    var formattedTime: String {
        String(format: "%d:%02d", elapsedSeconds / 60, elapsedSeconds % 60)
    }

    // MARK: - Actions

    /// Starts recording when idle or done, stops when recording.
    func toggle() {
        switch state {
        case .idle, .done: start()
        case .recording: stop()
        }
    }

    func start() {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            beginRecording()
        case .denied:
            problem = .microphoneDenied
        default:
            AVAudioApplication.requestRecordPermission { [weak self] granted in
                Task { @MainActor [weak self] in
                    if granted {
                        self?.beginRecording()
                    } else {
                        self?.problem = .microphoneDenied
                    }
                }
            }
        }
    }

    func stop() {
        guard state == .recording else { return }
        if let recorder {
            elapsedSeconds = Int(recorder.currentTime.rounded())
            recorder.stop()
        }
        meterTimer?.invalidate()
        meterTimer = nil
        level = 0
        state = .done
    }

    /// Discards the current recording or import and goes back to idle.
    func reset() {
        meterTimer?.invalidate()
        meterTimer = nil
        recorder?.stop()
        recorder = nil
        deleteRecordedFile()
        elapsedSeconds = 0
        level = 0
        state = .idle
    }

    /// Uses a file the user picked instead of a recording.
    func importFile(_ url: URL) {
        do {
            let imported = try AudioImporter.importFile(at: url)
            if state == .recording { stop() }
            deleteRecordedFile()
            recordedURL = imported.url
            elapsedSeconds = Int(imported.duration.rounded())
            state = .done
        } catch {
            problem = .importFailed
        }
    }

    // MARK: - Private

    private func beginRecording() {
        let fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(filePrefix)\(UUID().uuidString).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44_100.0,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        // Set up everything first so a failure doesn't leave the screen stuck in "recording".
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            let newRecorder = try AVAudioRecorder(url: fileURL, settings: settings)
            newRecorder.isMeteringEnabled = true
            guard newRecorder.record() else { throw RecorderError.couldNotStart }
            recorder = newRecorder
        } catch {
            problem = .recorderFailed
            return
        }

        deleteRecordedFile()
        recordedURL = fileURL
        elapsedSeconds = 0
        state = .recording

        meterTimer?.invalidate()
        let timer = Timer(timeInterval: 0.08, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        meterTimer = timer
    }

    private func tick() {
        guard let recorder, recorder.isRecording else { return }
        recorder.updateMeters()
        // averagePower is in dBFS: about -160 for silence, 0 for full scale. Map -50...0 to 0...1.
        let power = CGFloat(recorder.averagePower(forChannel: 0))
        let normalized = max(0, min(1, (power + 50) / 50))
        level = level * 0.4 + normalized * 0.6
        elapsedSeconds = Int(recorder.currentTime)
    }

    private func deleteRecordedFile() {
        if let url = recordedURL {
            try? FileManager.default.removeItem(at: url)
        }
        recordedURL = nil
    }

    private enum RecorderError: Error {
        case couldNotStart
    }
}
