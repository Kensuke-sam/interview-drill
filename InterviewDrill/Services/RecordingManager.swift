import AVFoundation
import Foundation

enum RecordingError: LocalizedError {
    case permissionDenied
    case couldNotStart

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "マイクの使用が許可されていません。設定アプリから許可してください。"
        case .couldNotStart:
            return "録音を開始できませんでした。"
        }
    }
}

final class RecordingManager {
    private var recorder: AVAudioRecorder?
    private let audioSession = AVAudioSession.sharedInstance()

    func startRecording(completion: @escaping (Result<String, Error>) -> Void) {
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            beginRecording(completion: completion)
        case .denied:
            completion(.failure(RecordingError.permissionDenied))
        case .undetermined:
            AVAudioApplication.requestRecordPermission { [weak self] isAllowed in
                guard isAllowed else {
                    completion(.failure(RecordingError.permissionDenied))
                    return
                }
                self?.beginRecording(completion: completion)
            }
        @unknown default:
            completion(.failure(RecordingError.permissionDenied))
        }
    }

    func stopRecording() {
        recorder?.stop()
        recorder = nil
        try? audioSession.setActive(false)
    }

    static func fileURL(for fileName: String) -> URL {
        documentsDirectory.appendingPathComponent(fileName)
    }

    static func deleteRecording(fileName: String?) {
        guard let fileName else { return }
        try? FileManager.default.removeItem(at: fileURL(for: fileName))
    }

    static func deleteAllRecordings() {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: documentsDirectory,
            includingPropertiesForKeys: nil
        ) else {
            return
        }

        for fileURL in files where fileURL.pathExtension == "m4a" {
            try? FileManager.default.removeItem(at: fileURL)
        }
    }

    static func deleteUnreferencedRecordings(keeping savedFileNames: Set<String>) {
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: documentsDirectory,
            includingPropertiesForKeys: nil
        ) else {
            return
        }

        for fileURL in files where fileURL.pathExtension == "m4a" {
            // SwiftDataの履歴に紐づかない録音ファイルだけを削除します。
            if !savedFileNames.contains(fileURL.lastPathComponent) {
                try? FileManager.default.removeItem(at: fileURL)
            }
        }
    }

    private func beginRecording(completion: @escaping (Result<String, Error>) -> Void) {
        do {
            // 録音ファイルはアプリ内のDocumentsフォルダに保存します。
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)

            let fileName = "\(UUID().uuidString).m4a"
            let url = Self.fileURL(for: fileName)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]

            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.prepareToRecord()

            guard recorder.record() else {
                completion(.failure(RecordingError.couldNotStart))
                return
            }

            self.recorder = recorder
            completion(.success(fileName))
        } catch {
            completion(.failure(error))
        }
    }

    private static var documentsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
